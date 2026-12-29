import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../Utils/app_logger.dart';
import '../Utils/app_routes.dart';
import '../l10n/l10n.dart';
import '../models/achievement.dart';
import '../services/api_service.dart';
import 'custom_app_bar.dart';
import 'post_card.dart';
import 'auto_text.dart';
import '../Utils/app_theme.dart';

// =====================================================================
// Quizlet design tokens: flat cards, 2px border, solid bottom "lip"
// =====================================================================
class _Q {
  static const indigo = Color(0xFF4255FF);
  static const indigoDark = Color(0xFF2E3BC7);
  static const yellow = Color(0xFFFFCD1F);
  static const radius = 16.0;

  static Color card(BuildContext c) {
    final t = Theme.of(c);
    return t.cardTheme.color ?? t.colorScheme.surface;
  }

  static Color border(BuildContext c) {
    final t = Theme.of(c);
    return t.dividerTheme.color ??
        (t.brightness == Brightness.dark
            ? const Color(0xFF2E3856)
            : const Color(0xFFEDEFF4));
  }

  static Color text(BuildContext c) => Theme.of(c).colorScheme.onSurface;

  static Color sub(BuildContext c) {
    final t = Theme.of(c);
    return t.textTheme.bodyMedium?.color ?? t.colorScheme.onSurfaceVariant;
  }

  static Color shade(Color c, [double amt = 0.22]) =>
      Color.lerp(c, Colors.black, amt)!;
}

const _grayscale = ColorFilter.matrix([
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0, 0, 0, 1, 0,
]);

/// Quizlet-style card. Presses down onto its lip when tappable.
class _QCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Color? color;
  final Color? edge;

  /// Flat: 1px border, no bottom lip, no press animation.
  final bool flat;

  const _QCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.edge,
    this.flat = false,
  });

  @override
  State<_QCard> createState() => _QCardState();
}

class _QCardState extends State<_QCard> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap != null && !widget.flat && _down != v) {
      setState(() => _down = v);
    }
  }

  @override
  Widget build(BuildContext context) {
    final edge = widget.edge ?? _Q.border(context);
    return GestureDetector(
      onTap: widget.onTap,
      // Without an onTap this card is no button, also not for screen readers.
      onTapDown: widget.onTap == null ? null : (_) => _set(true),
      onTapUp: widget.onTap == null ? null : (_) => _set(false),
      onTapCancel: widget.onTap == null ? null : () => _set(false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: Matrix4.translationValues(0, _down ? 3 : 0, 0),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: widget.color ?? _Q.card(context),
          borderRadius: BorderRadius.circular(_Q.radius),
          border: Border.all(color: edge, width: widget.flat ? 1 : 2),
          boxShadow: widget.flat
              ? null
              : [BoxShadow(color: edge, offset: Offset(0, _down ? 1 : 4))],
        ),
        child: widget.child,
      ),
    );
  }
}

/// Thin rounded progress bar.
class _QBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;

  const _QBar({required this.value, required this.color, this.height = 8});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0, 1)),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (_, v, _) => LinearProgressIndicator(
          value: v,
          minHeight: height,
          color: color,
          backgroundColor: _Q.border(context),
        ),
      ),
    );
  }
}

// =====================================================================
// Categories: one colour + name per metric
// =====================================================================
class _Category {
  final String name;
  final Color color;

  const _Category(this.name, this.color);

  static const _map = {
    'sets_created': _Category('Flashcard sets', Color(0xFF4255FF)),
    'cards_created': _Category('Flashcards', Color(0xFF7B61FF)),
    'posts_created': _Category('Posts', Color(0xFF18AE79)),
    'photos_posted': _Category('Photos', Color(0xFFFF7A59)),
    'likes_received': _Category('Likes received', Color(0xFFFF4D67)),
    'likes_given': _Category('Likes given', Color(0xFF2FA4E7)),
    'topics_used': _Category('Topics', Color(0xFFF5A623)),
    'study_sessions': _Category('Study sessions', Color(0xFF4255FF)),
    'cards_studied': _Category('Cards studied', Color(0xFF00A6A6)),
    'study_streak': _Category('Streaks', Color(0xFFFF6B1A)),
    'study_days': _Category('Study days', Color(0xFF8BC34A)),
    'sets_studied': _Category('Sets studied', Color(0xFF7B61FF)),
    'others_sets_studied': _Category("Others' sets", Color(0xFF2FA4E7)),
    'my_sets_studied_by_others': _Category('Helping others', Color(0xFFE91E8C)),
    'night_sessions': _Category('Night owl', Color(0xFF3F51B5)),
    'early_sessions': _Category('Early bird', Color(0xFFFFB300)),
    'friday_sessions': _Category('Fridays', Color(0xFF009688)),
    'account_age_days': _Category('Membership', Color(0xFF9C27B0)),
    'largest_set': _Category('Specials', Color(0xFF795548)),
    'plus_subscriptions': _Category('Plus', Color(0xFFFFCD1F)),
  };

  static const order = [
    'study_streak',
    'study_sessions',
    'cards_studied',
    'study_days',
    'sets_studied',
    'others_sets_studied',
    'sets_created',
    'cards_created',
    'my_sets_studied_by_others',
    'posts_created',
    'photos_posted',
    'likes_received',
    'likes_given',
    'topics_used',
    'night_sessions',
    'early_sessions',
    'friday_sessions',
    'account_age_days',
    'plus_subscriptions',
    'largest_set',
  ];

  static _Category of(String metric) =>
      _map[metric] ?? _Category(tr('Other'), Color(0xFF586380));
}

Future<List<Achievement>> _fetchAchievements() async {
  final res = await ApiService().get(
    'achievements',
    requireAuth: true,
    forceRefresh: true,
  );
  return (res as List)
      .map((e) => Achievement.fromJson(Map<String, dynamic>.from(e)))
      .toList();
}

// =====================================================================
// Profile section
// =====================================================================
class AchievementsSection extends StatefulWidget {
  const AchievementsSection({super.key});

  @override
  State<AchievementsSection> createState() => _AchievementsSectionState();
}

class _AchievementsSectionState extends State<AchievementsSection> {
  static const _tag = 'Achievements';

  List<Achievement> _items = [];
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final list = await _fetchAchievements();
      AppLogger.i(
        'Achievements: ${list.where((a) => a.unlocked).length}/${list.length}',
        _tag,
      );
      if (mounted) setState(() => _items = list);
    } catch (e) {
      AppLogger.e('Achievements load failed: $e', tag: _tag);
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openAll() async {
    await AppRoutes.openAchievements(context);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final unlocked = _items.where((a) => a.unlocked).toList()
      ..sort((a, b) => b.unlockedAt!.compareTo(a.unlockedAt!));
    final locked = _items.where((a) => !a.unlocked).toList()
      ..sort((a, b) => b.fraction.compareTo(a.fraction));
    final row = [
      ...unlocked.take(12),
      ...locked.take(unlocked.isEmpty ? 6 : 3),
    ];

    final header = Row(
      children: [
        Expanded(
          child: Text(
            tr('Achievements'),
            style: TextStyle(
              color: _Q.text(context),
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 8),
        if (!_loading && !_failed)
          TextButton(
            onPressed: _openAll,
            style: TextButton.styleFrom(foregroundColor: AppTheme.accentText(context)),
            child: AutoText(
              tr('View all'),
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
      ],
    );

    if (_loading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header,
          const SizedBox(height: 8),
          const _QCard(
            child: SizedBox(
              height: 120,
              child: Center(child: CircularProgressIndicator(color: _Q.indigo)),
            ),
          ),
        ],
      );
    }

    if (_failed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header,
          const SizedBox(height: 8),
          _QCard(
            onTap: _load,
            child: Row(
              children: [
                Icon(Icons.refresh_rounded, color: AppTheme.accentText(context)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    tr("Achievements didn't load. Tap to retry."),
                    style: TextStyle(
                      color: _Q.text(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        const SizedBox(height: 8),
        _SummaryCard(
          done: unlocked.length,
          total: _items.length,
          onTap: _openAll,
        ),
        if (row.isNotEmpty) ...[
          const SizedBox(height: 16),
          _QCard(
            flat: true,
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: SizedBox(
              height: 102 + MediaQuery.textScalerOf(context).scale(38),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: row.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (_, i) => _PopIn(
                  delay: Duration(milliseconds: 50 * i),
                  child: _MedalTile(
                    achievement: row[i],
                    onTap: () => showAchievementSheet(context, row[i]),
                  ),
                ),
              ),
            ),
          ),
        ],
        if (unlocked.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              tr('Study a set or share a post to earn your first badge.'),
              style: TextStyle(
                color: _Q.sub(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

/// Minimal summary: count, percent, thin bar. Flat, 1px border.
class _SummaryCard extends StatelessWidget {
  final int done;
  final int total;
  final VoidCallback onTap;

  const _SummaryCard({
    required this.done,
    required this.total,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sub = _Q.sub(context);
    final pct = total == 0 ? 0.0 : done / total;

    return _QCard(
      flat: true,
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  trf('{0} of {1} badges', [done, total]),
                  style: TextStyle(
                    color: _Q.text(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${(pct * 100).round()}%',
                style: TextStyle(color: sub, fontWeight: FontWeight.w700),
              ),
              Icon(Icons.chevron_right_rounded, color: sub, size: 22),
            ],
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: _QBar(value: pct, color: _Q.text(context), height: 6),
          ),
        ],
      ),
    );
  }
}

/// Badge card in the horizontal row, with a yellow "New" tag.
class _MedalTile extends StatelessWidget {
  final Achievement achievement;
  final VoidCallback onTap;

  const _MedalTile({required this.achievement, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final a = achievement;
    final isNew =
        a.unlocked &&
        DateTime.now().difference(a.unlockedAt!.toLocal()).inDays < 3;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 96,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                AchievementBadge(achievement: a, size: 84),
                if (isNew)
                  Positioned(
                    top: -10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _Q.yellow,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        tr('New'),
                        style: TextStyle(
                          color: Color(0xFF282E3E),
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              a.title,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: a.unlocked ? _Q.text(context) : _Q.sub(context),
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PopIn extends StatefulWidget {
  final Duration delay;
  final Widget child;

  const _PopIn({required this.delay, required this.child});

  @override
  State<_PopIn> createState() => _PopInState();
}

class _PopInState extends State<_PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: CurvedAnimation(parent: _c, curve: Curves.easeOutBack),
      child: FadeTransition(opacity: _c, child: widget.child),
    );
  }
}

// =====================================================================
// Full screen: filter tabs + badge grids per category
// =====================================================================
class AchievementsScreen extends StatefulWidget {
  /// When set, this badge's sheet pops up once the list loads
  /// (e.g. opened from an "achievement unlocked" notification).
  final String? openKey;

  const AchievementsScreen({super.key, this.openKey});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  static const _filters = ['All', 'Earned', 'In progress'];

  List<Achievement> _items = [];
  bool _loading = true;
  bool _failed = false;
  int _filter = 0;

  /// The openKey sheet is shown only once (not again on pull-to-refresh).
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final list = await _fetchAchievements();
      if (mounted) setState(() => _items = list);
      _openRequested(list);
    } catch (e) {
      AppLogger.e('Achievements screen load failed: $e', tag: 'Achievements');
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Pops up the badge from [AchievementsScreen.openKey], once.
  void _openRequested(List<Achievement> list) {
    final key = widget.openKey;
    if (_opened || key == null) return;

    final match = list.where((a) => a.key == key);
    if (match.isEmpty) return;
    _opened = true;

    // After the list has drawn, so the sheet slides in over it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) showAchievementSheet(context, match.first);
    });
  }

  bool _passes(Achievement a) => switch (_filter) {
    1 => a.unlocked,
    2 => !a.unlocked,
    _ => true,
  };

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;

    final byMetric = <String, List<Achievement>>{};
    for (final a in _items.where(_passes)) {
      byMetric.putIfAbsent(a.metric, () => []).add(a);
    }
    for (final list in byMetric.values) {
      list.sort((a, b) => a.goal.compareTo(b.goal));
    }
    final metrics = [
      ..._Category.order.where(byMetric.containsKey),
      ...byMetric.keys.where((m) => !_Category.order.contains(m)),
    ];
    final unlocked = _items.where((a) => a.unlocked).length;

    return Scaffold(
      backgroundColor: bg,
      appBar: CustomAppBar(
        backgroundColor: bg,
        showBackButton: true,
        title: Text(tr('Achievements')),
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: _Q.indigo))
            : _failed
            ? Center(
                child: TextButton.icon(
                  onPressed: _load,
                  style: TextButton.styleFrom(foregroundColor: AppTheme.accentText(context)),
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(tr('Try again')),
                ),
              )
            : RefreshIndicator(
                color: _Q.indigo,
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    _QCard(
                      child: Row(
                        children: [
                          _CountRing(done: unlocked, total: _items.length),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  trf('{0} of {1} earned', [unlocked, _items.length]),
                                  style: TextStyle(
                                    color: _Q.text(context),
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  tr('Tap a badge to see how to earn it'),
                                  style: TextStyle(color: _Q.sub(context)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    _FilterTabs(
                      labels: [for (final f in _filters) tr(f)],
                      selected: _filter,
                      onChanged: (i) => setState(() => _filter = i),
                    ),
                    if (metrics.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 48),
                        child: Center(
                          child: Text(
                            _filter == 1 || _items.isEmpty
                                ? tr('No badges yet. Study a set to earn one.')
                                : tr('Every badge is unlocked.'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _Q.sub(context),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    for (final m in metrics)
                      _CategorySection(
                        category: _Category.of(m),
                        items: byMetric[m]!,
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Underlined text tabs, like Quizlet's set/folder tabs.
class _FilterTabs extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  const _FilterTabs({
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: _Q.border(context), width: 2)),
      ),
      // Scrolls sideways when the labels don't fit (small phone, big text).
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              GestureDetector(
                onTap: () => onChanged(i),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(right: 22),
                  padding: const EdgeInsets.only(bottom: 10, top: 14),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: i == selected ? _Q.indigo : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  ),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      color: i == selected ? _Q.text(context) : _Q.sub(context),
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CountRing extends StatelessWidget {
  final int done;
  final int total;

  const _CountRing({required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    final value = total == 0 ? 0.0 : done / total;
    return SizedBox(
      width: 64,
      height: 64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => CircularProgressIndicator(
                value: v,
                strokeWidth: 7,
                strokeCap: StrokeCap.round,
                color: _Q.indigo,
                backgroundColor: _Q.border(context),
              ),
            ),
          ),
          Text(
            '${(value * 100).round()}%',
            style: TextStyle(
              color: _Q.text(context),
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  final _Category category;
  final List<Achievement> items;

  const _CategorySection({required this.category, required this.items});

  @override
  Widget build(BuildContext context) {
    final done = items.where((a) => a.unlocked).length;

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: _QCard(
        flat: true,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    tr(category.name),
                    style: TextStyle(
                      color: _Q.text(context),
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '$done / ${items.length}',
                  style: TextStyle(
                    color: _Q.sub(context),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 4),
              itemCount: items.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 18,
                crossAxisSpacing: 12,
                // Badge + up to two lines of title and two of progress.
                mainAxisExtent: 116 + MediaQuery.textScalerOf(context).scale(68),
              ),
              itemBuilder: (_, i) => _GridTile(
                achievement: items[i],
                onTap: () => showAchievementSheet(context, items[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridTile extends StatelessWidget {
  final Achievement achievement;
  final VoidCallback onTap;

  const _GridTile({required this.achievement, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final a = achievement;
    final sub = _Q.sub(context);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          AchievementBadge(achievement: a, size: 104),
          const SizedBox(height: 8),
          Text(
            a.title,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: a.unlocked ? _Q.text(context) : sub,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            a.unlocked ? tr('Earned') : a.progressLabel,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: a.unlocked
                  ? AppTheme.readable(Theme.of(context), _Category.of(a.metric).color)
                  : sub,
              fontSize: 12.5,
              height: 1.25,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Badge
// =====================================================================

/// Pointy-top hexagon with rounded corners, fitted to [size] and
/// shrunk by [inset]. Starts just before the top corner and runs
/// clockwise, so progress strokes begin at the top.
Path _hexPath(Size size, {double inset = 0, double corner = 0.16}) {
  final c = size.center(Offset.zero);
  final r = size.height / 2 - inset;
  final cr = r * corner; // corner rounding distance along each edge

  final v = [
    for (var i = 0; i < 6; i++)
      c +
          Offset(
            r * math.cos(math.pi / 3 * i - math.pi / 2),
            r * math.sin(math.pi / 3 * i - math.pi / 2),
          ),
  ];

  Offset toward(Offset from, Offset to) {
    final d = to - from;
    return from + d / d.distance * cr;
  }

  final p = Path();
  for (var i = 0; i < 6; i++) {
    final cur = v[i];
    final before = toward(cur, v[(i + 5) % 6]);
    final after = toward(cur, v[(i + 1) % 6]);
    i == 0 ? p.moveTo(before.dx, before.dy) : p.lineTo(before.dx, before.dy);
    p.quadraticBezierTo(cur.dx, cur.dy, after.dx, after.dy);
  }
  return p..close();
}

/// Earned: filled hexagon, white rim, darker bottom lip.
class _HexEarnedPainter extends CustomPainter {
  final Color color;
  final double rim;
  final double lip;

  _HexEarnedPainter({
    required this.color,
    required this.rim,
    required this.lip,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = _hexPath(size, inset: rim / 2 + lip / 2);
    Paint fill(Color c) => Paint()..color = c;
    Paint stroke(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = rim
      ..strokeJoin = StrokeJoin.round;

    final lipPath = path.shift(Offset(0, lip));
    final shade = _Q.shade(color);
    canvas
      ..drawPath(lipPath, fill(shade))
      ..drawPath(lipPath, stroke(shade))
      ..drawPath(path, fill(color))
      ..drawPath(path, stroke(Colors.white));
  }

  @override
  bool shouldRepaint(_HexEarnedPainter o) =>
      o.color != color || o.rim != rim || o.lip != lip;
}

/// Locked: hexagon track with progress traced clockwise from the top,
/// plus a grey inner hexagon.
class _HexLockedPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color track;
  final double width;

  _HexLockedPainter({
    required this.progress,
    required this.color,
    required this.track,
    required this.width,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final ring = _hexPath(size, inset: width / 2);
    Paint stroke(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(ring, stroke(track));
    final p = progress.clamp(0.0, 1.0);
    if (p > 0) {
      for (final m in ring.computeMetrics()) {
        canvas.drawPath(m.extractPath(0, m.length * p), stroke(color));
      }
    }

    final inner = _hexPath(size, inset: size.height * 0.14);
    canvas
      ..drawPath(inner, Paint()..color = track)
      ..drawPath(
        inner,
        Paint()
          ..color = track
          ..style = PaintingStyle.stroke
          ..strokeWidth = width * 0.6
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_HexLockedPainter o) =>
      o.progress != progress || o.color != color || o.track != track;
}

/// Hexagon medal: category colour when earned; grey with a progress
/// border and lock when not.
class AchievementBadge extends StatelessWidget {
  final Achievement achievement;
  final double size;
  final bool showLock;

  const AchievementBadge({
    super.key,
    required this.achievement,
    required this.size,
    this.showLock = true,
  });

  @override
  Widget build(BuildContext context) {
    final a = achievement;
    final color = _Category.of(a.metric).color;
    final bg = Theme.of(context).scaffoldBackgroundColor;

    if (a.unlocked) {
      return CustomPaint(
        size: Size.square(size),
        painter: _HexEarnedPainter(
          color: color,
          rim: size * 0.06,
          lip: size * 0.06,
        ),
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: size * 0.04),
              child: Text(a.icon, style: TextStyle(fontSize: size * 0.4)),
            ),
          ),
        ),
      );
    }

    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _HexLockedPainter(
              progress: a.fraction,
              color: color,
              track: _Q.border(context),
              width: size * 0.07,
            ),
          ),
          Opacity(
            opacity: 0.45,
            child: ColorFiltered(
              colorFilter: _grayscale,
              child: Text(a.icon, style: TextStyle(fontSize: size * 0.34)),
            ),
          ),
          if (showLock)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.all(size * 0.05),
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Icon(
                  Icons.lock_rounded,
                  size: size * 0.2,
                  color: _Q.sub(context),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// =====================================================================
// Detail sheet
// =====================================================================

/// Loads the badge with [key] (with your progress) and pops up its
/// sheet over the current screen. Returns false if it wasn't found.
Future<bool> showAchievementSheetByKey(BuildContext context, String key) async {
  try {
    final list = await _fetchAchievements();
    final match = list.where((a) => a.key == key);
    if (match.isEmpty || !context.mounted) return false;
    showAchievementSheet(context, match.first);
    return true;
  } catch (e) {
    AppLogger.w('Achievement $key load failed: $e', 'Achievements');
    return false;
  }
}

void showAchievementSheet(BuildContext context, Achievement a) {
  final cat = _Category.of(a.metric);

  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: _Q.card(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) {
      final text = _Q.text(ctx);
      final sub = _Q.sub(ctx);
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.6, end: 1),
                duration: const Duration(milliseconds: 360),
                curve: Curves.easeOutBack,
                builder: (_, s, child) =>
                    Transform.scale(scale: s, child: child),
                child: AchievementBadge(achievement: a, size: 112),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: cat.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  tr(cat.name),
                  style: TextStyle(
                    color: cat.color,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                a.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: text,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                a.description,
                textAlign: TextAlign.center,
                style: TextStyle(color: sub, fontSize: 15, height: 1.35),
              ),
              const SizedBox(height: 22),
              if (a.unlocked)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: cat.color,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        trf('Earned {0}', [PostCard.ago(a.unlockedAt)]),
                        style: TextStyle(
                          color: text,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tr('Progress'),
                        style: TextStyle(color: sub, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      a.progressLabel,
                      style: TextStyle(
                        color: text,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _QBar(value: a.fraction, color: cat.color, height: 10),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: _QCard(
                  onTap: () => Navigator.pop(ctx),
                  color: _Q.indigo,
                  edge: _Q.indigoDark,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Center(
                    child: Text(
                      tr('Got it'),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
