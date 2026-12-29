import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../models/study_set.dart';
import '../../widgets/ad_widgets.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/study_set_widgets.dart';
import '../../Utils/app_theme.dart';
import '../../widgets/scroll_when_small.dart';

/// All cards of a set, filterable by progress / starred, sortable A–Z.
class SetCardsScreen extends StatefulWidget {
  final String title;
  final List<Flashcard> cards;
  final Map<int, String> status;

  /// Shared with the set page, so stars stay in sync both ways.
  final Set<int> starred;
  final Future<void> Function(int cardId) onToggleStar;

  final CardGroup? initialFilter;
  final bool initialStarredOnly;

  const SetCardsScreen({
    super.key,
    required this.title,
    required this.cards,
    required this.status,
    required this.starred,
    required this.onToggleStar,
    this.initialFilter,
    this.initialStarredOnly = false,
  });

  @override
  State<SetCardsScreen> createState() => _SetCardsScreenState();
}

class _SetCardsScreenState extends State<SetCardsScreen> {
  late CardGroup? _filter = widget.initialFilter;
  late bool _starredOnly = widget.initialStarredOnly;
  bool _alphabetical = false;

  Future<void> _toggle(int id) async {
    final f = widget.onToggleStar(id);
    setState(() {});
    await f;
    if (mounted) setState(() {});
  }

  CardGroup _groupOf(Flashcard c) => CardGroup.of(c, widget.status);

  List<Flashcard> get _visible {
    final list = widget.cards.where((c) {
      if (_starredOnly) return widget.starred.contains(c.id);
      return _filter == null || _groupOf(c) == _filter;
    }).toList();
    if (_alphabetical) {
      list.sort((a, b) => a.term.toLowerCase().compareTo(b.term.toLowerCase()));
    }
    return list;
  }

  void _select({CardGroup? filter, bool starred = false}) => setState(() {
    _filter = filter;
    _starredOnly = starred;
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = theme.scaffoldBackgroundColor;
    final cards = _visible;

    return Scaffold(
      // Banner (free users only).
      bottomNavigationBar: const BannerAdBox(),
      backgroundColor: bg,
      appBar: CustomAppBar(
        backgroundColor: bg,
        showBackButton: true,
        title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: [
          AppBarCircularButton(
            icon: _alphabetical
                ? Icons.sort_by_alpha_rounded
                : Icons.format_list_numbered_rounded,
            iconSize: 20,
            tooltip: _alphabetical ? tr('Sorted A–Z') : tr('Original order'),
            onPressed: () => setState(() => _alphabetical = !_alphabetical),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
              children: [
                CardFilterChip(
                  label: tr('All'),
                  count: widget.cards.length,
                  selected: _filter == null && !_starredOnly,
                  onTap: () => _select(),
                ),
                const SizedBox(width: 8),
                CardFilterChip(
                  label: tr('Starred'),
                  icon: Icons.star_rounded,
                  count: widget.starred.length,
                  selected: _starredOnly,
                  onTap: () => _select(starred: true),
                ),
                for (final g in CardGroup.values) ...[
                  const SizedBox(width: 8),
                  CardFilterChip(
                    label: tr(g.label),
                    icon: g.icon,
                    count: CardGroup.count(widget.cards, widget.status, g),
                    selected: !_starredOnly && _filter == g,
                    onTap: () => _select(filter: g),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: cards.isEmpty
                ? _empty(theme)
                : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              itemCount: cards.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => TermTile(
                card: cards[i],
                group: _groupOf(cards[i]),
                starred: widget.starred.contains(cards[i].id),
                onStar: () => _toggle(cards[i].id),
                onTap: () => showCardPreview(context, cards[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty(ThemeData theme) => ScrollWhenSmall(child: Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          _starredOnly
              ? Icons.star_border_rounded
              : (_filter?.icon ?? Icons.style_outlined),
          size: 48,
          color: AppTheme.accentText(context),
        ),
        const SizedBox(height: 10),
        Text(
          _starredOnly
              ? tr('No starred cards yet — tap ☆ on a card')
              : switch (_filter) {
            CardGroup.mastered => tr('Nothing mastered yet'),
            CardGroup.learning => tr('Nothing to relearn 🎉'),
            CardGroup.notStudied => tr("You've seen every card"),
            null => tr('No cards'),
          },
          style: TextStyle(
            color: subtextOf(theme),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  ));
}

class CardFilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const CardFilterChip({
    super.key,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtext = subtextOf(theme);

    return Material(
      color: selected
          ? scheme.primary.withValues(alpha: 0.12)
          : cardColorOf(theme),
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? scheme.primary : borderOf(theme),
          width: 1.5,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 15, color: selected ? AppTheme.accentText(context) : subtext),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? AppTheme.accentText(context) : scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '$count',
                  style: TextStyle(
                    color: selected ? AppTheme.accentText(context) : subtext,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
