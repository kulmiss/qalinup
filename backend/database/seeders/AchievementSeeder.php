<?php

namespace Database\Seeders;

use App\Models\Achievement;
use Illuminate\Database\Seeder;

/**
 * The 100 achievements. "{app}" in a title or description shows as the
 * app's name (configs table, app_name).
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
            ['first_set',        'First Set', 'Every great library starts with one book. Create your very first flashcard set!', '🗂',  'sets_created', 1],
            ['sets_3',           'Getting Organised', 'Three sets in and your subjects are getting tidy. Create 3 flashcard sets.', '📁', 'sets_created', 3],
            ['set_collector',    'Set Collector', 'Your shelf is filling up nicely! Create 5 flashcard sets.', '📚', 'sets_created', 5],
            ['set_builder',      'Set Builder', 'Brick by brick, set by set. Create 10 flashcard sets.', '🏗️', 'sets_created', 10],
            ['set_master',       'Set Master', '25 sets? You\'re basically writing your own textbook. Create 25 flashcard sets.', '🎓', 'sets_created', 25],
            ['sets_50',          'Librarian', 'You could open a school library with this! Create 50 flashcard sets.', '🏫', 'sets_created', 50],
            ['sets_100',         'Set Legend', 'A whole castle of knowledge, built by you. Create 100 flashcard sets.', '🏰', 'sets_created', 100],

            // ---------------- Flashcards written (8) ----------------
            ['card_starter',     'Card Starter', 'The pen is warmed up! Write 10 flashcards in any of your sets.', '✏️', 'cards_created', 10],
            ['cards_25',         'Quick Writer', 'Your fingers are flying. Write 25 flashcards.', '📝', 'cards_created', 25],
            ['card_crafter',     'Card Crafter', 'Fifty cards, all handmade by you. Write 50 flashcards.', '🃏', 'cards_created', 50],
            ['card_century',     'Century of Cards', 'Triple digits! Write 100 flashcards.', '💯', 'cards_created', 100],
            ['cards_250',        'Card Factory', 'You\'re making cards like a factory. Write 250 flashcards.', '🏭', 'cards_created', 250],
            ['card_legend',      'Card Legend', 'Even teachers would take notes from you. Write 500 flashcards.', '🏛️', 'cards_created', 500],
            ['cards_1000',       'Thousand Cards', 'A thousand cards. That\'s a serious brain archive! Write 1,000 flashcards.', '🗃️', 'cards_created', 1000],
            ['cards_2500',       'Encyclopedia', 'You\'ve basically written an encyclopedia. Write 2,500 flashcards.', '📖', 'cards_created', 2500],

            // ---------------- Posts (6) ----------------
            ['first_post',       'Say Hello', 'Say hi to your classmates! Share your first post with the community.', '👋', 'posts_created', 1],
            ['posts_5',          'Chatty', 'You\'ve got things to say, and we love it. Share 5 posts.', '💬', 'posts_created', 5],
            ['regular_voice',    'Regular Voice', 'People are starting to know your name. Share 10 posts.', '🗣️', 'posts_created', 10],
            ['posts_25',         'Storyteller', 'Every post tells a story. Share 25 posts with the community.', '📰', 'posts_created', 25],
            ['community_pillar', 'Community Pillar', 'The community leans on you. Share 50 posts.', '🌟', 'posts_created', 50],
            ['posts_100',        'Voice of {app}', 'One of the loudest (and best) voices around. Share 100 posts.', '📢', 'posts_created', 100],

            // ---------------- Photos (5) ----------------
            ['snapshot',         'Snapshot', 'Notes on paper? Snap them! Post your first photo.', '📸', 'photos_posted', 1],
            ['photos_5',         'Photo Notes', 'A picture is worth a thousand flashcards. Post 5 photos.', '🖼️', 'photos_posted', 5],
            ['photos_10',        'Shutterbug', 'Click, click, click! Post 10 photos.', '📷', 'photos_posted', 10],
            ['photos_25',        'Gallery', 'Your posts are turning into a gallery. Post 25 photos.', '🎞️', 'photos_posted', 25],
            ['photos_50',        'Photographer', 'Pro photographer unlocked. Post 50 photos.', '🎥', 'photos_posted', 50],

            // ---------------- Likes received (9) ----------------
            ['first_like',       'First Like', 'Someone out there loved what you shared! Get your first like on a post.', '❤️', 'likes_received', 1],
            ['likes_in_5',       'Noticed', 'People are noticing you. Get 5 likes on your posts.', '💌', 'likes_received', 5],
            ['rising_star',      'Rising Star', 'Your star is rising. Get 10 likes on your posts.', '⭐', 'likes_received', 10],
            ['likes_in_25',      'Popular', 'Your posts are a hit! Get 25 likes on your posts.', '✨', 'likes_received', 25],
            ['fan_favourite',    'Fan Favourite', 'You\'ve got fans now! Get 50 likes on your posts.', '🔥', 'likes_received', 50],
            ['crowd_favourite',  'Crowd Favourite', 'The crowd goes wild! Get 100 likes on your posts.', '👑', 'likes_received', 100],
            ['likes_in_250',     'Trendsetter', 'Everyone wants to post like you. Get 250 likes on your posts.', '🚀', 'likes_received', 250],
            ['likes_in_500',     'Celebrity', 'Can we get your autograph? Get 500 likes on your posts.', '🌠', 'likes_received', 500],
            ['likes_in_1000',    'Legendary', 'Legends are made, not born. Get 1,000 likes on your posts.', '🏆', 'likes_received', 1000],

            // ---------------- Likes given (7) ----------------
            ['kind_heart',       'Kind Heart', 'A little love goes a long way. Like someone else\'s post for the first time.', '💙', 'likes_given', 1],
            ['likes_out_10',     'Encourager', 'Cheer your classmates on! Give 10 likes.', '👍', 'likes_given', 10],
            ['cheerleader',      'Cheerleader', 'Pom-poms ready! Give 25 likes.', '📣', 'likes_given', 25],
            ['likes_out_50',     'Good Friend', 'The kind of friend everyone needs. Give 50 likes.', '🫶', 'likes_given', 50],
            ['super_supporter',  'Super Supporter', 'Your support keeps the community going. Give 100 likes.', '🤝', 'likes_given', 100],
            ['likes_out_250',    'Big Heart', 'That heart of yours is huge. Give 250 likes.', '💖', 'likes_given', 250],
            ['likes_out_500',    'Heart of Gold', 'Pure gold. Give 500 likes and spread the good vibes.', '💛', 'likes_given', 500],

            // ---------------- Topics (5) ----------------
            ['topics_1',         'Tagged', 'Help people find your work! Add a topic like #Biology to a post or set.', '🏷️', 'topics_used', 1],
            ['topics_3',         'Curious', 'Curiosity is a superpower. Use 3 different topics on your posts or sets.', '🔍', 'topics_used', 3],
            ['explorer',         'Explorer', 'You\'re mapping out new subjects. Use 5 different topics.', '🧭', 'topics_used', 5],
            ['topics_10',        'Well-Rounded', 'A bit of everything, and good at all of it. Use 10 different topics.', '🌍', 'topics_used', 10],
            ['topics_20',        'Polymath', 'Biology today, history tomorrow, maths next. Use 20 different topics.', '🧠', 'topics_used', 20],

            // ---------------- Study sessions (8) ----------------
            ['study_1',          'First Study', 'The first step is the hardest, and you took it! Finish your first study session.', '📖', 'study_sessions', 1],
            ['study_5',          'Warming Up', 'Your brain is warming up nicely. Finish 5 study sessions.', '🌱', 'study_sessions', 5],
            ['study_10',         'Study Buddy', 'Consider us your study buddy. Finish 10 study sessions.', '📘', 'study_sessions', 10],
            ['study_25',         'Dedicated', 'Real dedication shows. Finish 25 study sessions.', '🎯', 'study_sessions', 25],
            ['study_50',         'Hard Worker', 'Hard work beats talent when talent doesn\'t work. Finish 50 study sessions.', '💪', 'study_sessions', 50],
            ['study_100',        'Scholar', 'A true scholar in the making. Finish 100 study sessions.', '🧑‍🎓', 'study_sessions', 100],
            ['study_250',        'Bookworm', 'You eat books for breakfast. Finish 250 study sessions.', '🐛', 'study_sessions', 250],
            ['study_500',        'Mastermind', 'Wise as an owl. Finish 500 study sessions.', '🦉', 'study_sessions', 500],

            // ---------------- Cards studied (6) ----------------
            ['studied_50',       'Flash Reader', 'Flip, flip, flip! Study 50 flashcards.', '⚡', 'cards_studied', 50],
            ['studied_100',      'Card Runner', 'You\'re racing through those cards. Study 100 flashcards.', '🏃', 'cards_studied', 100],
            ['studied_500',      'Card Marathon', 'It\'s a marathon, not a sprint. Study 500 flashcards.', '🏅', 'cards_studied', 500],
            ['studied_1000',     'Memory Machine', 'Your memory works like a machine. Study 1,000 flashcards.', '🤖', 'cards_studied', 1000],
            ['studied_5000',     'Memory Palace', 'You\'ve built a whole palace in your mind. Study 5,000 flashcards.', '🏯', 'cards_studied', 5000],
            ['studied_10000',    'Unstoppable', 'Nothing can stop you now. Study 10,000 flashcards.', '🌋', 'cards_studied', 10000],

            // ---------------- Streaks (8) ----------------
            ['streak_2',         'Back Again', 'You came back! Study 2 days in a row. Miss a day and your streak starts over.', '🔁', 'study_streak', 2],
            ['streak_3',         'On a Roll', 'Three in a row, you\'re on a roll! Study 3 days in a row.', '🎲', 'study_streak', 3],
            ['streak_7',         'Week Warrior', 'A full week without missing a day! Study 7 days in a row.', '🔥', 'study_streak', 7],
            ['streak_14',        'Two-Week Streak', 'Two weeks strong and still burning. Study 14 days in a row.', '☄️', 'study_streak', 14],
            ['streak_30',        'Monthly Master', 'A whole month, every single day. Study 30 days in a row.', '📅', 'study_streak', 30],
            ['streak_60',        'Iron Will', 'Nothing can break your will. Study 60 days in a row.', '🛡️', 'study_streak', 60],
            ['streak_100',       'Hundred Days', '100 days, zero excuses. Study 100 days in a row.', '💎', 'study_streak', 100],
            ['streak_365',       'Year of Learning', 'A full year without missing a single day. Legendary! Study 365 days in a row.', '🌞', 'study_streak', 365],

            // ---------------- Study days (6) ----------------
            ['days_5',           'Regular', 'They don\'t have to be in a row, just keep showing up. Study on 5 different days.', '🗓️', 'study_days', 5],
            ['days_10',          'Habit Forming', 'A habit is forming! Study on 10 different days.', '🔂', 'study_days', 10],
            ['days_30',          'Committed', 'You\'re committed, and it shows. Study on 30 different days.', '📆', 'study_days', 30],
            ['days_50',          'Devoted', 'Devoted to learning. Study on 50 different days.', '🕯️', 'study_days', 50],
            ['days_100',         'Lifelong Learner', 'Learning is part of your life now. Study on 100 different days.', '🌳', 'study_days', 100],
            ['days_200',         'Evergreen', 'Like an evergreen tree, you never stop growing. Study on 200 different days.', '🌲', 'study_days', 200],

            // ---------------- Sets studied (5) ----------------
            ['sets_studied_1',   'Opening the Book', 'Open a set and start learning. Study your first set.', '📕', 'sets_studied', 1],
            ['sets_studied_5',   'Browser', 'Shopping around for knowledge? Study 5 different sets.', '📗', 'sets_studied', 5],
            ['sets_studied_10',  'Explorer of Sets', 'So many sets, so much to learn. Study 10 different sets.', '📙', 'sets_studied', 10],
            ['sets_studied_25',  'Well Read', 'Well read and proud of it. Study 25 different sets.', '📚', 'sets_studied', 25],
            ['sets_studied_50',  'Knowledge Seeker', 'Always hungry for more. Study 50 different sets.', '🔭', 'sets_studied', 50],

            // ---------------- Others' sets studied (4) ----------------
            ['borrowed_1',       'Learning Together', 'Learning is better together. Study a set someone else made.', '🤲', 'others_sets_studied', 1],
            ['borrowed_5',       'Team Player', 'Great students learn from each other. Study 5 sets made by other people.', '👥', 'others_sets_studied', 5],
            ['borrowed_10',      'Study Circle', 'Welcome to the study circle. Study 10 sets made by other people.', '⭕', 'others_sets_studied', 10],
            ['borrowed_25',      'Community Learner', 'The whole community is your classroom. Study 25 sets made by other people.', '🌐', 'others_sets_studied', 25],

            // ---------------- Your sets used by others (6) ----------------
            ['helper_1',         'Helpful', 'Your set helped someone learn! Get 1 person to study one of your sets.', '🙌', 'my_sets_studied_by_others', 1],
            ['helper_5',         'Teacher', 'Teaching without a classroom. Get 5 people to study your sets.', '🧑‍🏫', 'my_sets_studied_by_others', 5],
            ['helper_10',        'Mentor', 'Students look up to you. Get 10 people to study your sets.', '🎖️', 'my_sets_studied_by_others', 10],
            ['helper_25',        'Class Hero', 'A hero for your whole class. Get 25 people to study your sets.', '🦸', 'my_sets_studied_by_others', 25],
            ['helper_50',        'Inspiring', 'You inspire others to learn. Get 50 people to study your sets.', '💡', 'my_sets_studied_by_others', 50],
            ['helper_100',       'Ustaad', 'You\'ve earned the title of teacher. Get 100 people to study your sets.', '🕌', 'my_sets_studied_by_others', 100],

            // ---------------- Time of day & Friday (6) ----------------
            ['night_owl',        'Night Owl', 'The world is asleep, but your brain is wide awake. Study after 11 pm.', '🌙', 'night_sessions', 1],
            ['night_owl_10',     'Midnight Scholar', 'The stars keep you company. Study after 11 pm, 10 times.', '🌌', 'night_sessions', 10],
            ['early_bird',       'Early Bird', 'The early bird catches the flashcards! Study between 5 and 7 am.', '🐦', 'early_sessions', 1],
            ['early_bird_10',    'Fajr Achiever', 'Up for Fajr, then straight to the books. Study between 5 and 7 am, 10 times.', '🌅', 'early_sessions', 10],
            ['friday_1',         'Jumu\'ah Study', 'Make Jumu\'ah a day of learning too. Study on a Friday.', '🕋', 'friday_sessions', 1],
            ['friday_10',        'Friday Regular', 'Fridays are your study days. Study on 10 different Fridays.', '📿', 'friday_sessions', 10],

            // ---------------- Membership & specials (4) ----------------
            ['member_30',        'One Month In', 'Happy one-month birthday with us! Be a member for 30 days.', '🎂', 'account_age_days', 30],
            ['member_100',       'Hundred Days In', '100 days together, and counting. Be a member for 100 days.', '🎈', 'account_age_days', 100],
            ['member_365',       'Anniversary', 'One whole year of learning together. Happy anniversary! Be a member for 365 days.', '🎉', 'account_age_days', 365],
            ['became_pro',       'Became Pro', 'You went all in on your studies! Join {app} Plus.', '💎', 'plus_subscriptions', 1],
            ['big_set',          'Heavyweight', 'Go big or go home! Make a single set with 50 or more cards.', '🐘', 'largest_set', 50],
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