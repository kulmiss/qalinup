import 'package:flutter/material.dart';

import '../Utils/app_logger.dart';
import '../services/api_service.dart';

/// What can be reported. Values match the API's `type` field.
enum ReportTarget { post, set }

/// Opens the "Report" bottom sheet. Returns true if a report was sent.
Future<bool> showReportSheet(
    BuildContext context, {
      required ReportTarget type,
      required int id,
    }) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true, // lets the sheet rise above the keyboard
    showDragHandle: true,
    builder: (_) => _ReportSheet(type: type, id: id),
  );
  return sent == true;
}

class _ReportSheet extends StatefulWidget {
  final ReportTarget type;
  final int id;

  const _ReportSheet({required this.type, required this.id});

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  static const _tag = 'ReportSheet';

  /// API value -> label shown to the user.
  static const _reasons = {
    'spam': 'Spam or advertising',
    'inappropriate': 'Inappropriate or offensive',
    'harassment': 'Bullying or harassment',
    'wrong_info': 'Wrong or misleading answers',
    'copyright': 'Copied without permission',
    'other': 'Something else',
  };

  final _details = TextEditingController();
  String? _reason;
  bool _sending = false;

  String get _what => widget.type == ReportTarget.post ? 'post' : 'flashcard set';

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_reason == null || _sending) return;
    setState(() => _sending = true);
    AppLogger.i('Reporting ${widget.type.name} ${widget.id} ($_reason)', _tag);

    try {
      await ApiService().post(
        'reports',
        {
          'type': widget.type.name,
          'id': widget.id,
          'reason': _reason,
          if (_details.text.trim().isNotEmpty) 'details': _details.text.trim(),
        },
        requireAuth: true,
      );
      AppLogger.i('Report sent for ${widget.type.name} ${widget.id}', _tag);
      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thanks — we\'ll review this report.'),
        ),
      );
    } catch (e) {
      AppLogger.e('Report failed: $e', tag: _tag);
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtext = theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;

    return Padding(
      // Push up with the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Report $_what',
                style: TextStyle(
                  color: scheme.onSurface,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Why are you reporting this? Your report is anonymous.',
                style: TextStyle(color: subtext),
              ),
              const SizedBox(height: 12),

              // Reasons (custom radio rows: works on every Flutter version)
              for (final e in _reasons.entries)
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => setState(() => _reason = e.key),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Icon(
                          _reason == e.key
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: _reason == e.key ? scheme.primary : subtext,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            e.value,
                            style: TextStyle(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 8),
              TextField(
                controller: _details,
                maxLines: 3,
                maxLength: 500,
                decoration: const InputDecoration(
                  hintText: 'Add details (optional)',
                ),
              ),
              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _reason == null || _sending ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: _sending
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Text(
                    'Submit report',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}