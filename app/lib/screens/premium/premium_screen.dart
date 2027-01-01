import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../providers/user_provider.dart';
import '../../Utils/app_toast.dart';
import '../../services/api_service.dart';
import '../../services/config_service.dart';
import '../../Utils/constants.dart';
import '../../Utils/app_routes.dart';
import '../../l10n/l10n.dart';
import '../../Utils/app_theme.dart';
import '../../widgets/auto_text.dart';

// =====================================================================
// Ilays Plus — Quizlet Plus–style paywall, paid with mobile money
// =====================================================================

const _indigo = Color(0xFF4255FF);
const _indigoDark = Color(0xFF2E3BC7);
const _purple = Color(0xFF7B61FF);
const _navy = Color(0xFF0A092D);
const _yellow = Color(0xFFFFCD1F);

Color _border(BuildContext c) {
  final t = Theme.of(c);
  return t.dividerTheme.color ??
      (t.brightness == Brightness.dark
          ? const Color(0xFF2E3856)
          : const Color(0xFFEDEFF4));
}

Color _sub(BuildContext c) {
  final t = Theme.of(c);
  return t.textTheme.bodyMedium?.color ?? t.colorScheme.onSurfaceVariant;
}

/// One plan from GET /subscription/plans.
class PremiumPlan {
  final int id;
  final String title;
  final double amount; // 15.0
  final int days; // 365
  final String? badge; // "Save 38%"

  const PremiumPlan({
    required this.id,
    required this.title,
    required this.amount,
    required this.days,
    this.badge,
  });

  factory PremiumPlan.fromJson(Map<String, dynamic> json) => PremiumPlan(
    id: int.tryParse('${json['id']}') ?? 0,
    title: '${json['name'] ?? ''}',
    amount: double.tryParse('${json['price']}') ?? 0,
    days: int.tryParse('${json['days']}') ?? 30,
  );

  PremiumPlan withBadge(String? badge) => PremiumPlan(
    id: id,
    title: title,
    amount: amount,
    days: days,
    badge: badge,
  );

  bool get isYearly => days >= 365;

  String get price => '\$${amount.toStringAsFixed(2)}';

  String get period => isYearly
      ? tr('/ year')
      : days >= 28
      ? tr('/ month')
      : trf('/ {0} days', [days]);

  /// Yearly plans show their monthly price.
  String? get note =>
      isYearly ? trf('\${0} / month', [(amount / 12).toStringAsFixed(2)]) : null;
}

/// Why a payment failed, read from the message. The server sends it in the
/// app's language (backend/lang/so.json), so both are looked for.
enum PaymentProblem {
  balance(['balance', 'haraag']),
  pin(['pin']),
  cancelled(['cancel', 'expired', 'joojiyay', 'wakhtig']),
  number(['number', 'account', 'registered', 'lambar', 'akoon']),
  connection(['internet', 'unavailable', 'connection', 'heli karo']),
  other([]);

  final List<String> words;

  const PaymentProblem(this.words);

  static PaymentProblem of(String message) {
    final m = message.toLowerCase();
    return values.firstWhere((p) => p.words.any(m.contains), orElse: () => other);
  }
}

/// Result of a payment attempt: paid, failed or pending (no answer yet).
class _PayOutcome {
  final String state;
  final String? message;
  final Map<String, dynamic>? subscription;

  const _PayOutcome(this.state, {this.message, this.subscription});

  const _PayOutcome.failed(String this.message)
      : state = 'failed',
        subscription = null;
}

class _Feature {
  final IconData icon;
  final Color color;
  final String title;
  final String body;

  const _Feature(this.icon, this.color, this.title, this.body);
}

const _features = [
  _Feature(
    Icons.auto_awesome_rounded,
    Color(0xFF4255FF),
    'Unlimited Learn mode',
    'Study every set with smart rounds that adapt to you.',
  ),
  _Feature(
    Icons.quiz_rounded,
    Color(0xFF7B61FF),
    'Practice tests',
    'Turn any set into a test and see where you stand.',
  ),
  _Feature(
    Icons.cloud_download_rounded,
    Color(0xFF00A6A6),
    'Study offline',
    'Download sets and keep studying without internet.',
  ),
  _Feature(
    Icons.image_rounded,
    Color(0xFFFF7A59),
    'Images on cards',
    'Add pictures to your flashcards to remember faster.',
  ),
  _Feature(
    Icons.block_rounded,
    Color(0xFFFF4D67),
    'No ads',
    'Focus on studying with zero interruptions.',
  ),
  _Feature(
    Icons.workspace_premium_rounded,
    Color(0xFFF5A623),
    'Exclusive badges',
    'Unlock Plus-only achievements on your profile.',
  ),
];

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  List<PremiumPlan> _plans = [];
  int _selected = 0;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  PremiumPlan? get _plan => _plans.isEmpty ? null : _plans[_selected];

  void _selectPlan(int i) {
    if (_busy || i == _selected) return;
    HapticFeedback.selectionClick();
    setState(() => _selected = i);
  }

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  // ------------------------------------------------------------ plans

  Future<void> _loadPlans() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await ApiService().get(
        'subscription/plans',
        requireAuth: true,
        // forceRefresh: true,
      );

      // Works whether ApiService returns the whole body or just "data".
      final raw = res is Map ? res['data'] : res;
      if (raw is! List) {
        throw Exception('Unexpected plans response: $res');
      }

      var plans = raw
          .whereType<Map>()
          .map((e) => PremiumPlan.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      plans = _addSavingsBadge(plans);

      if (!mounted) return;
      setState(() {
        _plans = plans;
        // Preselect the yearly plan if there is one.
        final yearly = plans.indexWhere((p) => p.isYearly);
        _selected = yearly >= 0 ? yearly : 0;
      });
    } catch (e) {
      debugPrint('Load plans failed: $e');
      if (mounted) setState(() => _error = tr("Couldn't load plans."));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// "Save 38%" on yearly plans, compared with 12 × the monthly price.
  List<PremiumPlan> _addSavingsBadge(List<PremiumPlan> plans) {
    final monthly = plans.where((p) => !p.isYearly && p.days >= 28);
    if (monthly.isEmpty) return plans;
    final perMonth = monthly.first.amount;

    return [
      for (final p in plans)
        if (p.isYearly && perMonth > 0)
          p.withBadge(_saving(p.amount, perMonth * 12))
        else
          p,
    ];
  }

  String? _saving(double price, double full) {
    final pct = ((1 - price / full) * 100).round();
    return pct >= 5 ? trf('Save {0}%', [pct]) : null;
  }

  // ------------------------------------------------------------ payment

  /// Number typed in this visit, until the server has saved it.
  /// A retry uses it again without asking.
  String? _enteredPhone;

  /// Reference of the payment in progress (shown in the WhatsApp message).
  String? _reference;

  /// The try before this one. Its answer is not this one's answer.
  String? _previous;

  /// Whether the paying dialog is on screen (so it's closed exactly once).
  bool _payDialogOpen = false;

  /// Longest wait for the PIN. The server waits up to 90s for the answer.
  static const _maxWait = Duration(seconds: 150);

  /// Full flow: (first time: type the number) -> "Confirm on your phone"
  /// -> paid / failed / not confirmed. The dialog stays until there's an answer.
  Future<void> _subscribe() async {
    final plan = _plan;
    if (plan == null || _busy) return;

    final user = context.read<UserProvider>();
    final firstTime = user.phone.isEmpty;
    var phone = firstTime ? (_enteredPhone ?? '') : user.phone;

    // First time only: ask for the number, then pay right away.
    if (phone.isEmpty) {
      final entered = await _PhoneSheet.show(
        context,
        plan: plan,
        onHelp: _hasWhatsApp ? () => _openWhatsApp(plan: plan) : null,
      );
      if (entered == null || !mounted) return;
      phone = entered;
      _enteredPhone = entered;
    }
    if (!mounted) return;

    setState(() => _busy = true);
    _previous = _reference;
    _reference = null;
    _showPaying(plan, phone);

    var outcome = await _startPayment(plan, phone, user, firstTime);

    // Not confirmed after the full wait: let them check again or get help.
    // Never "Try again" here: it could charge twice.
    while (outcome.state == 'pending') {
      _closePaying();
      if (!mounted) return;
      final again = await _PaymentResultDialog.show(
        context,
        message:
            tr("We couldn't confirm your payment yet. If money was taken from your account, please contact us. Don't pay again."),
        unconfirmed: true,
        onHelp: _hasWhatsApp ? () => _openWhatsApp(plan: plan, phone: phone) : null,
      );
      if (again != true || !mounted) break;

      _showPaying(plan, phone, checking: true);
      outcome = await _poll(_reference ?? 'latest', const Duration(seconds: 30));
    }

    if (!mounted) return;
    _closePaying();
    setState(() => _busy = false);

    switch (outcome.state) {
      case 'paid':
        await _activate(user, outcome.subscription, phone, firstTime);
        if (!mounted) return;
        AppRoutes.replaceWithPremiumWelcome(
          context,
          planName: plan.title,
          result: true,
        );

      case 'failed':
        final error = outcome.message ?? tr('Payment could not be completed. Please try again.');

        // A problem with the number itself: ask for it again next time.
        if (firstTime && PaymentProblem.of(error) == PaymentProblem.number) {
          _enteredPhone = null;
        }

        final retry = await _PaymentResultDialog.show(
          context,
          message: error,
          onHelp: _hasWhatsApp ? () => _openWhatsApp(plan: plan, phone: phone) : null,
        );
        if (retry == true && mounted) _subscribe();

      default:
        // Still pending and the user closed the dialog: nothing else to do.
        break;
    }
  }

  /// Sends the charge, then waits for the answer.
  Future<_PayOutcome> _startPayment(
    PremiumPlan plan,
    String phone,
    UserProvider user,
    bool firstTime,
  ) async {
    String reference;

    try {
      final info = await PackageInfo.fromPlatform();

      // The server answers at once with a reference and sends the PIN
      // prompt to the phone in the background.
      final res = await ApiService().post(
        'subscription/subscribe',
        {
          'plan_id': plan.id,
          'phone': phone,
          'platform': Platform.operatingSystem,
          'app_version': info.version,
          'async': true,
        },
        requireAuth: true,
        timeout: const Duration(seconds: 30),
      );

      if (res is! Map) {
        return _PayOutcome.failed(tr('Something went wrong. Please try again.'));
      }
      if (res['status'] == false) {
        return _PayOutcome.failed(
          res['message']?.toString() ?? tr('Something went wrong. Please try again.'),
        );
      }

      reference = res['reference']?.toString() ?? '';
      if (reference.isEmpty) {
        return _PayOutcome.failed(tr('Something went wrong. Please try again.'));
      }
    } on ApiException catch (e) {
      final m = e.message.toLowerCase();
      if (m.contains('timed out') || m.contains('connection lost')) {
        // The server may have started the charge: find it instead of guessing.
        reference = 'latest';
      } else {
        return _PayOutcome.failed(_messageOf(e));
      }
    } catch (e) {
      debugPrint('Subscribe failed: $e');
      return _PayOutcome.failed(_messageOf(e));
    }

    // The number is linked to the account only when the payment succeeds
    // (see _activate). Until then it's kept in _enteredPhone for a retry.

    _reference = reference == 'latest' ? null : reference;
    return _poll(reference, _maxWait);
  }

  _PayOutcome _notStarted() => _PayOutcome.failed(
    tr("We couldn't start the payment. Check your internet and try again."),
  );

  /// Asks the server every 2 seconds until the payment is paid or failed,
  /// or [maxWait] runs out (then 'pending').
  Future<_PayOutcome> _poll(String reference, Duration maxWait) async {
    final until = DateTime.now().add(maxWait);
    var ref = reference;
    var misses = 0;

    while (mounted && DateTime.now().isBefore(until)) {
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) break;

      try {
        final r = await ApiService().get(
          'subscription/payments/$ref',
          useSaved: false, // an old answer says nothing about this payment
          requireAuth: true,
          timeout: const Duration(seconds: 10),
        );
        if (r is! Map) continue;

        // "latest" resolved to a real payment: follow that one from now on.
        final real = r['reference']?.toString() ?? '';
        if (ref == 'latest' && real.isNotEmpty && real == _previous) {
          // Still the last try: this one hasn't reached the server.
          if (++misses >= 3) return _notStarted();
          continue;
        }
        if (real.isNotEmpty) {
          ref = real;
          _reference = real;
        }

        final state = r['state']?.toString() ?? 'pending';
        if (state == 'paid' || state == 'failed') {
          final sub = r['subscription'];
          return _PayOutcome(
            state,
            message: r['message']?.toString(),
            subscription: sub is Map ? Map<String, dynamic>.from(sub) : null,
          );
        }
      } on ApiException catch (e) {
        // "latest" found nothing: the request never reached the server.
        if (e.statusCode == 404 && ref == 'latest' && ++misses >= 3) {
          return _notStarted();
        }
      } catch (_) {
        // A dropped check: just ask again.
      }
    }

    return const _PayOutcome('pending');
  }

  /// Plus is on: save it in the app (and the number, on a first payment).
  Future<void> _activate(
    UserProvider user,
    Map<String, dynamic>? subscription,
    String phone,
    bool firstTime,
  ) async {
    if (subscription != null) await user.setSubscription(subscription);
    if (firstTime) {
      await user.setPhone(phone);
      _enteredPhone = null;
    }
  }

  void _showPaying(PremiumPlan plan, String phone, {bool checking = false}) {
    _payDialogOpen = true;
    _PayingDialog.show(
      context,
      phone: phone,
      price: plan.price,
      checking: checking,
      onHelp: _hasWhatsApp ? () => _openWhatsApp(plan: plan, phone: phone) : null,
    );
  }

  void _closePaying() {
    if (!_payDialogOpen || !mounted) return;
    _payDialogOpen = false;
    Navigator.of(context, rootNavigator: true).pop();
  }

  // ------------------------------------------------------------ help

  /// Support WhatsApp from the `support` config row (digits only).
  String get _whatsApp => (ConfigService.getGroup('support')['whatsapp'] ?? '')
      .replaceAll(RegExp(r'[^0-9]'), '');

  bool get _hasWhatsApp => _whatsApp.isNotEmpty;

  /// Opens WhatsApp with the payment details filled in.
  Future<void> _openWhatsApp({required PremiumPlan plan, String? phone}) async {
    final user = context.read<UserProvider>();
    var version = '';
    try {
      version = (await PackageInfo.fromPlatform()).version;
    } catch (_) {}

    final number = phone ?? (user.phone.isNotEmpty ? user.phone : null);
    final lines = [
      'Hi, I need help with my ${Constants.appNameStill} Plus payment.',
      '',
      'Plan: ${plan.title} (${plan.price})',
      if (number != null) 'Phone: ${formatSomaliPhone(number)}',
      if (_reference != null) 'Reference: $_reference',
      'Account: ${user.email}',
      if (version.isNotEmpty) 'App: v$version',
    ];

    final uri = Uri.https('wa.me', '/$_whatsApp', {'text': lines.join('\n')});
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    if (mounted) AppToast.info(context, tr("Couldn't open WhatsApp"));
  }

  /// Clean, user-facing text from any error.
  String _messageOf(Object e) {
    try {
      final m = (e as dynamic).message;
      if (m is String && m.trim().isNotEmpty) return m;
    } catch (_) {}
    final s = e.toString().replaceFirst('Exception: ', '');
    return s.isEmpty ? tr('Please try again.') : s;
  }

  // ------------------------------------------------------------ UI

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = theme.scaffoldBackgroundColor;
    final text = theme.colorScheme.onSurface;
    final sub = _sub(context);
    final plan = _plan;

    return PopScope(
      // Don't leave while a payment is waiting for the PIN.
      canPop: !_busy,
      child: Scaffold(
        backgroundColor: bg,
        // Bottom gap for the nav bar when there's no sticky button yet.
        body: SafeArea(
          top: false,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _Hero(
                  onClose: _busy ? null : () => Navigator.pop(context),
                ),
              ),

              // ---------- Plans ----------
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 4),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    tr('Choose your plan'),
                    style: TextStyle(
                      color: text,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: _plansSliver(sub),
              ),

              // ---------- Features ----------
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 30, 20, 8),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    tr('Everything in Plus'),
                    style: TextStyle(
                      color: text,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList.separated(
                  itemCount: _features.length,
                  separatorBuilder: (_, _) => const SizedBox.shrink(),
                  itemBuilder: (_, i) => _FeatureRow(feature: _features[i]),
                ),
              ),

              // ---------- Free vs Plus (collapsed) ----------
              const SliverPadding(
                padding: EdgeInsets.fromLTRB(20, 24, 20, 0),
                sliver: SliverToBoxAdapter(child: _CompareTable()),
              ),

              // ---------- Footer links ----------
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      Text(
                        tr('Pay with EVC Plus, ZAAD or SAHAL. Plus does not renew automatically. Renew anytime and the new time is added to what you have left.'),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: sub, fontSize: 12.5, height: 1.4),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          _LinkButton(
                            tr('Terms'),
                            () => AppRoutes.openWebPage(
                              context,
                              path: 'terms',
                              title: tr('Terms & Conditions'),
                            ),
                          ),
                          _LinkButton(
                            tr('Privacy'),
                            () => AppRoutes.openWebPage(
                              context,
                              path: 'privacy',
                              title: tr('Privacy Policy'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // ---------- Sticky CTA (only once plans are loaded) ----------
        bottomNavigationBar: plan == null
            ? null
            : Container(
                decoration: BoxDecoration(
                  color: bg,
                  border: Border(top: BorderSide(color: _border(context))),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _LipButton(
                          label: trf('Get {0} Plus', [Constants.appNameStill]),
                          busy: _busy,
                          onTap: _subscribe,
                        ),
                        const SizedBox(height: 8),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: Text(
                            trf('{0} {1}. No auto-renew.', [plan.price, plan.period]),
                            key: ValueKey(plan),
                            style: TextStyle(
                              color: sub,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  /// Loading spinner, error with retry, or the plan tiles side by side.
  Widget _plansSliver(Color sub) {
    if (_loading) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: CircularProgressIndicator(color: _indigo)),
        ),
      );
    }

    if (_error != null || _plans.isEmpty) {
      return SliverToBoxAdapter(
        child: Column(
          children: [
            Text(
              _error ?? tr('No plans available right now.'),
              style: TextStyle(color: sub),
            ),
            TextButton(
              onPressed: _loadPlans,
              style: TextButton.styleFrom(foregroundColor: AppTheme.accentText(context)),
              child: Text(
                tr('Try again'),
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      );
    }

    return SliverToBoxAdapter(
      child: Padding(
        // Room for the "Save %" ribbon above the tiles.
        padding: const EdgeInsets.only(top: 18),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _plans.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(
                  child: _PlanCard(
                    plan: _plans[i],
                    selected: i == _selected,
                    onTap: () => _selectPlan(i),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// Plan tile: gradient + glow when selected, outlined when not
// =====================================================================
class _PlanCard extends StatelessWidget {
  final PremiumPlan plan;
  final bool selected;
  final VoidCallback onTap;

  const _PlanCard({
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = theme.cardTheme.color ?? theme.colorScheme.surface;
    final onSurface = theme.colorScheme.onSurface;
    final subIdle = _sub(context);
    final border = _border(context);

    // 15.0 -> "$15" + ".00"
    final whole = '\$${plan.amount.truncate()}';
    final cents = '.${plan.amount.toStringAsFixed(2).split('.').last}';

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      // One value (0 = idle, 1 = selected) drives every change, so the
      // scale, colours, glow and check all move together smoothly.
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: selected ? 1 : 0),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) {
          final text = Color.lerp(onSurface, Colors.white, t)!;
          final sub = Color.lerp(
            subIdle,
            Colors.white.withValues(alpha: 0.8),
            t,
          )!;

          return Transform.scale(
            scale: 0.96 + 0.04 * t,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Color.lerp(border, Colors.transparent, t)!,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _indigo.withValues(alpha: 0.35 * t),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Gradient fades in over the plain card.
                      Positioned.fill(
                        child: Opacity(
                          opacity: t,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [_indigo, _purple],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 24, 14, 16),
                        child: Column(
                          children: [
                            // Plan name
                            Text(
                              plan.title.toUpperCase(),
                              style: TextStyle(
                                color: sub,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Big price
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: whole,
                                    style: TextStyle(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w900,
                                      height: 1,
                                      color: text,
                                    ),
                                  ),
                                  TextSpan(
                                    text: cents,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: text,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              plan.period,
                              style: TextStyle(
                                color: sub,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            const Spacer(),
                            const SizedBox(height: 14),

                            // Monthly equivalent / access length
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 7),
                              decoration: BoxDecoration(
                                color: Color.lerp(
                                  _indigo.withValues(alpha: 0.07),
                                  Colors.white.withValues(alpha: 0.16),
                                  t,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                plan.note ?? trf('{0} days access', [plan.days]),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color.lerp(
                                    AppTheme.accentText(context),
                                    Colors.white,
                                    t,
                                  ),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Check when selected
                Positioned(
                  top: 10,
                  right: 10,
                  child: Opacity(
                    opacity: t,
                    child: Transform.scale(
                      scale: 0.6 + 0.4 * t,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: _indigo, // on white, in both themes
                        ),
                      ),
                    ),
                  ),
                ),

                // "Save %" ribbon on top
                if (plan.badge != null)
                  Positioned(
                    top: -12,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFFFE082),
                              _yellow,
                              Color(0xFFFFB300),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: _yellow.withValues(alpha: 0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Text(
                          plan.badge!,
                          style: const TextStyle(
                            color: _navy,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// =====================================================================
// Phone helpers
// =====================================================================

/// "615123456" -> "+252 61 512 3456". Anything else is returned as is.
String formatSomaliPhone(String phone) {
  final d = phone.replaceAll(RegExp(r'\D'), '');
  if (d.length != 9) return phone;
  return '+252 ${d.substring(0, 2)} ${d.substring(2, 5)} ${d.substring(5)}';
}

/// Formats while typing: "615123456" -> "61 512 3456".
/// Accepts pasted "+252 61…" or "061…" and keeps only the 9 digits.
class _SomaliPhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var d = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (d.length > 9 && d.startsWith('252')) d = d.substring(3);
    d = d.replaceFirst(RegExp(r'^0+'), '');
    if (d.length > 9) d = d.substring(0, 9);

    final b = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (i == 2 || i == 5) b.write(' ');
      b.write(d[i]);
    }
    final text = b.toString();

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Small "Need help? WhatsApp us" link used on every payment step.
class _WhatsAppHelp extends StatelessWidget {
  final VoidCallback onTap;

  const _WhatsAppHelp({required this.onTap});

  static const _green = Color(0xFF25D366);

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: _green,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      ),
      icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 18),
      label: Text(
        tr('Need help? WhatsApp us'),
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
    );
  }
}

// =====================================================================
// Phone number sheet (first payment only)
// =====================================================================
class _PhoneSheet extends StatefulWidget {
  final PremiumPlan plan;
  final VoidCallback? onHelp;

  const _PhoneSheet({required this.plan, this.onHelp});

  /// Returns a 9-digit number (e.g. 615123456), or null if closed.
  static Future<String?> show(
    BuildContext context, {
    required PremiumPlan plan,
    VoidCallback? onHelp,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _PhoneSheet(plan: plan, onHelp: onHelp),
    );
  }

  @override
  State<_PhoneSheet> createState() => _PhoneSheetState();
}

class _PhoneSheetState extends State<_PhoneSheet> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// "61 512 3456" -> "615123456", or null if invalid.
  static String? _normalize(String raw) {
    var d = raw.replaceAll(RegExp(r'\D'), '');
    if (d.length > 9 && d.startsWith('252')) d = d.substring(3);
    d = d.replaceFirst(RegExp(r'^0+'), '');
    return RegExp(r'^[679]\d{8}$').hasMatch(d) ? d : null;
  }

  void _submit() {
    final phone = _normalize(_controller.text);
    if (phone == null) {
      setState(() => _error = tr('Enter a valid number, e.g. 61 512 3456'));
      return;
    }
    Navigator.pop(context, phone);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = _sub(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        12 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              tr('Pay with mobile money'),
              style: TextStyle(
                color: text,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${trf('{0} plan', [widget.plan.title])} · ${widget.plan.price}\n'
              '${tr("You'll get a prompt on your phone to enter your PIN.")}',
              style: TextStyle(color: sub, fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _controller,
              autofocus: true,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              inputFormatters: [_SomaliPhoneFormatter()],
              onSubmitted: (_) => _submit(),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              style: TextStyle(
                color: text,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
              decoration: InputDecoration(
                labelText: tr('EVC Plus, ZAAD or SAHAL number'),
                hintText: '61 512 3456',
                prefixText: '+252  ',
                prefixStyle: TextStyle(
                  color: sub,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
                errorText: _error,
                helperText:
                    tr("This number will be linked to your account and can't be changed later."),
                helperMaxLines: 2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: _indigo, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            _LipButton(label: trf('Pay {0}', [widget.plan.price]), onTap: _submit),
            if (widget.onHelp != null) ...[
              const SizedBox(height: 6),
              Center(child: _WhatsAppHelp(onTap: widget.onHelp!)),
            ],
          ],
        )),
      ),
    );
  }
}

// =====================================================================
// Paying dialog: stays open until the payment is paid or failed
// =====================================================================
class _PayingDialog extends StatefulWidget {
  final String phone;
  final String price;
  final bool checking;
  final VoidCallback? onHelp;

  const _PayingDialog({
    required this.phone,
    required this.price,
    this.checking = false,
    this.onHelp,
  });

  static void show(
    BuildContext context, {
    required String phone,
    required String price,
    bool checking = false,
    VoidCallback? onHelp,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (_) => _PayingDialog(
        phone: phone,
        price: price,
        checking: checking,
        onHelp: onHelp,
      ),
    );
  }

  @override
  State<_PayingDialog> createState() => _PayingDialogState();
}

class _PayingDialogState extends State<_PayingDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.colorScheme.onSurface;
    final sub = _sub(context);
    final border = _border(context);

    final title = widget.checking ? tr('Checking your payment') : tr('Confirm on your phone');
    final body = widget.checking
        ? tr('One moment, we are checking the result.')
        : tr('Enter your PIN on your phone to approve the payment.');

    return PopScope(
      canPop: false, // stays until the payment has an answer
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Pulsing phone
                ScaleTransition(
                  scale: Tween(begin: 0.92, end: 1.08).animate(
                    CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
                  ),
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _indigo.withValues(alpha: 0.12),
                    ),
                    child: Icon(
                      Icons.phonelink_ring_rounded,
                      color: AppTheme.accentText(context),
                      size: 38,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: text,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: sub, fontSize: 14.5, height: 1.4),
                ),
                const SizedBox(height: 18),

                // Amount + phone, one per row
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border, width: 1.5),
                  ),
                  child: Column(
                    children: [
                      _InfoRow(label: tr('Amount'), value: widget.price),
                      Divider(height: 18, color: border),
                      _InfoRow(
                        label: tr('Phone'),
                        value: formatSomaliPhone(widget.phone),
                        icon: Icons.phone_android_rounded,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    minHeight: 5,
                    color: _indigo,
                    backgroundColor: _indigo.withValues(alpha: 0.12),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.checking ? tr('Checking…') : tr('Waiting for your PIN…'),
                  style: TextStyle(
                    color: sub,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (widget.onHelp != null) ...[
                  const SizedBox(height: 6),
                  _WhatsAppHelp(onTap: widget.onHelp!),
                ] else
                  const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Amount ........ $15.00" row in the paying dialog.
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;

  const _InfoRow({required this.label, required this.value, this.icon});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = _sub(context);

    return LayoutBuilder(builder: (_, box) => Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: sub, fontSize: 13.5, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 8),
        if (icon != null) ...[
          Icon(icon, size: 16, color: AppTheme.accentText(context)),
          const SizedBox(width: 6),
        ],
        // Big letters: the value gets smaller instead of being cut off.
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: box.maxWidth * 0.6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: text,
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ],
    ));
  }
}

// =====================================================================
// Result dialog: failed (Try again) or not confirmed (Check again)
// =====================================================================
class _PaymentResultDialog extends StatelessWidget {
  final String message;
  final bool unconfirmed;
  final VoidCallback? onHelp;

  const _PaymentResultDialog({
    required this.message,
    this.unconfirmed = false,
    this.onHelp,
  });

  /// True when the user taps the main button (Try again / Check again).
  static Future<bool?> show(
    BuildContext context, {
    required String message,
    bool unconfirmed = false,
    VoidCallback? onHelp,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _PaymentResultDialog(
        message: message,
        unconfirmed: unconfirmed,
        onHelp: onHelp,
      ),
    );
  }

  /// Picks a title, icon and colour from the message.
  (String, IconData, Color) get _style {
    if (unconfirmed) {
      return (
        tr('Not confirmed yet'),
        Icons.hourglass_top_rounded,
        const Color(0xFFFF8A00),
      );
    }
    return switch (PaymentProblem.of(message)) {
      PaymentProblem.balance => (
        tr('Not enough balance'),
        Icons.account_balance_wallet_rounded,
        const Color(0xFFFF8A00),
      ),
      PaymentProblem.pin => (
        tr('Wrong PIN'),
        Icons.lock_rounded,
        const Color(0xFFFF4D67),
      ),
      PaymentProblem.cancelled => (
        tr('Payment cancelled'),
        Icons.cancel_rounded,
        const Color(0xFF586380),
      ),
      PaymentProblem.number => (
        tr('Check your number'),
        Icons.phone_disabled_rounded,
        const Color(0xFFFF8A00),
      ),
      PaymentProblem.connection => (
        tr('Connection problem'),
        Icons.wifi_off_rounded,
        const Color(0xFF586380),
      ),
      PaymentProblem.other => (
        tr('Payment failed'),
        Icons.error_rounded,
        const Color(0xFFFF4D67),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = _sub(context);
    final (title, icon, color) = _style;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.12),
                ),
                child: Icon(icon, color: color, size: 38),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: text,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(color: sub, fontSize: 14.5, height: 1.4),
              ),
              const SizedBox(height: 24),
              _LipButton(
                label: unconfirmed ? tr('Check again') : tr('Try again'),
                onTap: () => Navigator.pop(context, true),
              ),
              const SizedBox(height: 4),
              if (onHelp != null) _WhatsAppHelp(onTap: onHelp!),
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                style: TextButton.styleFrom(foregroundColor: sub),
                child: Text(
                  tr('Close'),
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// Hero: navy block with title and floating card stack
// =====================================================================
class _Hero extends StatelessWidget {
  final VoidCallback? onClose;

  const _Hero({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _navy,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
  tooltip: tr('Close'),
                onPressed: onClose,
                icon: Icon(
                  Icons.close_rounded,
                  color: Colors.white.withValues(
                    alpha: onClose == null ? 0.3 : 1,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _yellow,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              trf('{0} Plus', [Constants.appNameStill]),
                              style: const TextStyle(
                                color: _navy,
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          FitWords(
                            tr('Study smarter, ace your exams'),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            tr('Unlock every study mode, study offline and learn without ads.'),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.75),
                              fontSize: 15,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const _CardStack(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Three tilted flashcards — the visual signature of the hero.
class _CardStack extends StatelessWidget {
  const _CardStack();

  @override
  Widget build(BuildContext context) {
    Widget card(Color c, double angle, Offset o, {String? label}) =>
        Transform.translate(
          offset: o,
          child: Transform.rotate(
            angle: angle,
            child: Container(
              width: 74,
              height: 96,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Color.lerp(c, Colors.black, 0.3)!,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: label == null
                  ? null
                  : Text(label, style: const TextStyle(fontSize: 34)),
            ),
          ),
        );

    return SizedBox(
      width: 100,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          card(_purple, -0.22, const Offset(-12, 6)),
          card(const Color(0xFF18AE79), 0.18, const Offset(12, 4)),
          card(_indigo, 0, Offset.zero, label: '🎓'),
        ],
      ),
    );
  }
}

// =====================================================================
// Pieces
// =====================================================================
/// Minimal row: check + title, one line.
class _FeatureRow extends StatelessWidget {
  final _Feature feature;

  const _FeatureRow({required this.feature});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(Icons.check_rounded, color: AppTheme.accentText(context), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              tr(feature.title),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Free vs Plus comparison. Collapsed by default; tap the header to open.
class _CompareTable extends StatefulWidget {
  const _CompareTable();

  @override
  State<_CompareTable> createState() => _CompareTableState();
}

class _CompareTableState extends State<_CompareTable> {
  static const _rows = [
    ('Create flashcard sets', true, true),
    ('Flashcards mode', true, true),
    ('Learn mode', false, true),
    ('Practice tests', false, true),
    ('Study offline', false, true),
    ('Ad-free', false, true),
  ];

  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = _sub(context);
    final border = _border(context);

    Widget mark(bool on, {bool plus = false}) => SizedBox(
      width: 56,
      child: Icon(
        on ? Icons.check_circle_rounded : Icons.remove_rounded,
        size: 22,
        color: on ? (plus ? AppTheme.accentText(context) : sub) : sub.withValues(alpha: 0.4),
      ),
    );

    Widget head(String t, {bool plus = false}) => SizedBox(
      width: 56,
      child: Text(
        t,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: plus ? AppTheme.accentText(context) : sub,
          fontWeight: FontWeight.w900,
          fontSize: 13.5,
        ),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Tappable header
          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      tr('Compare Free vs Plus'),
                      style: TextStyle(
                        color: text,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.keyboard_arrow_down_rounded, color: sub),
                  ),
                ],
              ),
            ),
          ),

          // Rows, slide open
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: !_open
                ? const SizedBox(width: double.infinity)
                : Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                        decoration: BoxDecoration(
                          border: Border(top: BorderSide(color: border)),
                        ),
                        child: Row(
                          children: [
                            const Spacer(),
                            head(tr('Free')),
                            head(tr('Plus'), plus: true),
                          ],
                        ),
                      ),
                      for (final r in _rows)
                        Container(
                          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                          decoration: BoxDecoration(
                            border: Border(top: BorderSide(color: border)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  tr(r.$1),
                                  style: TextStyle(
                                    color: text,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              mark(r.$2),
                              mark(r.$3, plus: true),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Big indigo button with a solid bottom lip that presses down.
class _LipButton extends StatefulWidget {
  final String label;
  final bool busy;
  final VoidCallback onTap;

  const _LipButton({
    required this.label,
    required this.onTap,
    this.busy = false,
  });

  @override
  State<_LipButton> createState() => _LipButtonState();
}

class _LipButtonState extends State<_LipButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.busy ? null : widget.onTap,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        height: 56,
        width: double.infinity,
        alignment: Alignment.center,
        transform: Matrix4.translationValues(0, _down ? 3 : 0, 0),
        decoration: BoxDecoration(
          color: _indigo,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: _indigoDark, offset: Offset(0, _down ? 1 : 4)),
          ],
        ),
        child: widget.busy
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                widget.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
      ),
    );
  }
}

class _LinkButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _LinkButton(this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: AppTheme.accentText(context),
        visualDensity: VisualDensity.compact,
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      ),
    );
  }
}
