import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_logger.dart';
import '../../Utils/app_routes.dart';
import '../../Utils/app_toast.dart';
import '../../Utils/constants.dart';
import '../../l10n/l10n.dart';
import '../../providers/user_provider.dart';
import '../../services/api_service.dart';
import '../../services/config_service.dart';
import '../../widgets/custom_app_bar.dart';
import 'premium_screen.dart' show formatSomaliPhone;
import '../../Utils/app_theme.dart';
import '../../widgets/scroll_when_small.dart';

const _gold = Color(0xFFFFB300);
const _goldDeep = Color(0xFFB7791F);
const _green = Color(0xFF18AE79);
const _red = Color(0xFFE5484D);
const _orange = Color(0xFFFF8A00);

// =====================================================================
// Data (GET /subscription/history)
// =====================================================================

class _Payment {
  final String reference;
  final String plan;
  final int? days;
  final String amount;
  final String currency;
  final String phone;
  final String state; // paid | failed | pending
  final String? message;
  final String? transactionId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  _Payment.fromJson(Map<String, dynamic> j)
      : reference = j['reference']?.toString() ?? '',
        plan = j['plan']?.toString() ?? '',
        days = (j['days'] as num?)?.toInt(),
        amount = j['amount']?.toString() ?? '0.00',
        currency = j['currency']?.toString() ?? 'USD',
        phone = j['phone']?.toString() ?? '',
        state = j['state']?.toString() ?? 'pending',
        message = j['message']?.toString(),
        transactionId = j['transaction_id']?.toString(),
        createdAt = DateTime.tryParse(j['created_at']?.toString() ?? '')?.toLocal(),
        updatedAt = DateTime.tryParse(j['updated_at']?.toString() ?? '')?.toLocal();

  String get price => currency == 'USD' ? '\$$amount' : '$amount $currency';
}

class _Period {
  final String plan;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String source; // paid | gift | trial
  final String state; // active | upcoming | ended

  _Period.fromJson(Map<String, dynamic> j)
      : plan = j['plan']?.toString() ?? '',
        startsAt = DateTime.tryParse(j['starts_at']?.toString() ?? '')?.toLocal(),
        endsAt = DateTime.tryParse(j['ends_at']?.toString() ?? '')?.toLocal(),
        source = j['source']?.toString() ?? 'paid',
        state = j['state']?.toString() ?? 'ended';
}

// =====================================================================
// Helpers
// =====================================================================

String _date(DateTime? d) => d == null ? '—' : dateText(d);

String _dateTime(DateTime? d) {
  if (d == null) return '—';
  final h = d.hour.toString().padLeft(2, '0');
  final m = d.minute.toString().padLeft(2, '0');
  return '${_date(d)}, $h:$m';
}

/// Support WhatsApp from the `support` config row (digits only).
String get _whatsApp => (ConfigService.getGroup('support')['whatsapp'] ?? '')
    .replaceAll(RegExp(r'[^0-9]'), '');

/// Opens WhatsApp to support, with the payment (if any) filled in.
Future<void> _openSupport(BuildContext context, {_Payment? payment}) async {
  final user = context.read<UserProvider>();
  var version = '';
  try {
    version = (await PackageInfo.fromPlatform()).version;
  } catch (_) {}

  final lines = [
    'Hi, I need help with my ${Constants.appNameStill} Plus subscription.',
    '',
    if (payment != null) ...[
      'Plan: ${payment.plan} (${payment.price})',
      'Status: ${payment.state}',
      'Date: ${_dateTime(payment.createdAt)}',
      if (payment.phone.isNotEmpty) 'Phone: ${formatSomaliPhone(payment.phone)}',
      if (payment.reference.isNotEmpty) 'Reference: ${payment.reference}',
    ],
    'Account: ${user.email}',
    if (version.isNotEmpty) 'App: v$version',
  ];

  final uri = Uri.https('wa.me', '/$_whatsApp', {'text': lines.join('\n')});
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
  } catch (_) {}
  if (context.mounted) AppToast.info(context, tr("Couldn't open WhatsApp"));
}

// =====================================================================
// Screen
// =====================================================================

/// "My subscription": Plus status, payments (with receipts) and every
/// Plus period. Opened from Settings, the Plus badge and the Plus sheet.
class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  static const _tag = 'SubscriptionScreen';

  bool _loading = true;
  String? _error;
  int _daysLeft = 0;
  List<_Payment> _payments = [];
  List<_Period> _periods = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _payments.isEmpty && _periods.isEmpty;
      _error = null;
    });
    try {
      const path = 'subscription/history';
      var saved = false;
      Object? res;
      try {
        res = await ApiService().get(path, requireAuth: true, useSaved: false);
      } on ApiException catch (e) {
        if (e.statusCode != null) rethrow;
        saved = true; // no internet: the list from last time
        res = await ApiService().get(path, requireAuth: true);
      }
      final data = Map<String, dynamic>.from(res as Map);

      // Keep the rest of the app in step (Plus badge, ads, locks). Not with
      // the saved list: Plus can be newer than that.
      final sub = data['subscription'];
      if (sub is Map && !saved && mounted) {
        await context.read<UserProvider>().setSubscription(Map<String, dynamic>.from(sub));
      }

      if (!mounted) return;
      setState(() {
        _daysLeft = (data['days_left'] as num?)?.toInt() ?? 0;
        _payments = (data['payments'] as List? ?? [])
            .map((e) => _Payment.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        _periods = (data['periods'] as List? ?? [])
            .map((e) => _Period.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      });
    } catch (e) {
      AppLogger.w('Subscription history failed: $e', _tag);
      if (mounted) setState(() => _error = AppErrors.friendly(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _getPlus() async {
    await AppRoutes.openPremium(context);
    if (mounted) _load(); // a payment may have just gone through
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = theme.scaffoldBackgroundColor;

    Widget body;
    if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_error != null && _payments.isEmpty && _periods.isEmpty) {
      body = _ErrorState(message: _error!, onRetry: _load);
    } else {
      body = RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _StatusCard(daysLeft: _daysLeft, onGetPlus: _getPlus),
            const SizedBox(height: 24),
            _SectionTitle(tr('Payments')),
            if (_payments.isEmpty)
              _EmptyNote(tr('No payments yet.'))
            else
              _Card(
                children: [
                  for (final p in _payments)
                    _PaymentTile(
                      payment: p,
                      onTap: () => _ReceiptSheet.show(context, p),
                    ),
                ],
              ),
            const SizedBox(height: 24),
            _SectionTitle(tr('Plus history')),
            if (_periods.isEmpty)
              _EmptyNote(tr('No Plus periods yet.'))
            else
              _Card(children: [for (final p in _periods) _PeriodTile(period: p)]),
            if (_whatsApp.isNotEmpty) ...[
              const SizedBox(height: 24),
              Center(
                child: TextButton.icon(
                  onPressed: () => _openSupport(context),
                  icon: const Icon(Icons.support_agent_rounded),
                  label: Text(tr('Need help with a payment?')),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: bg,
      appBar: CustomAppBar(
        backgroundColor: bg,
        showBackButton: true,
        title: Text(tr('My subscription')),
      ),
      body: body,
    );
  }
}

// =====================================================================
// Status
// =====================================================================

class _StatusCard extends StatelessWidget {
  final int daysLeft;
  final VoidCallback onGetPlus;

  const _StatusCard({required this.daysLeft, required this.onGetPlus});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fg = dark ? _gold : _goldDeep;
    final user = context.watch<UserProvider>();
    final active = user.isPremium;
    final until = user.premiumUntil?.toLocal();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _gold.withValues(alpha: dark ? 0.10 : 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.workspace_premium_rounded, color: fg, size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  trf('{0} Plus', [Constants.appNameStill]),
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              _Chip(
                label: active ? tr('Active') : tr('Not active'),
                color: active ? _green : scheme.onSurface.withValues(alpha: 0.5),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  label: active ? tr('Active until') : tr('Ended on'),
                  value: _date(until),
                ),
              ),
              Expanded(
                child: _Stat(label: tr('Days left'), value: '$daysLeft'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: onGetPlus,
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(
                active
                    ? tr('Extend membership')
                    : trf('Upgrade to {0} Plus', [Constants.appNameStill]),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          if (active) ...[
            const SizedBox(height: 6),
            Text(
              tr('Extra time is added on top of your remaining days.'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: scheme.onSurface.withValues(alpha: 0.6),
                fontSize: 12.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: scheme.onSurface.withValues(alpha: 0.6), fontSize: 13),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: scheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

// =====================================================================
// Lists
// =====================================================================

String _stateLabel(String state) => switch (state) {
      'paid' => tr('Paid'),
      'failed' => tr('Failed'),
      _ => tr('Pending'),
    };

Color _stateColor(String state) => switch (state) {
      'paid' => _green,
      'failed' => _red,
      _ => _orange,
    };

class _PaymentTile extends StatelessWidget {
  final _Payment payment;
  final VoidCallback onTap;

  const _PaymentTile({required this.payment, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = _stateColor(payment.state);

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(
          switch (payment.state) {
            'paid' => Icons.check_rounded,
            'failed' => Icons.close_rounded,
            _ => Icons.schedule_rounded,
          },
          color: color,
        ),
      ),
      title: Text(
        payment.plan.isEmpty ? tr('Plus') : payment.plan,
        style: TextStyle(fontWeight: FontWeight.w700, color: scheme.onSurface),
      ),
      subtitle: Text(_dateTime(payment.createdAt)),
      trailing: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            payment.price,
            style: TextStyle(fontWeight: FontWeight.w800, color: scheme.onSurface),
          ),
          const SizedBox(height: 4),
          _Chip(label: _stateLabel(payment.state), color: color, small: true),
        ],
      )),
    );
  }
}

class _PeriodTile extends StatelessWidget {
  final _Period period;

  const _PeriodTile({required this.period});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (label, color) = switch (period.state) {
      'active' => (tr('Active'), _green),
      'upcoming' => (tr('Upcoming'), _orange),
      _ => (tr('Ended'), scheme.onSurface.withValues(alpha: 0.5)),
    };
    final source = switch (period.source) {
      'gift' => tr('Gift from the team'),
      'trial' => tr('Free trial'),
      _ => tr('Paid'),
    };

    return ListTile(
      leading: Icon(Icons.event_available_rounded, color: color),
      title: Text(
        period.plan.isEmpty ? tr('Plus') : period.plan,
        style: TextStyle(fontWeight: FontWeight.w700, color: scheme.onSurface),
      ),
      subtitle: Text('${_date(period.startsAt)} – ${_date(period.endsAt)} · $source'),
      trailing: _Chip(label: label, color: color, small: true),
    );
  }
}

// =====================================================================
// Receipt: a ticket with a dotted, torn-off edge. Shared as an image.
// =====================================================================

const _navy = Color(0xFF0B1B3F);
const _navyLight = Color(0xFF1E3A8A);

/// "615123456" -> "+252 61 *** 3456" (the image may be posted publicly).
String _maskedPhone(String phone) {
  final d = phone.replaceAll(RegExp(r'\D'), '');
  if (d.length != 9) return phone;
  return '+252 ${d.substring(0, 2)} *** ${d.substring(5)}';
}

class _ReceiptSheet extends StatefulWidget {
  final _Payment payment;

  const _ReceiptSheet(this.payment);

  static Future<void> show(BuildContext context, _Payment payment) {
    HapticFeedback.selectionClick();
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _ReceiptSheet(payment),
    );
  }

  @override
  State<_ReceiptSheet> createState() => _ReceiptSheetState();
}

class _ReceiptSheetState extends State<_ReceiptSheet> {
  /// Wraps the ticket (and its backdrop): this is what becomes the image.
  final _shotKey = GlobalKey();
  bool _sharing = false;

  _Payment get payment => widget.payment;
  bool get _paid => payment.state == 'paid';

  /// Plain-text version: sent with the image, and the fallback.
  String _text() => [
        '${Constants.appNameStill} Plus — ${_paid ? 'Receipt' : 'Payment'}',
        'Plan: ${payment.plan}${payment.days != null ? ' (${payment.days} days)' : ''}',
        'Amount: ${payment.price}',
        'Date: ${_dateTime(_paid ? payment.updatedAt : payment.createdAt)}',
        if (payment.reference.isNotEmpty) 'Reference: ${payment.reference}',
      ].join('\n');

  /// The ticket as a PNG (3x, sharp on any screen).
  Future<Uint8List?> _capture() async {
    final boundary = _shotKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data?.buffer.asUint8List();
  }

  Future<void> _share() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    HapticFeedback.lightImpact();
    try {
      final png = await _capture();
      if (png == null) throw Exception('No image');
      final name = 'receipt-${payment.reference.isEmpty ? 'plus' : payment.reference}.png';
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(png, mimeType: 'image/png', name: name)],
          fileNameOverrides: [name],
          text: _text(),
          subject: '${Constants.appNameStill} Plus receipt',
        ),
      );
    } catch (e) {
      // No image sharing on this phone: share the text instead.
      try {
        await SharePlus.instance.share(ShareParams(text: _text()));
      } catch (_) {
        await Clipboard.setData(ClipboardData(text: _text()));
        if (mounted) AppToast.success(context, tr('Receipt copied'));
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final subtext = scheme.onSurface.withValues(alpha: 0.6);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RepaintBoundary(
            key: _shotKey,
            child: _TicketBackdrop(child: _Ticket(payment: payment)),
          ),
          if (payment.state == 'pending') ...[
            const SizedBox(height: 12),
            Text(
              tr('Still waiting for confirmation. If money was taken from your account, please contact us. Don\'t pay again.'),
              textAlign: TextAlign.center,
              style: TextStyle(color: subtext, fontSize: 14),
            ),
          ],
          const SizedBox(height: 16),
          if (_paid)
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _sharing ? null : _share,
                icon: _sharing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.ios_share_rounded),
                label: Text(tr('Share receipt')),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          if (!_paid && _whatsApp.isNotEmpty)
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () => _openSupport(context, payment: payment),
                icon: const Icon(Icons.support_agent_rounded),
                label: Text(tr('Contact support')),
              ),
            ),
          if (payment.reference.isNotEmpty) ...[
            const SizedBox(height: 6),
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: payment.reference));
                AppToast.success(context, tr('Copied'), description: payment.reference);
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: Text(tr('Copy reference')),
            ),
          ],
        ],
      ),
    );
  }
}

/// Deep-blue backdrop with soft glows, so the shared image looks good on
/// any chat background (and the ticket's holes show through to it).
class _TicketBackdrop extends StatelessWidget {
  final Widget child;

  const _TicketBackdrop({required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_navyLight, _navy],
          ),
        ),
        child: Stack(
          children: [
            Positioned(top: -60, right: -40, child: _Glow(size: 180, color: _gold.withValues(alpha: 0.35))),
            Positioned(bottom: -70, left: -50, child: _Glow(size: 200, color: Colors.white.withValues(alpha: 0.10))),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  child,
                  const SizedBox(height: 14),
                  Text(
                    Uri.tryParse(Constants.baseUrl)?.host ?? '',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  final double size;
  final Color color;

  const _Glow({required this.size, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
        ),
      );
}

/// The ticket: header with the amount, a perforated tear line with side
/// notches, the details, and a scalloped (dotted cut) top and bottom edge.
class _Ticket extends StatelessWidget {
  final _Payment payment;

  const _Ticket({required this.payment});

  /// Height of the top part; the tear line and notches sit right below it.
  static const _topHeight = 196.0;

  @override
  Widget build(BuildContext context) {
    final paid = payment.state == 'paid';
    final color = _stateColor(payment.state);
    const ink = Color(0xFF111827);
    const muted = Color(0xFF6B7280);

    Widget detail(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: Text(label, style: const TextStyle(color: muted, fontSize: 13)),
              ),
              Expanded(
                flex: 6,
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        );

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.1, // a ticket with a fixed size (also shared as a picture)
      child: PhysicalShape(
      clipper: const _TicketClipper(notchY: _topHeight),
      color: Colors.white,
      elevation: 10,
      shadowColor: Colors.black54,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ---- Top: brand, amount, status ----
          SizedBox(
            height: _topHeight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.workspace_premium_rounded, color: _goldDeep, size: 22),
                      const SizedBox(width: 6),
                      Text(
                        trf('{0} Plus', [Constants.appNameStill]),
                        style: const TextStyle(
                          color: ink,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    (paid ? tr('Payment receipt') : tr('Payment details')).toUpperCase(),
                    style: const TextStyle(
                      color: muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const Spacer(),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      payment.price,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 44,
                        fontWeight: FontWeight.w900,
                        height: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _Chip(
                    label: paid ? '✓  ${_stateLabel(payment.state)}' : _stateLabel(payment.state),
                    color: color,
                  ),
                ],
              ),
            ),
          ),

          // ---- Tear line (between the side notches) ----
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 22),
            child: SizedBox(height: 1, child: CustomPaint(painter: _DashedLine())),
          ),

          // ---- Details ----
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
            child: Column(
              children: [
                detail(
                  tr('Plan'),
                  payment.days != null
                      ? '${payment.plan} · ${trf('{0} days', [payment.days])}'
                      : payment.plan,
                ),
                detail(tr('Date'), _dateTime(paid ? payment.updatedAt : payment.createdAt)),
                if (payment.phone.isNotEmpty) detail(tr('Phone'), _maskedPhone(payment.phone)),
                if (payment.reference.isNotEmpty) detail(tr('Reference'), payment.reference),
                if (payment.transactionId != null) detail(tr('Transaction'), payment.transactionId!),
                if (!paid && payment.message != null && payment.message!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    tr(payment.message!),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: muted, fontSize: 13),
                  ),
                ],
                if (paid) ...[
                  const SizedBox(height: 14),
                  Text(
                    tr('Thank you for learning with us!'),
                    style: const TextStyle(
                      color: _goldDeep,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }
}

/// A rectangle with a row of half-circle bites along the top and bottom
/// edges (the "cut dots") and a bigger notch on each side at [notchY].
class _TicketClipper extends CustomClipper<Path> {
  final double notchY;

  const _TicketClipper({required this.notchY});

  static const _dot = 5.0; // radius of each edge bite
  static const _gap = 7.0; // space between bites
  static const _notch = 13.0; // radius of the side notches

  @override
  Path getClip(Size size) {
    final body = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(6)));

    final holes = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, notchY), radius: _notch))
      ..addOval(Rect.fromCircle(center: Offset(size.width, notchY), radius: _notch));

    // Evenly spaced bites, centred, on both the top and bottom edge.
    const step = _dot * 2 + _gap;
    final count = ((size.width - _gap) / step).floor();
    final start = (size.width - (count * step - _gap)) / 2 + _dot;
    for (var i = 0; i < count; i++) {
      final x = start + i * step;
      holes
        ..addOval(Rect.fromCircle(center: Offset(x, 0), radius: _dot))
        ..addOval(Rect.fromCircle(center: Offset(x, size.height), radius: _dot));
    }

    return Path.combine(PathOperation.difference, body, holes);
  }

  @override
  bool shouldReclip(_TicketClipper old) => old.notchY != notchY;
}

/// The perforated tear line.
class _DashedLine extends CustomPainter {
  const _DashedLine();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD1D5DB)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    const dash = 6.0, space = 5.0;
    for (var x = 0.0; x < size.width; x += dash + space) {
      canvas.drawLine(Offset(x, 0), Offset((x + dash).clamp(0.0, size.width), 0), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedLine old) => false;
}

// =====================================================================
// Small pieces
// =====================================================================

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  final bool small;

  const _Chip({required this.label, required this.color, this.small = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 8 : 12, vertical: small ? 2 : 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: AppTheme.readable(Theme.of(context), color),
          fontSize: small ? 11.5 : 13,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final List<Widget> children;

  const _Card({required this.children});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.onSurface.withValues(alpha: 0.08)),
      ),
      // Material: the tap effect of the rows shows on top of the card colour.
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) Divider(height: 1, color: scheme.onSurface.withValues(alpha: 0.08)),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyNote extends StatelessWidget {
  final String text;

  const _EmptyNote(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Text(
        text,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ScrollWhenSmall(child: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 56, color: AppTheme.accentText(context)),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            TextButton(onPressed: onRetry, child: Text(tr('Try again'))),
          ],
        ),
      ),
    ));
  }
}
