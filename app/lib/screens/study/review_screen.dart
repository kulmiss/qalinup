import 'package:flutter/material.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_logger.dart';
import '../../l10n/l10n.dart';
import '../../services/review_service.dart';
import '../../widgets/custom_app_bar.dart';
import 'flashcards_study_screen.dart';
import '../../Utils/app_theme.dart';

/// Smart review: the cards that are due now, mixed from all your sets.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  static const _tag = 'ReviewScreen';

  ReviewData? _data;
  String? _error;
  DateTime _started = DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _error = null;
      _data = null;
    });
    try {
      final data = await ReviewService.fetch();
      if (!mounted) return;
      setState(() {
        _data = data;
        _started = DateTime.now();
      });
    } catch (e) {
      AppLogger.w('Review load failed: $e', _tag);
      if (mounted) setState(() => _error = AppErrors.friendly(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data != null && data.cards.isNotEmpty) {
      final n = data.cards.length;
      return FlashcardsStudyScreen(
        setId: 0, // mixed sets: the session is logged per set below
        title: n == 1
            ? tr('Review · 1 card')
            : trf('Review · {0} cards', [n]),
        cards: [for (final c in data.cards) c.card],
        logSession: false,
        closeLabel: tr('Done'),
        roundItems: (results) => ReviewService.roundItems(
          results,
          data.cards,
          DateTime.now().difference(_started),
        ),
        onResults: (results, _) => ReviewService.saveRound(
          results,
          data.cards,
          DateTime.now().difference(_started),
        ),
      );
    }

    final bg = Theme.of(context).scaffoldBackgroundColor;
    return Scaffold(
      backgroundColor: bg,
      appBar: CustomAppBar(
        backgroundColor: bg,
        leading: AppBarCircularButton(
          icon: Icons.close_rounded,
          iconSize: 20,
          tooltip: tr('Close'),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(tr('Review')),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: _error != null
              ? _Message(
                  icon: Icons.wifi_off_rounded,
                  title: tr("Couldn't load your cards"),
                  body: _error!,
                  button: tr('Try again'),
                  onPressed: _load,
                )
              : data == null
              ? const CircularProgressIndicator()
              : _Message(
                  icon: Icons.check_circle_rounded,
                  title: tr('All caught up!'),
                  body: _nextText(data.nextDueAt),
                  button: tr('Done'),
                  onPressed: () => Navigator.pop(context),
                ),
        ),
      ),
    );
  }

  static String _nextText(DateTime? next) {
    if (next == null) {
      return tr('Study some flashcards and they will come back here right before you forget them.');
    }
    final minutes = next.difference(DateTime.now()).inMinutes;
    if (minutes < 60) return tr('Your next cards come back in less than an hour.');
    final hours = (minutes / 60).round();
    if (hours == 1) return tr('Your next cards come back in 1 hour.');
    if (hours < 24) return trf('Your next cards come back in {0} hours.', [hours]);
    final days = (hours / 24).round();
    return days == 1
        ? tr('Your next cards come back in 1 day.')
        : trf('Your next cards come back in {0} days.', [days]);
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final String button;
  final VoidCallback onPressed;

  const _Message({
    required this.icon,
    required this.title,
    required this.body,
    required this.button,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: AppTheme.accentText(context)),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant,
              fontSize: 15,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: onPressed, child: Text(button)),
        ],
      ),
    );
  }
}
