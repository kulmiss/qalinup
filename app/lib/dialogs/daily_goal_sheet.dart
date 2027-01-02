import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Utils/app_errors.dart';
import '../Utils/app_logger.dart';
import '../l10n/l10n.dart';
import '../providers/user_provider.dart';
import '../services/api_service.dart';
import '../Utils/app_theme.dart';

/// Pick how many cards to study a day (from home and from Settings).
class DailyGoalSheet extends StatefulWidget {
  const DailyGoalSheet({super.key});

  /// What the server accepts; null = no goal.
  static const List<int?> options = [10, 20, 30, 50, null];

  /// "20 cards a day" / "No goal".
  static String label(int? cards) =>
      cards == null ? tr('No goal') : trf('{0} cards a day', [cards]);

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const DailyGoalSheet(),
  );

  @override
  State<DailyGoalSheet> createState() => _DailyGoalSheetState();
}

class _DailyGoalSheetState extends State<DailyGoalSheet> {
  late int? _selected = context.read<UserProvider>().dailyGoal;
  bool _saving = false;
  String? _error;

  Future<void> _pick(int? cards) async {
    if (_saving) return;
    final user = context.read<UserProvider>();
    if (cards == user.dailyGoal) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _selected = cards;
      _saving = true;
      _error = null;
    });
    try {
      await ApiService().post('user/daily-goal', {
        'cards': cards,
      }, requireAuth: true);
      await user.setDailyGoal(cards);
      AppLogger.i('Daily goal: ${cards ?? 'none'}', 'DailyGoal');
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _selected = user.dailyGoal;
        _saving = false;
        _error = AppErrors.friendly(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              tr('Daily goal'),
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              tr('How many cards do you want to study a day?'),
              style: TextStyle(
                color: scheme.onSurface.withValues(alpha: 0.6),
                fontSize: 13,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: TextStyle(color: scheme.error)),
            ],
            const SizedBox(height: 16),
            for (final cards in DailyGoalSheet.options) ...[
              _option(cards, scheme),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }

  Widget _option(int? cards, ColorScheme scheme) {
    final selected = cards == _selected;
    return Material(
      color: selected
          ? scheme.primary.withValues(alpha: 0.12)
          : scheme.onSurface.withValues(alpha: 0.04),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => _pick(cards),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Icon(
                cards == null
                    ? Icons.do_not_disturb_on_outlined
                    : Icons.flag_rounded,
                color: selected
                    ? AppTheme.accentText(context)
                    : scheme.onSurface.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  DailyGoalSheet.label(cards),
                  style: TextStyle(
                    color: selected ? AppTheme.accentText(context) : scheme.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (selected)
                _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : Icon(Icons.check_circle_rounded, color: AppTheme.accentText(context)),
            ],
          ),
        ),
      ),
    );
  }
}
