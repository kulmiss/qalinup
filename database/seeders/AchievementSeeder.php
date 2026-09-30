<?php

namespace Database\Seeders;

use App\Models\Achievement;
use Illuminate\Database\Seeder;

/**
 * The 100 Ilays achievements.
 *
 *   php artisan db:seed --class=AchievementSeeder
 *
 * Safe to re-run: matched by `key`, so titles/goals update in place and
 * nobody loses a badge they already earned.
 */
class AchievementSeeder extends Seeder
{
    public function run(): void
    {
        $rows = [
            // ---------------- Flashcard sets (7) ----------------
            ['first_set',        'First Set',          'Create your first flashcard set',            '🗂',  'sets_created', 1],
            ['sets_3',           'Getting Organised',  'Create 3 flashcard sets',                    '📁', 'sets_created', 3],
            ['set_collector',    'Set Collector',      'Create 5 flashcard sets',                    '📚', 'sets_created', 5],
            ['set_builder',      'Set Builder',        'Create 10 flashcard sets',                   '🏗️', 'sets_created', 10],
            ['set_master',       'Set Master',         'Create 25 flashcard sets',                   '🎓', 'sets_created', 25],
            ['sets_50',          'Librarian',          'Create 50 flashcard sets',                   '🏫', 'sets_created', 50],
            ['sets_100',         'Set Legend',         'Create 100 flashcard sets',                  '🏰', 'sets_created', 100],

            // ---------------- Flashcards written (8) ----------------
            ['card_starter',     'Card Starter',       'Write 10 flashcards',                        '✏️', 'cards_created', 10],
            ['cards_25',         'Quick Writer',       'Write 25 flashcards',                        '📝', 'cards_created', 25],
            ['card_crafter',     'Card Crafter',       'Write 50 flashcards',                        '🃏', 'cards_created', 50],
            ['card_century',     'Century of Cards',   'Write 100 flashcards',                       '💯', 'cards_created', 100],
            ['cards_250',        'Card Factory',       'Write 250 flashcards',                       '🏭', 'cards_created', 250],
            ['card_legend',      'Card Legend',        'Write 500 flashcards',                       '🏛️', 'cards_created', 500],
            ['cards_1000',       'Thousand Cards',     'Write 1,000 flashcards',                     '🗃️', 'cards_created', 1000],
            ['cards_2500',       'Encyclopedia',       'Write 2,500 flashcards',                     '📖', 'cards_created', 2500],

            // ---------------- Posts (6) ----------------
            ['first_post',       'Say Hello',          'Share your first post',                      '👋', 'posts_created', 1],
            ['posts_5',          'Chatty',             'Share 5 posts',                              '💬', 'posts_created', 5],
            ['regular_voice',    'Regular Voice',      'Share 10 posts',                             '🗣️', 'posts_created', 10],
            ['posts_25',         'Storyteller',        'Share 25 posts',                             '📰', 'posts_created', 25],
            ['community_pillar', 'Community Pillar',   'Share 50 posts',                             '🌟', 'posts_created', 50],
            ['posts_100',        'Voice of Ilays',     'Share 100 posts',                            '📢', 'posts_created', 100],

            // ---------------- Photos (5) ----------------
            ['snapshot',         'Snapshot',           'Post your first photo',                      '📸', 'photos_posted', 1],
            ['photos_5',         'Photo Notes',        'Post 5 photos',                              '🖼️', 'photos_posted', 5],
            ['photos_10',        'Shutterbug',         'Post 10 photos',                             '📷', 'photos_posted', 10],
            ['photos_25',        'Gallery',            'Post 25 photos',                             '🎞️', 'photos_posted', 25],
            ['photos_50',        'Photographer',       'Post 50 photos',                             '🎥', 'photos_posted', 50],

            // ---------------- Likes received (9) ----------------
            ['first_like',       'First Like',         'Get your first like from someone',           '❤️', 'likes_received', 1],
            ['likes_in_5',       'Noticed',            'Get 5 likes on your posts',                  '💌', 'likes_received', 5],
            ['rising_star',      'Rising Star',        'Get 10 likes on your posts',                 '⭐', 'likes_received', 10],
            ['likes_in_25',      'Popular',            'Get 25 likes on your posts',                 '✨', 'likes_received', 25],
            ['fan_favourite',    'Fan Favourite',      'Get 50 likes on your posts',                 '🔥', 'likes_received', 50],
            ['crowd_favourite',  'Crowd Favourite',    'Get 100 likes on your posts',                '👑', 'likes_received', 100],
            ['likes_in_250',     'Trendsetter',        'Get 250 likes on your posts',                '🚀', 'likes_received', 250],
            ['likes_in_500',     'Celebrity',          'Get 500 likes on your posts',                '🌠', 'likes_received', 500],
            ['likes_in_1000',    'Legendary',          'Get 1,000 likes on your posts',              '🏆', 'likes_received', 1000],

            // ---------------- Likes given (7) ----------------
            ['kind_heart',       'Kind Heart',         "Like someone else's post",                   '💙', 'likes_given', 1],
            ['likes_out_10',     'Encourager',         'Give 10 likes',                              '👍', 'likes_given', 10],
            ['cheerleader',      'Cheerleader',        'Give 25 likes',                              '📣', 'likes_given', 25],
            ['likes_out_50',     'Good Friend',        'Give 50 likes',                              '🫶', 'likes_given', 50],
            ['super_supporter',  'Super Supporter',    'Give 100 likes',                             '🤝', 'likes_given', 100],
            ['likes_out_250',    'Big Heart',          'Give 250 likes',                             '💖', 'likes_given', 250],
            ['likes_out_500',    'Heart of Gold',      'Give 500 likes',                             '💛', 'likes_given', 500],

            // ---------------- Topics (5) ----------------
            ['topics_1',         'Tagged',             'Add a topic to a post or set',               '🏷️', 'topics_used', 1],
            ['topics_3',         'Curious',            'Use 3 different topics',                     '🔍', 'topics_used', 3],
            ['explorer',         'Explorer',           'Use 5 different topics',                     '🧭', 'topics_used', 5],
            ['topics_10',        'Well-Rounded',       'Use 10 different topics',                    '🌍', 'topics_used', 10],
            ['topics_20',        'Polymath',           'Use 20 different topics',                    '🧠', 'topics_used', 20],

            // ---------------- Study sessions (8) ----------------
            ['study_1',          'First Study',        'Finish your first study session',            '📖', 'study_sessions', 1],
            ['study_5',          'Warming Up',         'Finish 5 study sessions',                    '🌱', 'study_sessions', 5],
            ['study_10',         'Study Buddy',        'Finish 10 study sessions',                   '📘', 'study_sessions', 10],
            ['study_25',         'Dedicated',          'Finish 25 study sessions',                   '🎯', 'study_sessions', 25],
            ['study_50',         'Hard Worker',        'Finish 50 study sessions',                   '💪', 'study_sessions', 50],
            ['study_100',        'Scholar',            'Finish 100 study sessions',                  '🧑‍🎓', 'study_sessions', 100],
            ['study_250',        'Bookworm',           'Finish 250 study sessions',                  '🐛', 'study_sessions', 250],
            ['study_500',        'Mastermind',         'Finish 500 study sessions',                  '🦉', 'study_sessions', 500],

            // ---------------- Cards studied (6) ----------------
            ['studied_50',       'Flash Reader',       'Study 50 cards',                             '⚡', 'cards_studied', 50],
            ['studied_100',      'Card Runner',        'Study 100 cards',                            '🏃', 'cards_studied', 100],
            ['studied_500',      'Card Marathon',      'Study 500 cards',                            '🏅', 'cards_studied', 500],
            ['studied_1000',     'Memory Machine',     'Study 1,000 cards',                          '🤖', 'cards_studied', 1000],
            ['studied_5000',     'Memory Palace',      'Study 5,000 cards',                          '🏯', 'cards_studied', 5000],
            ['studied_10000',    'Unstoppable',        'Study 10,000 cards',                         '🌋', 'cards_studied', 10000],

            // ---------------- Streaks (8) ----------------
            ['streak_2',         'Back Again',         'Study 2 days in a row',                      '🔁', 'study_streak', 2],
            ['streak_3',         'On a Roll',          'Study 3 days in a row',                      '🎲', 'study_streak', 3],
            ['streak_7',         'Week Warrior',       'Study 7 days in a row',                      '🔥', 'study_streak', 7],
            ['streak_14',        'Two-Week Streak',    'Study 14 days in a row',                     '☄️', 'study_streak', 14],
            ['streak_30',        'Monthly Master',     'Study 30 days in a row',                     '📅', 'study_streak', 30],
            ['streak_60',        'Iron Will',          'Study 60 days in a row',                     '🛡️', 'study_streak', 60],
            ['streak_100',       'Hundred Days',       'Study 100 days in a row',                    '💎', 'study_streak', 100],
            ['streak_365',       'Year of Learning',   'Study 365 days in a row',                    '🌞', 'study_streak', 365],

            // ---------------- Study days (6) ----------------
            ['days_5',           'Regular',            'Study on 5 different days',                  '🗓️', 'study_days', 5],
            ['days_10',          'Habit Forming',      'Study on 10 different days',                 '🔂', 'study_days', 10],
            ['days_30',          'Committed',          'Study on 30 different days',                 '📆', 'study_days', 30],
            ['days_50',          'Devoted',            'Study on 50 different days',                 '🕯️', 'study_days', 50],
            ['days_100',         'Lifelong Learner',   'Study on 100 different days',                '🌳', 'study_days', 100],
            ['days_200',         'Evergreen',          'Study on 200 different days',                '🌲', 'study_days', 200],

            // ---------------- Sets studied (5) ----------------
            ['sets_studied_1',   'Opening the Book',   'Study your first set',                       '📕', 'sets_studied', 1],
            ['sets_studied_5',   'Browser',            'Study 5 different sets',                     '📗', 'sets_studied', 5],
            ['sets_studied_10',  'Explorer of Sets',   'Study 10 different sets',                    '📙', 'sets_studied', 10],
            ['sets_studied_25',  'Well Read',          'Study 25 different sets',                    '📚', 'sets_studied', 25],
            ['sets_studied_50',  'Knowledge Seeker',   'Study 50 different sets',                    '🔭', 'sets_studied', 50],

            // ---------------- Others' sets studied (4) ----------------
            ['borrowed_1',       'Learning Together',  "Study someone else's set",                   '🤲', 'others_sets_studied', 1],
            ['borrowed_5',       'Team Player',        "Study 5 other people's sets",                '👥', 'others_sets_studied', 5],
            ['borrowed_10',      'Study Circle',       "Study 10 other people's sets",               '⭕', 'others_sets_studied', 10],
            ['borrowed_25',      'Community Learner',  "Study 25 other people's sets",               '🌐', 'others_sets_studied', 25],

            // ---------------- Your sets used by others (6) ----------------
            ['helper_1',         'Helpful',            'Someone studied one of your sets',           '🙌', 'my_sets_studied_by_others', 1],
            ['helper_5',         'Teacher',            '5 people studied your sets',                 '🧑‍🏫', 'my_sets_studied_by_others', 5],
            ['helper_10',        'Mentor',             '10 people studied your sets',                '🎖️', 'my_sets_studied_by_others', 10],
            ['helper_25',        'Class Hero',         '25 people studied your sets',                '🦸', 'my_sets_studied_by_others', 25],
            ['helper_50',        'Inspiring',          '50 people studied your sets',                '💡', 'my_sets_studied_by_others', 50],
            ['helper_100',       'Ustaad',             '100 people studied your sets',               '🕌', 'my_sets_studied_by_others', 100],

            // ---------------- Time of day & Friday (6) ----------------
            ['night_owl',        'Night Owl',          'Study after 11 pm',                          '🌙', 'night_sessions', 1],
            ['night_owl_10',     'Midnight Scholar',   'Study after 11 pm, 10 times',                '🌌', 'night_sessions', 10],
            ['early_bird',       'Early Bird',         'Study between 5 and 7 am',                   '🐦', 'early_sessions', 1],
            ['early_bird_10',    'Fajr Achiever',      'Study between 5 and 7 am, 10 times',         '🌅', 'early_sessions', 10],
            ['friday_1',         'Jumu\'ah Study',     'Study on a Friday',                          '🕋', 'friday_sessions', 1],
            ['friday_10',        'Friday Regular',     'Study on 10 Fridays',                        '📿', 'friday_sessions', 10],

            // ---------------- Membership & specials (4) ----------------
            ['member_30',        'One Month In',       'Be an Ilays member for 30 days',             '🎂', 'account_age_days', 30],
            ['member_100',       'Hundred Days In',    'Be an Ilays member for 100 days',            '🎈', 'account_age_days', 100],
            ['member_365',       'Anniversary',        'Be an Ilays member for a whole year',        '🎉', 'account_age_days', 365],
            ['big_set',          'Heavyweight',        'Make a single set with 50+ cards',           '🐘', 'largest_set', 50],
        ];

        foreach ($rows as $i => [$key, $title, $description, $icon, $metric, $goal]) {
            Achievement::updateOrCreate(
                ['key' => $key],
                [
                    'title'       => $title,
                    'description' => $description,
                    'icon'        => $icon,
                    'metric'      => $metric,
                    'goal'        => $goal,
                    'position'    => $i,
                    'is_active'   => true,
                ],
            );
        }

        $this->command?->info('Achievements: ' . count($rows) . ' ready.');
    }
}