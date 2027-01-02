import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_toast.dart';
import '../../l10n/l10n.dart';
import '../../services/api_service.dart';
import '../../services/diagnostics_service.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/auto_text.dart';
import '../../Utils/app_theme.dart';

const _accent = Color(0xFF4255FF);

/// Settings → "Report a problem". The user writes what's wrong, sees what
/// will be sent, and taps Send. The report goes to the server so you can
/// help them later. Nothing is sent without this tap.
class ReportProblemScreen extends StatefulWidget {
  const ReportProblemScreen({super.key});

  @override
  State<ReportProblemScreen> createState() => _ReportProblemScreenState();
}

class _ReportProblemScreenState extends State<ReportProblemScreen> {
  final _note = TextEditingController();
  Map<String, dynamic>? _report;
  bool _loading = true;
  bool _sending = false;
  bool _showDetails = false;

  @override
  void initState() {
    super.initState();
    _gather();
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _gather() async {
    final report = await DiagnosticsService.collect();
    if (!mounted) return;
    setState(() {
      _report = report;
      _loading = false;
    });
  }

  Future<void> _send() async {
    final note = _note.text.trim();
    if (note.length < 5) {
      AppToast.info(context, tr('Tell us what happened'),
          description: tr('A short description helps us fix it.'));
      return;
    }
    if (_report == null) return;

    setState(() => _sending = true);
    try {
      await ApiService().post('support/report', {
        'note': note,
        'report': _report,
      }, requireAuth: true);

      if (!mounted) return;
      Navigator.pop(context);
      AppToast.success(context, tr('Report sent'),
          description: tr("Thanks! We'll look into it."));
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      AppToast.info(context, tr("Couldn't send"),
          description: AppErrors.friendly(e));
    }
  }

  Future<void> _copy() async {
    final text = await DiagnosticsService.asText();
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    AppToast.info(context, tr('Diagnostics copied'));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.colorScheme.onSurface;
    final isDark = theme.brightness == Brightness.dark;
    final pretty = _report == null
        ? ''
        : const JsonEncoder.withIndent('  ').convert({
      'device': _report!['device'],
      'state': _report!['state'],
    });

    return Scaffold(
      appBar: CustomAppBar(
        customHeight: 70,
        showBackButton: true,
        title: Text(tr('Report a problem')),
        trailing: const [],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              tr('What went wrong?'),
              style: TextStyle(
                color: text,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              tr("Describe what you were doing and what happened. We'll attach some technical details to help us fix it."),
              style: TextStyle(color: text.withValues(alpha: 0.6), height: 1.4),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _note,
              autofocus: true,
              minLines: 4,
              maxLines: 8,
              maxLength: 1000,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: tr('For example: the app froze when I opened a set...'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // What will be sent
            Container(
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.03)
                    : Colors.black.withValues(alpha: 0.02),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.06),
                ),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.info_outline_rounded,
                          color: AppTheme.accentText(context)),
                      title: Text(
                        tr('Technical details'),
                        style: TextStyle(
                          color: text,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        tr('Phone, app version, settings and recent logs'),
                        style: TextStyle(
                          color: text.withValues(alpha: 0.55),
                          fontSize: 12,
                        ),
                      ),
                      trailing: _loading
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : Icon(
                        _showDetails
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        color: text.withValues(alpha: 0.5),
                      ),
                      onTap: _loading
                          ? null
                          : () => setState(() => _showDetails = !_showDetails),
                    ),
                    if (_showDetails && !_loading)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.black26 : Colors.black12,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          pretty,
                          style: TextStyle(
                            color: text.withValues(alpha: 0.75),
                            fontFamily: 'monospace',
                            fontSize: 11,
                            height: 1.4,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 54,
              child: FilledButton.icon(
                onPressed: _sending || _loading ? null : _send,
                style: FilledButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: _sending
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.send_rounded),
                label: AutoText(
                  _sending ? tr('Sending...') : tr('Send report'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),

            // Debug-only quick copy, for your own phones.
            if (DiagnosticsService.isDebug) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _loading ? null : _copy,
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: Text(tr('Copy diagnostics (debug)')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}