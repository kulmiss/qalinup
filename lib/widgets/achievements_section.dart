import 'package:flutter/material.dart';

import '../Utils/app_logger.dart';
import '../models/achievement.dart';
import '../services/api_service.dart';
import 'custom_app_bar.dart';
import 'post_card.dart';

// =====================================================================
// Categories: one colour + name per metric (flat, Quizlet-style)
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
    'largest_set',
  ];

  static _Category of(String metric) =>
      _map[metric] ?? const _Category('Other', Color(0xFF586380));
}

/// Loads achievements once per call; shared by the section and full screen.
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
// Profile section: summary card + "next up" + recent badges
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
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AchievementsScreen()),
    );
    _load(); // may have unlocked something meanwhile
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;

    final unlocked = _items.where((a) => a.unlocked).toList()
      ..sort((a, b) => b.unlockedAt!.compareTo(a.unlockedAt!));
    final locked = _items.where((a) => !a.unlocked).toList()
      ..sort((a, b) => b.fraction.compareTo(a.fraction));
    final next = locked.isEmpty ? null : locked.first;

    // Earned first (newest), topped up with the closest locked ones.
    final row = [
      ...unlocked.take(12),
      ...locked.take(unlocked.isEmpty ? 6 : 3),
    ];
    final total = _items.length;
    final done = unlocked.length;

    if (_loading) {
      return Container(
        height: 150,
        decoration: BoxDecoration(
          color: scheme.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(24),
        ),
        alignment: Alignment.center,
        child: CircularProgressIndicator(color: scheme.primary),
      );
    }

    if (_failed) {
      return Center(
        child: TextButton.icon(
          onPressed: _load,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text("Couldn't load achievements. Retry"),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ================= Hero card =================
        _HeroCard(
          done: done,
          total: total,
          recent: unlocked.take(3).toList(),
          next: next,
          onTap: _openAll,
        ),

        // ================= Medal row =================
        if (row.isNotEmpty) ...[
          const SizedBox(height: 18),
          Row(
            children: [
              Text(
                done > 0 ? 'Your badges' : 'Start earning',
                style: TextStyle(
                  color: scheme.onSurface,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _openAll,
                child: Text(
                  'See all $total',
                  style: TextStyle(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 118,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: row.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) => _PopIn(
                delay: Duration(milliseconds: 60 * i),
                child: _MedalTile(
                  achievement: row[i],
                  onTap: () => showAchievementSheet(context, row[i]),
                ),
              ),
            ),
          ),
        ],
        if (done == 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Study a set or share a post to earn your first badge 🎯',
              style: TextStyle(color: subtext, fontWeight: FontWeight.w600),
            ),
          ),
      ],
    );
  }
}

/// Bold brand-colour card: big count, progress, next goal, recent medals.
class _HeroCard extends StatelessWidget {
  final int done;
  final int total;
  final List<Achievement> recent;
  final Achievement? next;
  final VoidCallback onTap;

  const _HeroCard({
    required this.done,
    required this.total,
    required this.recent,
    required this.next,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = scheme.primary;
    final card = theme.cardTheme.color ?? scheme.surfaceContainerLow;
    final border = theme.dividerTheme.color ?? scheme.outlineVariant;
    final text = scheme.onSurface;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
    final pct = total == 0 ? 0.0 : done / total;

    return Material(
      color: card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            // Decorative circles (flat shapes, no gradient)
            Positioned(
              right: -40,
              top: -40,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.withValues(alpha: 0.06),
                ),
              ),
            ),
            Positioned(
              right: 60,
              bottom: -50,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.withValues(alpha: 0.04),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '🏆  ACHIEVEMENTS',
                              style: TextStyle(
                                color: subtext,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            // Big animated count
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: done.toDouble()),
                              duration: const Duration(milliseconds: 900),
                              curve: Curves.easeOutCubic,
                              builder: (_, v, __) => Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '${v.round()}',
                                      style: TextStyle(
                                        color: accent,
                                        fontSize: 44,
                                        fontWeight: FontWeight.w900,
                                        height: 1,
                                      ),
                                    ),
                                    TextSpan(
                                      text: '  / $total badges',
                                      style: TextStyle(
                                        color: subtext,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                style: TextStyle(color: text),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _MedalStack(recent: recent),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: pct),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder: (_, v, __) => LinearProgressIndicator(
                        value: v,
                        minHeight: 10,
                        color: accent,
                        backgroundColor: accent.withValues(alpha: 0.12),
                      ),
                    ),
                  ),

                  // Next goal
                  if (next != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Text(
                            next!.icon,
                            style: const TextStyle(fontSize: 20),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Next: ',
                                    style: TextStyle(color: subtext),
                                  ),
                                  TextSpan(
                                    text: next!.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: text, fontSize: 13.5),
                            ),
                          ),
                          Text(
                            next!.progressLabel,
                            style: TextStyle(
                              color: accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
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

/// Up to 3 recent medals overlapping, like stacked coins.
class _MedalStack extends StatelessWidget {
  final List<Achievement> recent;

  const _MedalStack({required this.recent});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    final card = theme.cardTheme.color ?? theme.colorScheme.surfaceContainerLow;

    if (recent.isEmpty) {
      return Container(
        width: 58,
        height: 58,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: accent.withValues(alpha: 0.12),
        ),
        child: const Text('🏆', style: TextStyle(fontSize: 28)),
      );
    }

    const size = 50.0;
    const overlap = 30.0;
    return SizedBox(
      width: size + overlap * (recent.length - 1),
      height: size,
      child: Stack(
        children: [
          for (var i = recent.length - 1; i >= 0; i--)
            Positioned(
              left: overlap * i,
              child: Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  // Opaque base so overlapping coins don't show through.
                  color: Color.alphaBlend(accent.withValues(alpha: 0.14), card),
                  border: Border.all(color: card, width: 3),
                ),
                child: Text(
                  recent[i].icon,
                  style: const TextStyle(fontSize: 22),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A medal in the row: coloured medal, title, and a "NEW" tag for
/// badges earned in the last 3 days.
class _MedalTile extends StatelessWidget {
  final Achievement achievement;
  final VoidCallback onTap;

  const _MedalTile({required this.achievement, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
    final a = achievement;
    final isNew =
        a.unlocked &&
        DateTime.now().difference(a.unlockedAt!.toLocal()).inDays < 3;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 76,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                AchievementBadge(achievement: a, size: 68),
                if (isNew)
                  Positioned(
                    top: -8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: theme.scaffoldBackgroundColor,
                          width: 2,
                        ),
                      ),
                      child: const Text(
                        'NEW',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              a.title,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: a.unlocked ? scheme.onSurface : subtext,
                fontSize: 11.5,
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

/// Pops a child in with a little bounce after [delay] (staggered rows).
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
    duration: const Duration(milliseconds: 420),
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

/// Circular "7/20" progress ring.
class _CountRing extends StatelessWidget {
  final int done;
  final int total;

  const _CountRing({required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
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
              builder: (_, v, __) => CircularProgressIndicator(
                value: v,
                strokeWidth: 6,
                strokeCap: StrokeCap.round,
                color: Theme.of(context).colorScheme.primary,
                backgroundColor: scheme.onSurface.withValues(alpha: 0.08),
              ),
            ),
          ),
          const Text('🏆', style: TextStyle(fontSize: 26)),
        ],
      ),
    );
  }
}

// =====================================================================
// Full screen: badges grouped by category
// =====================================================================
class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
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
      if (mounted) setState(() => _items = list);
    } catch (e) {
      AppLogger.e('Achievements screen load failed: $e', tag: 'Achievements');
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = theme.scaffoldBackgroundColor;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;

    final byMetric = <String, List<Achievement>>{};
    for (final a in _items) {
      byMetric.putIfAbsent(a.metric, () => []).add(a);
    }
    for (final list in byMetric.values) {
      list.sort((a, b) => a.goal.compareTo(b.goal)); // tiers in order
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
        title: const Text('Achievements'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _failed
          ? Center(
              child: TextButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                children: [
                  // Summary
                  Row(
                    children: [
                      _CountRing(done: unlocked, total: _items.length),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$unlocked of ${_items.length} earned',
                              style: TextStyle(
                                color: scheme.onSurface,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Tap any badge to see how to earn it',
                              style: TextStyle(color: subtext),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // One section per category
                  for (final m in metrics)
                    _CategorySection(
                      category: _Category.of(m),
                      items: byMetric[m]!,
                    ),
                ],
              ),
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final card = theme.cardTheme.color ?? scheme.surface;
    final border = theme.dividerTheme.color ?? scheme.outlineVariant;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
    final done = items.where((a) => a.unlocked).length;

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  category.name,
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '$done / ${items.length}',
                style: TextStyle(color: subtext, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              for (final a in items)
                _BadgeWithLabel(
                  achievement: a,
                  size: 64,
                  showGoal: true,
                  onTap: () => showAchievementSheet(context, a),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Badges
// =====================================================================

/// Badge + short title (and optionally the tier goal).
class _BadgeWithLabel extends StatelessWidget {
  final Achievement achievement;
  final double size;
  final bool showGoal;
  final VoidCallback onTap;

  const _BadgeWithLabel({
    required this.achievement,
    required this.size,
    required this.onTap,
    this.showGoal = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
    final a = achievement;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size + 12,
        child: Column(
          children: [
            AchievementBadge(achievement: a, size: size),
            const SizedBox(height: 6),
            Text(
              showGoal ? '${a.goal}' : a.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: a.unlocked ? scheme.onSurface : subtext,
                fontSize: showGoal ? 14 : 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Round medal: solid category colour when earned, grey with a lock and
/// a progress ring when not. Flat — no gradients.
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
    final scheme = Theme.of(context).colorScheme;
    final a = achievement;
    final color = scheme.primary;
    final lockedBg = scheme.surfaceContainerHigh;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Progress ring around locked badges
          if (!a.unlocked)
            SizedBox.expand(
              child: CircularProgressIndicator(
                value: a.fraction,
                strokeWidth: size * 0.06,
                strokeCap: StrokeCap.round,
                color: color,
                backgroundColor: scheme.onSurface.withValues(alpha: 0.06),
              ),
            ),

          // The medal
          Container(
            width: a.unlocked ? size : size * 0.82,
            height: a.unlocked ? size : size * 0.82,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: a.unlocked ? color.withValues(alpha: 0.14) : lockedBg,
              border: a.unlocked
                  ? Border.all(color: color, width: size * 0.045)
                  : null,
            ),
            child: Opacity(
              opacity: a.unlocked ? 1 : 0.35,
              child: Text(a.icon, style: TextStyle(fontSize: size * 0.42)),
            ),
          ),

          // Small lock for unearned
          if (!a.unlocked && showLock)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.all(size * 0.05),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.lock_rounded,
                  size: size * 0.22,
                  color: scheme.onSurface.withValues(alpha: 0.45),
                ),
              ),
            ),

          // Tick for earned
          if (a.unlocked)
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                padding: EdgeInsets.all(size * 0.04),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: size * 0.2,
                  color: Colors.white,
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
void showAchievementSheet(BuildContext context, Achievement a) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final subtext = theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
  final cat = _Category.of(a.metric);
  final accent = scheme.primary;

  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Pop-in badge
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.6, end: 1),
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeOutBack,
              builder: (_, s, child) => Transform.scale(scale: s, child: child),
              child: AchievementBadge(achievement: a, size: 110),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                cat.name.toUpperCase(),
                style: TextStyle(
                  color: accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              a.title,
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              a.description,
              textAlign: TextAlign.center,
              style: TextStyle(color: subtext, fontSize: 15),
            ),
            const SizedBox(height: 20),
            if (a.unlocked)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      color: Theme.of(context).colorScheme.primary,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Earned ${PostCard.ago(a.unlockedAt)}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: a.fraction,
                  minHeight: 10,
                  color: accent,
                  backgroundColor: accent.withValues(alpha: 0.15),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                a.progressLabel,
                style: TextStyle(color: subtext, fontWeight: FontWeight.w800),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
