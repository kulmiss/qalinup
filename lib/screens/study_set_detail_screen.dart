import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Utils/app_logger.dart';
import '../models/study_set.dart';
import '../services/api_service.dart';
import '../services/study_log_service.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/post_card.dart';
import '../widgets/report_sheet.dart';
import '../widgets/topic_picker.dart';
import 'posts_feed_screen.dart';
import 'user_profile_screen.dart';

class StudySetDetailScreen extends StatefulWidget {
  /// The set from the list — shown instantly while the cards load.
  final StudySet set;

  /// Show the 🚩 report button. False when opening your own sets.
  final bool canReport;

  const StudySetDetailScreen({
    super.key,
    required this.set,
    this.canReport = true,
  });

  @override
  State<StudySetDetailScreen> createState() => _StudySetDetailScreenState();
}

class _StudySetDetailScreenState extends State<StudySetDetailScreen> {
  static const _tag = 'StudySetDetail';

  final _pages = PageController(viewportFraction: 0.9);

  List<Flashcard> _cards = [];
  bool _loading = true;
  String? _error;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    AppLogger.i('Loading cards for set ${widget.set.id}', _tag);
    try {
      final res = await ApiService().get(
        'study-sets/${widget.set.id}',
        requireAuth: true,
        // Always fresh: a set can be edited, and a 10-min cached copy
        // would show the old cards.
        forceRefresh: true,
      );
      // ApiService auto-unwraps `data`, so this is the set object itself.
      final raw = (res as Map<String, dynamic>)['flashcards'] as List? ?? [];
      final cards = raw
          .map((e) => Flashcard.fromJson(e as Map<String, dynamic>))
          .toList();
      AppLogger.i(
        'Loaded ${cards.length} cards for set ${widget.set.id}',
        _tag,
      );
      if (mounted) setState(() => _cards = cards);
    } catch (e) {
      AppLogger.e('Cards load failed for set ${widget.set.id}: $e', tag: _tag);
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _report() {
    AppLogger.i('Report tapped for set ${widget.set.id}', _tag);
    showReportSheet(context, type: ReportTarget.set, id: widget.set.id);
  }

  void _openAuthor() {
    final set = widget.set;
    AppLogger.i('Opening author ${set.userId} of set ${set.id}', _tag);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            UserProfileScreen(userId: set.userId, initialUser: set.user),
      ),
    );
  }

  void _study({bool shuffle = false}) {
    if (_cards.isEmpty) return;
    AppLogger.i(
      'Study mode for set ${widget.set.id} (shuffle: $shuffle)',
      _tag,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _StudyScreen(
          setId: widget.set.id,
          title: widget.set.title,
          cards: shuffle ? ([..._cards]..shuffle()) : _cards,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Everything comes from AppTheme, so the screen follows light/dark.
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final bg = theme.scaffoldBackgroundColor;
    final card = theme.cardTheme.color ?? scheme.surface;
    final border = theme.dividerTheme.color ?? scheme.outlineVariant;
    final text = scheme.onSurface;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
    final accent = scheme.primary;

    final set = widget.set;
    final count = _cards.isNotEmpty ? _cards.length : set.flashcardsCount;
    final terms = '$count ${count == 1 ? 'term' : 'terms'}';

    return Scaffold(
      backgroundColor: bg,
      appBar: CustomAppBar(
        backgroundColor: bg,
        showBackButton: true,
        trailing: [
          if (widget.canReport)
            AppBarCircularButton(
              icon: Icons.flag_outlined,
              iconSize: 20,
              tooltip: 'Report set',
              onPressed: _report,
            ),
        ],
      ),
      body: RefreshIndicator(
        color: accent,
        backgroundColor: card,
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            // ---- Flip-card carousel ----
            SizedBox(
              height: 230,
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: ImageSkeleton(radius: 16, showIcon: false),
                    )
                  : _cards.isEmpty
                  ? const SizedBox.shrink()
                  : PageView.builder(
                      controller: _pages,
                      itemCount: _cards.length,
                      onPageChanged: (i) => setState(() => _page = i),
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: FlipCard(
                          key: ValueKey(_cards[i].id),
                          front: _cards[i].term,
                          back: _cards[i].definition,
                        ),
                      ),
                    ),
            ),
            if (!_loading && _cards.isNotEmpty) ...[
              const SizedBox(height: 10),
              _PageDots(count: _cards.length, index: _page, color: accent),
              const SizedBox(height: 4),
              Center(
                child: Text(
                  'Tap a card to flip it',
                  style: TextStyle(color: subtext, fontSize: 12),
                ),
              ),
            ],

            // ---- Title + author ----
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    set.title,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: text,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: set.user == null ? null : _openAuthor,
                          child: Row(
                            children: [
                              UserAvatar(user: set.user, radius: 14),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  set.authorName ?? 'You',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: text,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      _Pill(
                        icon: Icons.style_outlined,
                        label: terms,
                        color: accent,
                      ),
                      const SizedBox(width: 6),
                      _Pill(
                        icon: PostCard.visibilityIcon(set.visibleTo),
                        label: switch (set.visibleTo) {
                          'just_me' => 'Only me',
                          'people_with_link' => 'Link',
                          _ => 'Public',
                        },
                        color: subtext,
                      ),
                    ],
                  ),
                  if (set.topics.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final t in set.topics)
                          TopicChip(
                            topic: t,
                            compact: true,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    PostsFeedScreen(initialTopic: t),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                  if ((set.description ?? '').isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      set.description!,
                      style: TextStyle(
                        color: subtext,
                        fontSize: 15,
                        height: 1.45,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // ---- Study actions ----
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: _ModeTile(
                      icon: Icons.style_rounded,
                      title: 'Flashcards',
                      subtitle: 'Study in order',
                      enabled: _cards.isNotEmpty,
                      onTap: () => _study(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ModeTile(
                      icon: Icons.shuffle_rounded,
                      title: 'Shuffle',
                      subtitle: 'Mix it up',
                      enabled: _cards.isNotEmpty,
                      onTap: () => _study(shuffle: true),
                    ),
                  ),
                ],
              ),
            ),

            // ---- Terms list ----
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
              child: Row(
                children: [
                  Text(
                    'Terms',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: text,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (_cards.isNotEmpty)
                    Text(
                      '(${_cards.length})',
                      style: TextStyle(
                        color: subtext,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),

            if (_loading)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: const [
                    ImageSkeleton(height: 90, radius: 12, showIcon: false),
                    SizedBox(height: 12),
                    ImageSkeleton(height: 90, radius: 12, showIcon: false),
                  ],
                ),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Column(
                  children: [
                    Icon(Icons.wifi_off_rounded, size: 44, color: accent),
                    const SizedBox(height: 10),
                    Text(
                      "Couldn't load the cards",
                      style: TextStyle(
                        color: text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: scheme.onPrimary,
                      ),
                      onPressed: _load,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              )
            else if (_cards.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Center(
                  child: Text(
                    'No cards in this set',
                    style: TextStyle(color: subtext),
                  ),
                ),
              )
            else
              for (var i = 0; i < _cards.length; i++)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: _TermTile(
                    index: i + 1,
                    card: _cards[i],
                    bg: card,
                    border: border,
                    text: text,
                    subtext: subtext,
                    onTap: () => _pages.animateToPage(
                      i,
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// Flip card: term on the front, definition on the back
// =====================================================================
class FlipCard extends StatefulWidget {
  final String front;
  final String back;
  final double fontSize;

  const FlipCard({
    super.key,
    required this.front,
    required this.back,
    this.fontSize = 22,
  });

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip;

  @override
  void initState() {
    super.initState();
    _flip = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
  }

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.selectionClick();
    _flip.isCompleted || _flip.velocity > 0 ? _flip.reverse() : _flip.forward();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final card = theme.cardTheme.color ?? scheme.surface;
    final border = theme.dividerTheme.color ?? scheme.outlineVariant;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;

    Widget face(String label, String text, {required bool isBack}) {
      return Container(
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isBack ? scheme.primary.withValues(alpha: 0.6) : border,
            width: 1.5,
          ),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: isBack ? scheme.primary : subtext,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const Spacer(),
                Icon(Icons.flip_rounded, size: 16, color: subtext),
              ],
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: isBack ? widget.fontSize - 3 : widget.fontSize,
                      fontWeight: isBack ? FontWeight.w600 : FontWeight.w800,
                      height: 1.35,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: _toggle,
      child: AnimatedBuilder(
        animation: _flip,
        builder: (_, __) {
          final angle = Curves.easeInOut.transform(_flip.value) * math.pi;
          final showBack = angle > math.pi / 2;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012) // a little perspective
              ..rotateY(angle),
            child: showBack
                // Un-mirror the back face.
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: face('DEFINITION', widget.back, isBack: true),
                  )
                : face('TERM', widget.front, isBack: false),
          );
        },
      ),
    );
  }
}

// =====================================================================
// Full-screen flashcards mode
// =====================================================================
class _StudyScreen extends StatefulWidget {
  final int setId;
  final String title;
  final List<Flashcard> cards;

  const _StudyScreen({
    required this.setId,
    required this.title,
    required this.cards,
  });

  @override
  State<_StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<_StudyScreen> {
  final _pages = PageController();
  final _started = DateTime.now();
  int _index = 0;
  int _seen = 1; // cards viewed so far (the first is visible at once)

  /// A session counts once you've gone through a few cards (or all of
  /// a small set) — just opening and closing doesn't.
  bool get _counts =>
      _seen >= (widget.cards.length < 3 ? widget.cards.length : 3);

  @override
  void dispose() {
    if (_counts) {
      StudyLogService.log(
        setId: widget.setId,
        cardsStudied: _seen,
        duration: DateTime.now().difference(_started),
      );
    }
    _pages.dispose();
    super.dispose();
  }

  void _go(int delta) {
    final target = (_index + delta).clamp(0, widget.cards.length - 1);
    _pages.animateToPage(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = theme.scaffoldBackgroundColor;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
    final total = widget.cards.length;
    final done = _index == total - 1;

    return Scaffold(
      backgroundColor: bg,
      appBar: CustomAppBar(
        backgroundColor: bg,
        leading: AppBarCircularButton(
          icon: Icons.close_rounded,
          iconSize: 20,
          tooltip: 'Close',
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('${_index + 1} / $total'),
      ),
      body: Column(
        children: [
          // Progress
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: (_index + 1) / total),
                duration: const Duration(milliseconds: 250),
                builder: (_, v, __) => LinearProgressIndicator(
                  value: v,
                  minHeight: 6,
                  color: scheme.primary,
                  backgroundColor: scheme.primary.withValues(alpha: 0.15),
                ),
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: total,
              onPageChanged: (i) => setState(() {
                _index = i;
                if (i + 1 > _seen) _seen = i + 1;
              }),
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: FlipCard(
                  key: ValueKey('study-${widget.cards[i].id}'),
                  front: widget.cards[i].term,
                  back: widget.cards[i].definition,
                  fontSize: 28,
                ),
              ),
            ),
          ),
          Text(
            'Tap to flip · swipe for the next card',
            style: TextStyle(color: subtext, fontSize: 12),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: _index == 0 ? null : () => _go(-1),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const Spacer(),
                  if (done)
                    FilledButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Done'),
                    ),
                  const Spacer(),
                  IconButton.filledTonal(
                    onPressed: done ? null : () => _go(1),
                    icon: const Icon(Icons.arrow_forward_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Small pieces
// =====================================================================
class _PageDots extends StatelessWidget {
  final int count;
  final int index;
  final Color color;

  const _PageDots({
    required this.count,
    required this.index,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // Lots of cards: a "3 / 24" counter reads better than 24 dots.
    if (count > 12) {
      return Center(
        child: Text(
          '${index + 1} / $count',
          style: TextStyle(color: color, fontWeight: FontWeight.w800),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == index ? color : color.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Pill({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final VoidCallback onTap;

  const _ModeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final card = theme.cardTheme.color ?? scheme.surface;
    final border = theme.dividerTheme.color ?? scheme.outlineVariant;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: card,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: enabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border, width: 1.5),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: scheme.primary, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: subtext, fontSize: 12),
                      ),
                    ],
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

/// One term in the list. Tap to jump the carousel to it; long-press to copy.
class _TermTile extends StatelessWidget {
  final int index;
  final Flashcard card;
  final Color bg;
  final Color border;
  final Color text;
  final Color subtext;
  final VoidCallback onTap;

  const _TermTile({
    required this.index,
    required this.card,
    required this.bg,
    required this.border,
    required this.text,
    required this.subtext,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        onLongPress: () {
          Clipboard.setData(
            ClipboardData(text: '${card.term} — ${card.definition}'),
          );
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Card copied')));
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border, width: 1.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 26,
                child: Text(
                  '$index',
                  style: TextStyle(color: subtext, fontWeight: FontWeight.w800),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.term,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: text,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Divider(
                        height: 1,
                        color: subtext.withValues(alpha: 0.2),
                      ),
                    ),
                    Text(
                      card.definition,
                      style: TextStyle(fontSize: 15, color: text, height: 1.4),
                    ),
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
