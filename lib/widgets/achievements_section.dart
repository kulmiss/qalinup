import 'package:flutter/material.dart';

class AchievementsSection extends StatelessWidget {
  const AchievementsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    // List of 20 achievements with categories
    final List<Map<String, dynamic>> achievements = [
      // --- MILESTONES ---
      {
        'title': 'Early Adopter',
        'subtitle': 'Joined during platform launch',
        'category': 'Milestone',
        'icon': Icons.star_rounded,
        'color': Colors.amber,
        'unlocked': true,
      },
      {
        'title': '7-Day Streak',
        'subtitle': 'Active for a full week',
        'category': 'Milestone',
        'icon': Icons.local_fire_department_rounded,
        'color': Colors.deepOrangeAccent,
        'unlocked': true,
      },
      {
        'title': 'Monthly Master',
        'subtitle': 'Maintained a 30-day streak',
        'category': 'Milestone',
        'icon': Icons.whatshot_rounded,
        'color': Colors.redAccent,
        'unlocked': false,
      },
      {
        'title': 'Century Club',
        'subtitle': 'Logged in 100 separate days',
        'category': 'Milestone',
        'icon': Icons.calendar_today_rounded,
        'color': Colors.blueGrey,
        'unlocked': false,
      },
      {
        'title': 'Veteran Status',
        'subtitle': 'Account active for over a year',
        'category': 'Milestone',
        'icon': Icons.verified_user_rounded,
        'color': Colors.indigo,
        'unlocked': false,
      },

      // --- PERFORMANCE ---
      {
        'title': 'Quiz Master',
        'subtitle': 'Completed over 50 quizzes',
        'category': 'Performance',
        'icon': Icons.psychology_rounded,
        'color': Colors.purpleAccent,
        'unlocked': true,
      },
      {
        'title': 'Speed Demon',
        'subtitle': 'Finished test under 2 mins',
        'category': 'Performance',
        'icon': Icons.bolt_rounded,
        'color': Colors.amberAccent,
        'unlocked': false,
      },
      {
        'title': 'Perfectionist',
        'subtitle': 'Scored 100% on 10 tests',
        'category': 'Performance',
        'icon': Icons.verified_rounded,
        'color': Colors.tealAccent,
        'unlocked': false,
      },
      {
        'title': 'High Scorer',
        'subtitle': 'Achieved 95%+ average score',
        'category': 'Performance',
        'icon': Icons.trending_up_rounded,
        'color': Colors.green,
        'unlocked': true,
      },
      {
        'title': 'Marathon Runner',
        'subtitle': 'Completed 5 quizzes in one session',
        'category': 'Performance',
        'icon': Icons.directions_run_rounded,
        'color': Colors.lightGreen,
        'unlocked': false,
      },

      // --- ENGAGEMENT ---
      {
        'title': 'Config Guru',
        'subtitle': 'Updated 100+ settings',
        'category': 'Engagement',
        'icon': Icons.settings_suggest_rounded,
        'color': Colors.blueAccent,
        'unlocked': true,
      },
      {
        'title': 'Night Owl',
        'subtitle': 'Completed session past midnight',
        'category': 'Engagement',
        'icon': Icons.nightlight_round,
        'color': Colors.indigoAccent,
        'unlocked': true,
      },
      {
        'title': 'Community Helper',
        'subtitle': 'Contributed feedback & reports',
        'category': 'Engagement',
        'icon': Icons.people_rounded,
        'color': Colors.cyanAccent,
        'unlocked': false,
      },
      {
        'title': 'Social Butterfly',
        'subtitle': 'Shared results with friends',
        'category': 'Engagement',
        'icon': Icons.share_rounded,
        'color': Colors.pinkAccent,
        'unlocked': false,
      },
      {
        'title': 'Early Bird',
        'subtitle': 'Completed a task before 6 AM',
        'category': 'Engagement',
        'icon': Icons.wb_sunny_rounded,
        'color': Colors.orangeAccent,
        'unlocked': false,
      },

      // --- MASTERY ---
      {
        'title': 'Flashcard Expert',
        'subtitle': 'Reviewed 500+ flashcards',
        'category': 'Mastery',
        'icon': Icons.style_rounded,
        'color': Colors.greenAccent,
        'unlocked': false,
      },
      {
        'title': 'Elite Achiever',
        'subtitle': 'Reached top 10% leaderboard',
        'category': 'Mastery',
        'icon': Icons.emoji_events_rounded,
        'color': Colors.orange,
        'unlocked': false,
      },
      {
        'title': 'Polymath',
        'subtitle': 'Completed all core subjects',
        'category': 'Mastery',
        'icon': Icons.school_rounded,
        'color': Colors.deepPurpleAccent,
        'unlocked': false,
      },
      {
        'title': 'Unstoppable',
        'subtitle': '50 correct answers in a row',
        'category': 'Mastery',
        'icon': Icons.local_activity_rounded,
        'color': Colors.yellowAccent,
        'unlocked': false,
      },
      {
        'title': 'Grandmaster',
        'subtitle': 'Unlocked all standard badges',
        'category': 'Mastery',
        'icon': Icons.workspace_premium_rounded,
        'color': Colors.amber,
        'unlocked': false,
      },
    ];

    final unlockedCount = achievements
        .where((a) => a['unlocked'] == true)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.emoji_events_outlined,
                  size: 22,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                ),
                const SizedBox(width: 10),
                Text(
                  'Achievements',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$unlockedCount / ${achievements.length}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // 2-Column Grid Layout
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.15,
          ),
          itemCount: achievements.length,
          itemBuilder: (context, index) {
            final item = achievements[index];
            final bool unlocked = item['unlocked'] as bool;
            final Color itemColor = item['color'] as Color;

            return InkWell(
              onTap: () {
                _showAchievementDetails(context, item, isDarkMode);
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDarkMode
                      ? Colors.white.withValues(alpha: unlocked ? 0.05 : 0.02)
                      : Colors.black.withValues(alpha: unlocked ? 0.03 : 0.01),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDarkMode
                        ? Colors.white.withValues(alpha: unlocked ? 0.12 : 0.05)
                        : Colors.black.withValues(
                            alpha: unlocked ? 0.08 : 0.03,
                          ),
                    width: 1.0,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top Row: Icon + Status Indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: unlocked
                                ? itemColor.withValues(alpha: 0.15)
                                : (isDarkMode
                                      ? Colors.white.withValues(alpha: 0.03)
                                      : Colors.black.withValues(alpha: 0.03)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            item['icon'] as IconData,
                            color: unlocked
                                ? itemColor
                                : theme.colorScheme.onSurface.withValues(
                                    alpha: 0.3,
                                  ),
                            size: 22,
                          ),
                        ),
                        Icon(
                          unlocked
                              ? Icons.check_circle_rounded
                              : Icons.lock_outline_rounded,
                          color: unlocked
                              ? Colors.amber
                              : theme.colorScheme.onSurface.withValues(
                                  alpha: 0.25,
                                ),
                          size: 18,
                        ),
                      ],
                    ),

                    // Bottom Text Info: Title & Subtitle
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: unlocked
                                ? theme.colorScheme.onSurface
                                : theme.colorScheme.onSurface.withValues(
                                    alpha: 0.5,
                                  ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item['subtitle'] as String,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: unlocked ? 0.65 : 0.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  void _showAchievementDetails(
    BuildContext context,
    Map<String, dynamic> item,
    bool isDarkMode,
  ) {
    final theme = Theme.of(context);
    final bool unlocked = item['unlocked'] as bool;
    final Color itemColor = item['color'] as Color;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        final bottomPadding = MediaQuery.of(context).padding.bottom;

        return Padding(
          padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + bottomPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag Handle Indicator
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),

              // Large Badge Icon
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: unlocked
                      ? itemColor.withValues(alpha: 0.15)
                      : theme.colorScheme.onSurface.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(
                  item['icon'] as IconData,
                  color: unlocked
                      ? itemColor
                      : theme.colorScheme.onSurface.withValues(alpha: 0.3),
                  size: 38,
                ),
              ),
              const SizedBox(height: 16),

              // Category Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item['category'] as String,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Title
              Text(
                item['title'] as String,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              // Subtitle / Description
              Text(
                item['subtitle'] as String,
                style: TextStyle(
                  fontSize: 14,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Status Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: unlocked
                      ? Colors.amber.withValues(alpha: 0.1)
                      : theme.colorScheme.onSurface.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: unlocked
                        ? Colors.amber.withValues(alpha: 0.3)
                        : theme.colorScheme.onSurface.withValues(alpha: 0.08),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      unlocked
                          ? Icons.check_circle_rounded
                          : Icons.lock_outline_rounded,
                      color: unlocked
                          ? Colors.amber
                          : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      unlocked ? 'Unlocked & Claimed' : 'Locked Achievement',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: unlocked
                            ? (isDarkMode
                                  ? Colors.amberAccent
                                  : Colors.amber.shade800)
                            : theme.colorScheme.onSurface.withValues(
                                alpha: 0.6,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
