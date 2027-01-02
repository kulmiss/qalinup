import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_routes.dart';
import '../../Utils/app_toast.dart';
import '../../Utils/constants.dart';
import '../../l10n/l10n.dart';
import '../../providers/user_provider.dart';
import '../../services/api_service.dart';
import '../../services/config_service.dart';

const _accent = Color(0xFF4255FF);

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  /// Call after login / on app start instead of opening Home directly.
  /// New users go through the walkthrough; everyone else goes Home.
  static void continueAfterLogin(BuildContext context) {
    if (context.read<UserProvider>().onboardingDone) {
      AppRoutes.goHome(context);
    } else {
      AppRoutes.goOnboarding(context);
    }
  }

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  int _index = 0;

  static const _pageCount = 6; // welcome, country, level, goal, topics, done

  String? _country;
  String? _level;
  String? _goal;
  final Set<int> _topicIds = {};

  List<_Topic> _topics = [];
  bool _topicsLoading = true;
  bool _saving = false;

  /// Countries from the "countries" config row (edit it in Nova).
  /// The built-in list is used only if that row is missing or empty.
  static List<_Option> get _countries {
    final rows = ConfigService.getMapList('countries')
        .where((r) => '${r['code'] ?? ''}'.isNotEmpty)
        .map(
          (r) => _Option(
            '${r['code']}',
            '${r['name'] ?? r['code']}',
            '${r['local'] ?? ''}',
            '${r['flag'] ?? '🌍'}',
          ),
        )
        .toList();
    return rows.isNotEmpty ? rows : _defaultCountries;
  }

  static const _defaultCountries = [
    _Option('SO', 'Somalia', 'Soomaaliya', '🇸🇴'),
    _Option('DJ', 'Djibouti', 'Jabuuti', '🇩🇯'),
    _Option('ET', 'Ethiopia', 'Itoobiya', '🇪🇹'),
    _Option('KE', 'Kenya', 'Kiiniya', '🇰🇪'),
    _Option('UG', 'Uganda', 'Ugaandha', '🇺🇬'),
    _Option('TZ', 'Tanzania', 'Tansaaniya', '🇹🇿'),
    _Option('RW', 'Rwanda', 'Ruwaanda', '🇷🇼'),
    _Option('BI', 'Burundi', 'Burundi', '🇧🇮'),
    _Option('SS', 'South Sudan', 'Koonfur Suudaan', '🇸🇸'),
    _Option('SD', 'Sudan', 'Suudaan', '🇸🇩'),
    _Option('other', 'Another country', 'Outside East Africa', '🌍'),
  ];

  static const _levels = [
    _Option('grade8', 'Grade 8', 'Last year of primary school', '📗'),
    _Option('grade9_10', 'Grade 9-10', 'Building strong basics', '📘'),
    _Option('grade11_12', 'Grade 11-12', 'Preparing for national exams', '🎯'),
    _Option('university', 'University', 'Higher education', '🎓'),
    _Option('other', 'Something else', 'Just here to learn', '✨'),
  ];

  static const _goals = [
    _Option('exam', 'Pass my exams', 'Study smarter for tests', '🏆'),
    _Option('learn', 'Learn new things', 'Explore any subject', '💡'),
    _Option('revise', 'Revise every day', 'Build a study habit', '🔁'),
    _Option('teach', 'Teach & share', 'Create sets for others', '🧑‍🏫'),
  ];

  @override
  void initState() {
    super.initState();
    _loadTopics();
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _loadTopics() async {
    try {
      final data = await ApiService().get('topics', requireAuth: true);
      final list = data is List
          ? data
          : (data is Map && data['topics'] is List ? data['topics'] : []);

      _topics = (list as List)
          .whereType<Map>()
          .map(
            (t) => _Topic(
              int.tryParse('${t['id']}') ?? 0,
              '${t['name'] ?? t['title'] ?? ''}',
            ),
          )
          .where((t) => t.id > 0 && t.name.isNotEmpty)
          .take(40)
          .toList();
    } catch (_) {}

    if (mounted) setState(() => _topicsLoading = false);
  }

  bool get _canContinue => switch (_index) {
    1 => _country != null,
    2 => _level != null,
    3 => _goal != null,
    _ => true,
  };

  String get _ctaLabel => switch (_index) {
    0 => tr('Get started'),
    4 => _topicIds.isEmpty ? tr('Skip for now') : trf('Continue ({0})', [_topicIds.length]),
    5 => tr("Let's go"),
    _ => tr('Continue'),
  };

  void _go(int page) {
    HapticFeedback.selectionClick();
    _pages.animateToPage(
      page,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _next() async {
    if (_saving || !_canContinue) return;
    if (_index == 4) return _submit();
    if (_index == 5) return _finish();
    _go(_index + 1);
  }

  Future<void> _submit() async {
    setState(() => _saving = true);

    try {
      final data = await ApiService().post('onboarding', {
        'country': _country,
        'level': _level,
        'goal': _goal,
        'topic_ids': _topicIds.toList(),
      }, requireAuth: true);

      if (!mounted) return;
      await context.read<UserProvider>().setOnboarding(
        data is Map
            ? Map<String, dynamic>.from(data)
            : {
                'done': true,
                'country': _country,
                'level': _level,
                'goal': _goal,
              },
      );

      if (!mounted) return;
      setState(() => _saving = false);
      _go(5);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppToast.error(context, tr("Couldn't save"), description: AppErrors.friendly(e));
    }
  }

  void _finish() {
    final isPremium = context.read<UserProvider>().isPremium;
    AppRoutes.goHome(context, thenPremium: !isPremium);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.colorScheme.onSurface;
    final canGoBack = _index > 0 && _index < 5;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && canGoBack && !_saving) _go(_index - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              // --- TOP BAR ---
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 20, 4),
                child: Row(
                  children: [
                    AnimatedOpacity(
                      opacity: canGoBack ? 1 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: IconButton(
  tooltip: tr('Back'),
                        onPressed: canGoBack && !_saving
                            ? () => _go(_index - 1)
                            : null,
                        icon: Icon(Icons.arrow_back_rounded, color: text),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _ProgressBar(index: _index, count: _pageCount),
                    ),
                  ],
                ),
              ),

              // --- PAGES ---
              Expanded(
                child: PageView(
                  controller: _pages,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (i) {
                    setState(() => _index = i);
                    if (i == 4 && _topics.isEmpty && !_topicsLoading) {
                      setState(() => _topicsLoading = true);
                      _loadTopics(); // there was no internet at the start
                    }
                  },
                  children: [
                    const _WelcomePage(),
                    _ChoicePage(
                      title: tr('Where are you from?'),
                      subtitle: tr('This helps us show you the right content.'),
                      options: _countries,
                      selected: _country,
                      onSelect: (v) => setState(() => _country = v),
                    ),
                    _ChoicePage(
                      title: tr('Which level are you at?'),
                      subtitle: tr("We'll suggest sets that match your class."),
                      options: _levels,
                      selected: _level,
                      onSelect: (v) => setState(() => _level = v),
                    ),
                    _ChoicePage(
                      title: tr("What's your main goal?"),
                      subtitle: tr('This helps us shape your study plan.'),
                      options: _goals,
                      selected: _goal,
                      onSelect: (v) => setState(() => _goal = v),
                    ),
                    _TopicsPage(
                      topics: _topics,
                      loading: _topicsLoading,
                      selected: _topicIds,
                      onToggle: (id) => setState(() {
                        _topicIds.contains(id)
                            ? _topicIds.remove(id)
                            : _topicIds.add(id);
                      }),
                    ),
                    _DonePage(
                      country: _countries
                          .where((o) => o.value == _country)
                          .firstOrNull,
                      level: _levels
                          .where((o) => o.value == _level)
                          .firstOrNull,
                      goal: _goals.where((o) => o.value == _goal).firstOrNull,
                      active: _index == 5,
                    ),
                  ],
                ),
              ),

              // --- CTA ---
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: AnimatedOpacity(
                  opacity: _canContinue ? 1 : 0.45,
                  duration: const Duration(milliseconds: 200),
                  child: SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: FilledButton(
                      onPressed: _canContinue && !_saving ? _next : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: _accent,
                        disabledBackgroundColor: _accent,
                        foregroundColor: Colors.white,
                        disabledForegroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _ctaLabel,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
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

// =====================================================================
// Data
// =====================================================================

class _Option {
  final String value;
  final String title;
  final String subtitle;
  final String emoji;

  const _Option(this.value, this.title, this.subtitle, this.emoji);
}

class _Topic {
  final int id;
  final String name;

  const _Topic(this.id, this.name);
}

// =====================================================================
// Progress bar (segmented)
// =====================================================================

class _ProgressBar extends StatelessWidget {
  final int index;
  final int count;

  const _ProgressBar({required this.index, required this.count});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final track = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.07);

    return Row(
      children: List.generate(count, (i) {
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            height: 6,
            margin: EdgeInsets.only(right: i == count - 1 ? 0 : 6),
            decoration: BoxDecoration(
              color: i <= index ? _accent : track,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        );
      }),
    );
  }
}

// =====================================================================
// Page 1: Welcome
// =====================================================================

class _WelcomePage extends StatelessWidget {
  const _WelcomePage();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).colorScheme.onSurface;
    final firstName = context.watch<UserProvider>().firstName;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Column(
        children: [
          const SizedBox(height: 8),
          const _HeroCards(),
          const SizedBox(height: 36),
          Text(
            firstName.isEmpty
                ? trf('Welcome to {0} 👋', [Constants.appNameStill])
                : trf('Welcome, {0} 👋', [firstName]),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: text,
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            tr("Let's set up your study space. It only takes a minute."),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: text.withValues(alpha: 0.6),
              fontSize: 16,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 28),
          _FeatureRow(
            emoji: '🗂️',
            title: tr('Flashcard sets'),
            subtitle: tr('Create and study your own cards'),
          ),
          _FeatureRow(
            emoji: '🎮',
            title: tr('Fun study modes'),
            subtitle: tr('Test, Match, Speed Round and more'),
          ),
          _FeatureRow(
            emoji: '🤝',
            title: tr('Learn together'),
            subtitle: tr('Share sets and posts with students'),
          ),
        ],
      ),
    );
  }
}

class _HeroCards extends StatelessWidget {
  const _HeroCards();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  _accent.withValues(alpha: 0.28),
                  _accent.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
          _MiniCard(
            angle: -0.2,
            offset: Offset(-62, 14),
            color: Color(0xFFFFD66B),
            emoji: '🧪',
            label: tr('Chemistry'),
          ),
          _MiniCard(
            angle: 0.2,
            offset: Offset(62, 14),
            color: Color(0xFFB6F2C9),
            emoji: '🌍',
            label: tr('Geography'),
          ),
          _MiniCard(
            angle: 0,
            offset: Offset(0, -8),
            color: _accent,
            emoji: '📚',
            label: tr('Biology'),
            light: true,
          ),
        ],
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  final double angle;
  final Offset offset;
  final Color color;
  final String emoji;
  final String label;
  final bool light;

  const _MiniCard({
    required this.angle,
    required this.offset,
    required this.color,
    required this.emoji,
    required this.label,
    this.light = false,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: offset,
      child: Transform.rotate(
        angle: angle,
        child: Container(
          width: 110,
          height: 140,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The card has a fixed size, so the letters can't grow much.
              Text(emoji, style: const TextStyle(fontSize: 38), textScaler: TextScaler.noScaling),
              Text(
                label,
                textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15),
                style: TextStyle(
                  color: light ? Colors.white : const Color(0xFF1A1D28),
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;

  const _FeatureRow({
    required this.emoji,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.colorScheme.onSurface;
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : _accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: text,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: text.withValues(alpha: 0.55),
                    fontSize: 13,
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

// =====================================================================
// Pages 2-4: single choice
// =====================================================================

class _ChoicePage extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<_Option> options;
  final String? selected;
  final ValueChanged<String> onSelect;

  const _ChoicePage({
    required this.title,
    required this.subtitle,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      children: [
        _PageHeader(title: title, subtitle: subtitle),
        const SizedBox(height: 22),
        for (final o in options)
          _OptionCard(
            option: o,
            selected: o.value == selected,
            onTap: () {
              HapticFeedback.lightImpact();
              onSelect(o.value);
            },
          ),
      ],
    );
  }
}

class _PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _PageHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).colorScheme.onSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: text,
            fontSize: 26,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: TextStyle(
            color: text.withValues(alpha: 0.6),
            fontSize: 15,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _OptionCard extends StatelessWidget {
  final _Option option;
  final bool selected;
  final VoidCallback onTap;

  const _OptionCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.colorScheme.onSurface;
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected
                ? _accent.withValues(alpha: isDark ? 0.18 : 0.08)
                : (isDark
                      ? Colors.white.withValues(alpha: 0.04)
                      : Colors.black.withValues(alpha: 0.025)),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? _accent
                  : (isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.black.withValues(alpha: 0.07)),
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              AnimatedScale(
                scale: selected ? 1.08 : 1,
                duration: const Duration(milliseconds: 220),
                child: Container(
                  width: 50,
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.06)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    option.emoji,
                    style: const TextStyle(fontSize: 26),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(option.title),
                      style: TextStyle(
                        color: text,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tr(option.subtitle),
                      style: TextStyle(
                        color: text.withValues(alpha: 0.55),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? _accent : Colors.transparent,
                  border: Border.all(
                    color: selected ? _accent : text.withValues(alpha: 0.25),
                    width: 2,
                  ),
                ),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: Colors.white,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// Page 4: topics (multi-select, optional)
// =====================================================================

class _TopicsPage extends StatelessWidget {
  final List<_Topic> topics;
  final bool loading;
  final Set<int> selected;
  final ValueChanged<int> onToggle;

  const _TopicsPage({
    required this.topics,
    required this.loading,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.colorScheme.onSurface;
    final isDark = theme.brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      children: [
        _PageHeader(
          title: tr('What do you like to study?'),
          subtitle: tr("Pick a few and we'll fill your feed with them."),
        ),
        const SizedBox(height: 22),
        if (loading)
          const Padding(
            padding: EdgeInsets.only(top: 60),
            child: Center(child: CircularProgressIndicator(color: _accent)),
          )
        else if (topics.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 60),
            child: Text(
              tr('No topics yet. You can skip this step.'),
              textAlign: TextAlign.center,
              style: TextStyle(color: text.withValues(alpha: 0.5)),
            ),
          )
        else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final t in topics)
                GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onToggle(t.id);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: selected.contains(t.id)
                          ? _accent
                          : (isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : Colors.black.withValues(alpha: 0.04)),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: selected.contains(t.id)
                            ? _accent
                            : (isDark
                                  ? Colors.white.withValues(alpha: 0.1)
                                  : Colors.black.withValues(alpha: 0.08)),
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (selected.contains(t.id)) ...[
                            const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            t.name,
                            style: TextStyle(
                              color: selected.contains(t.id)
                                  ? Colors.white
                                  : text,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

// =====================================================================
// Page 5: all set
// =====================================================================

class _DonePage extends StatelessWidget {
  final _Option? country;
  final _Option? level;
  final _Option? goal;
  final bool active;

  const _DonePage({
    required this.country,
    required this.level,
    required this.goal,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).colorScheme.onSurface;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 8),
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            key: ValueKey(active),
            tween: Tween(begin: 0, end: active ? 1 : 0),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF6B7BFF), _accent],
                ),
                boxShadow: [
                  BoxShadow(
                    color: _accent.withValues(alpha: 0.4),
                    blurRadius: 30,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 64,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            tr("You're all set! 🎉"),
            style: TextStyle(
              color: text,
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            tr('Your study space is ready. Time to start learning.'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: text.withValues(alpha: 0.6),
              fontSize: 16,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              if (country != null)
                _SummaryChip('${country!.emoji}  ${tr(country!.title)}'),
              if (level != null)
                _SummaryChip('${level!.emoji}  ${tr(level!.title)}'),
              if (goal != null) _SummaryChip('${goal!.emoji}  ${tr(goal!.title)}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;

  const _SummaryChip(this.label);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: _accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(color: text, fontWeight: FontWeight.w700),
      ),
    );
  }
}
