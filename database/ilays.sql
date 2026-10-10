-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Oct 10, 2026 at 08:23 PM
-- Server version: 8.4.3
-- PHP Version: 8.5.10

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `ilays`
--

-- --------------------------------------------------------

--
-- Table structure for table `achievements`
--

CREATE TABLE `achievements` (
  `id` bigint UNSIGNED NOT NULL,
  `key` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `icon` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `metric` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `goal` int UNSIGNED NOT NULL,
  `position` smallint UNSIGNED NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `achievements`
--

INSERT INTO `achievements` (`id`, `key`, `title`, `description`, `icon`, `metric`, `goal`, `position`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'first_set', 'First Set', 'Every great library starts with one book. Create your very first flashcard set!', '🗂', 'sets_created', 1, 0, 1, '2026-09-30 02:48:32', '2026-10-10 16:58:41'),
(2, 'set_collector', 'Set Collector', 'Your shelf is filling up nicely! Create 5 flashcard sets.', '📚', 'sets_created', 5, 2, 1, '2026-09-30 02:48:32', '2026-10-10 16:58:41'),
(3, 'set_builder', 'Set Builder', 'Brick by brick, set by set. Create 10 flashcard sets.', '🏗️', 'sets_created', 10, 3, 1, '2026-09-30 02:48:32', '2026-10-10 16:58:41'),
(4, 'set_master', 'Set Master', '25 sets? You\'re basically writing your own textbook. Create 25 flashcard sets.', '🎓', 'sets_created', 25, 4, 1, '2026-09-30 02:48:32', '2026-10-10 16:58:41'),
(5, 'card_starter', 'Card Starter', 'The pen is warmed up! Write 10 flashcards in any of your sets.', '✏️', 'cards_created', 10, 7, 1, '2026-09-30 02:48:32', '2026-10-10 16:58:41'),
(6, 'card_crafter', 'Card Crafter', 'Fifty cards, all handmade by you. Write 50 flashcards.', '🃏', 'cards_created', 50, 9, 1, '2026-09-30 02:48:32', '2026-10-10 16:58:41'),
(7, 'card_century', 'Century of Cards', 'Triple digits! Write 100 flashcards.', '💯', 'cards_created', 100, 10, 1, '2026-09-30 02:48:32', '2026-10-10 16:58:41'),
(8, 'card_legend', 'Card Legend', 'Even teachers would take notes from you. Write 500 flashcards.', '🏛️', 'cards_created', 500, 12, 1, '2026-09-30 02:48:32', '2026-10-10 16:58:41'),
(9, 'first_post', 'Say Hello', 'Say hi to your classmates! Share your first post with the community.', '👋', 'posts_created', 1, 15, 1, '2026-09-30 02:48:33', '2026-10-10 16:58:41'),
(10, 'regular_voice', 'Regular Voice', 'People are starting to know your name. Share 10 posts.', '🗣️', 'posts_created', 10, 17, 1, '2026-09-30 02:48:33', '2026-10-10 16:58:41'),
(11, 'community_pillar', 'Community Pillar', 'The community leans on you. Share 50 posts.', '🌟', 'posts_created', 50, 19, 1, '2026-09-30 02:48:33', '2026-10-10 16:58:41'),
(12, 'snapshot', 'Snapshot', 'Notes on paper? Snap them! Post your first photo.', '📸', 'photos_posted', 1, 21, 1, '2026-09-30 02:48:33', '2026-10-10 16:58:41'),
(13, 'first_like', 'First Like', 'Someone out there loved what you shared! Get your first like on a post.', '❤️', 'likes_received', 1, 26, 1, '2026-09-30 02:48:33', '2026-10-10 16:58:41'),
(14, 'rising_star', 'Rising Star', 'Your star is rising. Get 10 likes on your posts.', '⭐', 'likes_received', 10, 28, 1, '2026-09-30 02:48:33', '2026-10-10 16:58:41'),
(15, 'fan_favourite', 'Fan Favourite', 'You\'ve got fans now! Get 50 likes on your posts.', '🔥', 'likes_received', 50, 30, 1, '2026-09-30 02:48:33', '2026-10-10 16:58:41'),
(16, 'crowd_favourite', 'Crowd Favourite', 'The crowd goes wild! Get 100 likes on your posts.', '👑', 'likes_received', 100, 31, 1, '2026-09-30 02:48:33', '2026-10-10 16:58:41'),
(17, 'kind_heart', 'Kind Heart', 'A little love goes a long way. Like someone else\'s post for the first time.', '💙', 'likes_given', 1, 35, 1, '2026-09-30 02:48:33', '2026-10-10 16:58:41'),
(18, 'cheerleader', 'Cheerleader', 'Pom-poms ready! Give 25 likes.', '📣', 'likes_given', 25, 37, 1, '2026-09-30 02:48:33', '2026-10-10 16:58:41'),
(19, 'super_supporter', 'Super Supporter', 'Your support keeps the community going. Give 100 likes.', '🤝', 'likes_given', 100, 39, 1, '2026-09-30 02:48:33', '2026-10-10 16:58:41'),
(20, 'explorer', 'Explorer', 'You\'re mapping out new subjects. Use 5 different topics.', '🧭', 'topics_used', 5, 44, 1, '2026-09-30 02:48:33', '2026-10-10 16:58:41'),
(21, 'sets_3', 'Getting Organised', 'Three sets in and your subjects are getting tidy. Create 3 flashcard sets.', '📁', 'sets_created', 3, 1, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(22, 'sets_50', 'Librarian', 'You could open a school library with this! Create 50 flashcard sets.', '🏫', 'sets_created', 50, 5, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(23, 'sets_100', 'Set Legend', 'A whole castle of knowledge, built by you. Create 100 flashcard sets.', '🏰', 'sets_created', 100, 6, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(24, 'cards_25', 'Quick Writer', 'Your fingers are flying. Write 25 flashcards.', '📝', 'cards_created', 25, 8, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(25, 'cards_250', 'Card Factory', 'You\'re making cards like a factory. Write 250 flashcards.', '🏭', 'cards_created', 250, 11, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(26, 'cards_1000', 'Thousand Cards', 'A thousand cards. That\'s a serious brain archive! Write 1,000 flashcards.', '🗃️', 'cards_created', 1000, 13, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(27, 'cards_2500', 'Encyclopedia', 'You\'ve basically written an encyclopedia. Write 2,500 flashcards.', '📖', 'cards_created', 2500, 14, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(28, 'posts_5', 'Chatty', 'You\'ve got things to say, and we love it. Share 5 posts.', '💬', 'posts_created', 5, 16, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(29, 'posts_25', 'Storyteller', 'Every post tells a story. Share 25 posts with the community.', '📰', 'posts_created', 25, 18, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(30, 'posts_100', 'Voice of {app}', 'One of the loudest (and best) voices around. Share 100 posts.', '📢', 'posts_created', 100, 20, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(31, 'photos_5', 'Photo Notes', 'A picture is worth a thousand flashcards. Post 5 photos.', '🖼️', 'photos_posted', 5, 22, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(32, 'photos_10', 'Shutterbug', 'Click, click, click! Post 10 photos.', '📷', 'photos_posted', 10, 23, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(33, 'photos_25', 'Gallery', 'Your posts are turning into a gallery. Post 25 photos.', '🎞️', 'photos_posted', 25, 24, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(34, 'photos_50', 'Photographer', 'Pro photographer unlocked. Post 50 photos.', '🎥', 'photos_posted', 50, 25, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(35, 'likes_in_5', 'Noticed', 'People are noticing you. Get 5 likes on your posts.', '💌', 'likes_received', 5, 27, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(36, 'likes_in_25', 'Popular', 'Your posts are a hit! Get 25 likes on your posts.', '✨', 'likes_received', 25, 29, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(37, 'likes_in_250', 'Trendsetter', 'Everyone wants to post like you. Get 250 likes on your posts.', '🚀', 'likes_received', 250, 32, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(38, 'likes_in_500', 'Celebrity', 'Can we get your autograph? Get 500 likes on your posts.', '🌠', 'likes_received', 500, 33, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(39, 'likes_in_1000', 'Legendary', 'Legends are made, not born. Get 1,000 likes on your posts.', '🏆', 'likes_received', 1000, 34, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(40, 'likes_out_10', 'Encourager', 'Cheer your classmates on! Give 10 likes.', '👍', 'likes_given', 10, 36, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(41, 'likes_out_50', 'Good Friend', 'The kind of friend everyone needs. Give 50 likes.', '🫶', 'likes_given', 50, 38, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(42, 'likes_out_250', 'Big Heart', 'That heart of yours is huge. Give 250 likes.', '💖', 'likes_given', 250, 40, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(43, 'likes_out_500', 'Heart of Gold', 'Pure gold. Give 500 likes and spread the good vibes.', '💛', 'likes_given', 500, 41, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(44, 'topics_1', 'Tagged', 'Help people find your work! Add a topic like #Biology to a post or set.', '🏷️', 'topics_used', 1, 42, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(45, 'topics_3', 'Curious', 'Curiosity is a superpower. Use 3 different topics on your posts or sets.', '🔍', 'topics_used', 3, 43, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(46, 'topics_10', 'Well-Rounded', 'A bit of everything, and good at all of it. Use 10 different topics.', '🌍', 'topics_used', 10, 45, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(47, 'topics_20', 'Polymath', 'Biology today, history tomorrow, maths next. Use 20 different topics.', '🧠', 'topics_used', 20, 46, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(48, 'study_1', 'First Study', 'The first step is the hardest, and you took it! Finish your first study session.', '📖', 'study_sessions', 1, 47, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(49, 'study_5', 'Warming Up', 'Your brain is warming up nicely. Finish 5 study sessions.', '🌱', 'study_sessions', 5, 48, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(50, 'study_10', 'Study Buddy', 'Consider us your study buddy. Finish 10 study sessions.', '📘', 'study_sessions', 10, 49, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(51, 'study_25', 'Dedicated', 'Real dedication shows. Finish 25 study sessions.', '🎯', 'study_sessions', 25, 50, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(52, 'study_50', 'Hard Worker', 'Hard work beats talent when talent doesn\'t work. Finish 50 study sessions.', '💪', 'study_sessions', 50, 51, 1, '2026-09-30 03:14:09', '2026-10-10 16:58:41'),
(53, 'study_100', 'Scholar', 'A true scholar in the making. Finish 100 study sessions.', '🧑‍🎓', 'study_sessions', 100, 52, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(54, 'study_250', 'Bookworm', 'You eat books for breakfast. Finish 250 study sessions.', '🐛', 'study_sessions', 250, 53, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(55, 'study_500', 'Mastermind', 'Wise as an owl. Finish 500 study sessions.', '🦉', 'study_sessions', 500, 54, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(56, 'studied_50', 'Flash Reader', 'Flip, flip, flip! Study 50 flashcards.', '⚡', 'cards_studied', 50, 55, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(57, 'studied_100', 'Card Runner', 'You\'re racing through those cards. Study 100 flashcards.', '🏃', 'cards_studied', 100, 56, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(58, 'studied_500', 'Card Marathon', 'It\'s a marathon, not a sprint. Study 500 flashcards.', '🏅', 'cards_studied', 500, 57, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(59, 'studied_1000', 'Memory Machine', 'Your memory works like a machine. Study 1,000 flashcards.', '🤖', 'cards_studied', 1000, 58, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(60, 'studied_5000', 'Memory Palace', 'You\'ve built a whole palace in your mind. Study 5,000 flashcards.', '🏯', 'cards_studied', 5000, 59, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(61, 'studied_10000', 'Unstoppable', 'Nothing can stop you now. Study 10,000 flashcards.', '🌋', 'cards_studied', 10000, 60, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(62, 'streak_2', 'Back Again', 'You came back! Study 2 days in a row. Miss a day and your streak starts over.', '🔁', 'study_streak', 2, 61, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(63, 'streak_3', 'On a Roll', 'Three in a row, you\'re on a roll! Study 3 days in a row.', '🎲', 'study_streak', 3, 62, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(64, 'streak_7', 'Week Warrior', 'A full week without missing a day! Study 7 days in a row.', '🔥', 'study_streak', 7, 63, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(65, 'streak_14', 'Two-Week Streak', 'Two weeks strong and still burning. Study 14 days in a row.', '☄️', 'study_streak', 14, 64, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(66, 'streak_30', 'Monthly Master', 'A whole month, every single day. Study 30 days in a row.', '📅', 'study_streak', 30, 65, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(67, 'streak_60', 'Iron Will', 'Nothing can break your will. Study 60 days in a row.', '🛡️', 'study_streak', 60, 66, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(68, 'streak_100', 'Hundred Days', '100 days, zero excuses. Study 100 days in a row.', '💎', 'study_streak', 100, 67, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(69, 'streak_365', 'Year of Learning', 'A full year without missing a single day. Legendary! Study 365 days in a row.', '🌞', 'study_streak', 365, 68, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(70, 'days_5', 'Regular', 'They don\'t have to be in a row, just keep showing up. Study on 5 different days.', '🗓️', 'study_days', 5, 69, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(71, 'days_10', 'Habit Forming', 'A habit is forming! Study on 10 different days.', '🔂', 'study_days', 10, 70, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(72, 'days_30', 'Committed', 'You\'re committed, and it shows. Study on 30 different days.', '📆', 'study_days', 30, 71, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(73, 'days_50', 'Devoted', 'Devoted to learning. Study on 50 different days.', '🕯️', 'study_days', 50, 72, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(74, 'days_100', 'Lifelong Learner', 'Learning is part of your life now. Study on 100 different days.', '🌳', 'study_days', 100, 73, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(75, 'days_200', 'Evergreen', 'Like an evergreen tree, you never stop growing. Study on 200 different days.', '🌲', 'study_days', 200, 74, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(76, 'sets_studied_1', 'Opening the Book', 'Open a set and start learning. Study your first set.', '📕', 'sets_studied', 1, 75, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(77, 'sets_studied_5', 'Browser', 'Shopping around for knowledge? Study 5 different sets.', '📗', 'sets_studied', 5, 76, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(78, 'sets_studied_10', 'Explorer of Sets', 'So many sets, so much to learn. Study 10 different sets.', '📙', 'sets_studied', 10, 77, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(79, 'sets_studied_25', 'Well Read', 'Well read and proud of it. Study 25 different sets.', '📚', 'sets_studied', 25, 78, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(80, 'sets_studied_50', 'Knowledge Seeker', 'Always hungry for more. Study 50 different sets.', '🔭', 'sets_studied', 50, 79, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(81, 'borrowed_1', 'Learning Together', 'Learning is better together. Study a set someone else made.', '🤲', 'others_sets_studied', 1, 80, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(82, 'borrowed_5', 'Team Player', 'Great students learn from each other. Study 5 sets made by other people.', '👥', 'others_sets_studied', 5, 81, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(83, 'borrowed_10', 'Study Circle', 'Welcome to the study circle. Study 10 sets made by other people.', '⭕', 'others_sets_studied', 10, 82, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(84, 'borrowed_25', 'Community Learner', 'The whole community is your classroom. Study 25 sets made by other people.', '🌐', 'others_sets_studied', 25, 83, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(85, 'helper_1', 'Helpful', 'Your set helped someone learn! Get 1 person to study one of your sets.', '🙌', 'my_sets_studied_by_others', 1, 84, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(86, 'helper_5', 'Teacher', 'Teaching without a classroom. Get 5 people to study your sets.', '🧑‍🏫', 'my_sets_studied_by_others', 5, 85, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(87, 'helper_10', 'Mentor', 'Students look up to you. Get 10 people to study your sets.', '🎖️', 'my_sets_studied_by_others', 10, 86, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(88, 'helper_25', 'Class Hero', 'A hero for your whole class. Get 25 people to study your sets.', '🦸', 'my_sets_studied_by_others', 25, 87, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(89, 'helper_50', 'Inspiring', 'You inspire others to learn. Get 50 people to study your sets.', '💡', 'my_sets_studied_by_others', 50, 88, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(90, 'helper_100', 'Ustaad', 'You\'ve earned the title of teacher. Get 100 people to study your sets.', '🕌', 'my_sets_studied_by_others', 100, 89, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(91, 'night_owl', 'Night Owl', 'The world is asleep, but your brain is wide awake. Study after 11 pm.', '🌙', 'night_sessions', 1, 90, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(92, 'night_owl_10', 'Midnight Scholar', 'The stars keep you company. Study after 11 pm, 10 times.', '🌌', 'night_sessions', 10, 91, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(93, 'early_bird', 'Early Bird', 'The early bird catches the flashcards! Study between 5 and 7 am.', '🐦', 'early_sessions', 1, 92, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(94, 'early_bird_10', 'Fajr Achiever', 'Up for Fajr, then straight to the books. Study between 5 and 7 am, 10 times.', '🌅', 'early_sessions', 10, 93, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(95, 'friday_1', 'Jumu\'ah Study', 'Make Jumu\'ah a day of learning too. Study on a Friday.', '🕋', 'friday_sessions', 1, 94, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(96, 'friday_10', 'Friday Regular', 'Fridays are your study days. Study on 10 different Fridays.', '📿', 'friday_sessions', 10, 95, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(97, 'member_30', 'One Month In', 'Happy one-month birthday with us! Be a member for 30 days.', '🎂', 'account_age_days', 30, 96, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(98, 'member_100', 'Hundred Days In', '100 days together, and counting. Be a member for 100 days.', '🎈', 'account_age_days', 100, 97, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(99, 'member_365', 'Anniversary', 'One whole year of learning together. Happy anniversary! Be a member for 365 days.', '🎉', 'account_age_days', 365, 98, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41'),
(100, 'big_set', 'Heavyweight', 'Go big or go home! Make a single set with 50 or more cards.', '🐘', 'largest_set', 50, 99, 1, '2026-09-30 03:14:10', '2026-10-10 16:58:41');

-- --------------------------------------------------------

--
-- Table structure for table `action_events`
--

CREATE TABLE `action_events` (
  `id` bigint UNSIGNED NOT NULL,
  `batch_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `actionable_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `actionable_id` bigint UNSIGNED NOT NULL,
  `target_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `target_id` bigint UNSIGNED NOT NULL,
  `model_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` bigint UNSIGNED DEFAULT NULL,
  `fields` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(25) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'running',
  `exception` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `original` mediumtext COLLATE utf8mb4_unicode_ci,
  `changes` mediumtext COLLATE utf8mb4_unicode_ci
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `action_events`
--

INSERT INTO `action_events` (`id`, `batch_id`, `user_id`, `name`, `actionable_type`, `actionable_id`, `target_type`, `target_id`, `model_type`, `model_id`, `fields`, `status`, `exception`, `created_at`, `updated_at`, `original`, `changes`) VALUES
(1, 'a2d429f8-0615-4083-9284-a2ffd3d55c38', 1, 'Update', 'App\\Models\\Config', 2, 'App\\Models\\Config', 2, 'App\\Models\\Config', 2, '', 'finished', '', '2026-09-25 04:26:48', '2026-09-25 04:26:48', '{\"value\":\"{\\\"enabled\\\":false,\\\"title\\\":\\\"Under Maintenance\\\",\\\"message\\\":\\\"We are currently performing scheduled maintenance. Please try again later.\\\"}\"}', '{\"value\":\"{\\\"enabled\\\":true,\\\"title\\\":\\\"Under Maintenance\\\",\\\"message\\\":\\\"We are currently performing scheduled maintenance. Please try again later.\\\"}\"}'),
(2, 'a2d42a42-e6e6-4b63-af2a-66fb9fb418ca', 1, 'Update', 'App\\Models\\Config', 2, 'App\\Models\\Config', 2, 'App\\Models\\Config', 2, '', 'finished', '', '2026-09-25 04:27:37', '2026-09-25 04:27:37', '{\"value\":\"{\\\"enabled\\\":true,\\\"title\\\":\\\"Under Maintenance\\\",\\\"message\\\":\\\"We are currently performing scheduled maintenance. Please try again later.\\\"}\"}', '{\"value\":\"{\\\"enabled\\\":false,\\\"title\\\":\\\"Under Maintenance\\\",\\\"message\\\":\\\"We are currently performing scheduled maintenance. Please try again later.\\\"}\"}'),
(3, 'a2d42aff-55e8-405b-9144-6e1bdda16400', 1, 'Update', 'App\\Models\\Config', 2, 'App\\Models\\Config', 2, 'App\\Models\\Config', 2, '', 'finished', '', '2026-09-25 04:29:41', '2026-09-25 04:29:41', '[]', '[]'),
(4, 'a2d42b0c-6b4a-4c0b-bba3-d01f74821f33', 1, 'Update', 'App\\Models\\Config', 2, 'App\\Models\\Config', 2, 'App\\Models\\Config', 2, '', 'finished', '', '2026-09-25 04:29:50', '2026-09-25 04:29:50', '{\"value\":\"{\\\"enabled\\\":false,\\\"title\\\":\\\"Under Maintenance\\\",\\\"message\\\":\\\"We are currently performing scheduled maintenance. Please try again later.\\\"}\"}', '{\"value\":\"{\\\"enabled\\\":true,\\\"title\\\":\\\"Under Maintenance\\\",\\\"message\\\":\\\"We are currently performing scheduled maintenance. Please try again later.\\\"}\"}'),
(5, 'a2d42b1e-d861-4ac7-b0b9-ec886e94978a', 1, 'Update', 'App\\Models\\Config', 2, 'App\\Models\\Config', 2, 'App\\Models\\Config', 2, '', 'finished', '', '2026-09-25 04:30:02', '2026-09-25 04:30:02', '{\"value\":\"{\\\"enabled\\\":true,\\\"title\\\":\\\"Under Maintenance\\\",\\\"message\\\":\\\"We are currently performing scheduled maintenance. Please try again later.\\\"}\"}', '{\"value\":\"{\\\"enabled\\\":0,\\\"title\\\":\\\"Under Maintenance\\\",\\\"message\\\":\\\"We are currently performing scheduled maintenance. Please try again later.\\\"}\"}'),
(6, 'a2d42b30-8a89-46aa-9808-4fa131b93230', 1, 'Update', 'App\\Models\\Config', 2, 'App\\Models\\Config', 2, 'App\\Models\\Config', 2, '', 'finished', '', '2026-09-25 04:30:13', '2026-09-25 04:30:13', '{\"value\":\"{\\\"enabled\\\":0,\\\"title\\\":\\\"Under Maintenance\\\",\\\"message\\\":\\\"We are currently performing scheduled maintenance. Please try again later.\\\"}\"}', '{\"value\":\"{\\\"enabled\\\":1,\\\"title\\\":\\\"Under Maintenance\\\",\\\"message\\\":\\\"We are currently performing scheduled maintenance. Please try again later.\\\"}\"}'),
(7, 'a2d42b5d-245c-43ea-989f-5171bc531437', 1, 'Update', 'App\\Models\\Config', 2, 'App\\Models\\Config', 2, 'App\\Models\\Config', 2, '', 'finished', '', '2026-09-25 04:30:42', '2026-09-25 04:30:42', '{\"value\":\"{\\\"enabled\\\":1,\\\"title\\\":\\\"Under Maintenance\\\",\\\"message\\\":\\\"We are currently performing scheduled maintenance. Please try again later.\\\"}\"}', '{\"value\":\"{\\r\\n  \\\"enabled\\\": 1,\\r\\n  \\\"title\\\": \\\"Under Maintenance\\\",\\r\\n  \\\"message\\\": \\\"We are currently performing scheduled maintenance. Please try again later.\\\"\\r\\n}\"}'),
(8, 'a2d42b7f-1ea4-451c-89c9-da2d381f8bdc', 1, 'Update', 'App\\Models\\Config', 1, 'App\\Models\\Config', 1, 'App\\Models\\Config', 1, '', 'finished', '', '2026-09-25 04:31:05', '2026-09-25 04:31:05', '{\"value\":\"{\\\"minimum_version\\\":\\\"110\\\",\\\"update_title\\\":\\\"Update Required\\\",\\\"update_message\\\":\\\"A newer version of Ilays is available. Update to continue studying and quizzing.\\\"}\"}', '{\"value\":\"{\\r\\n  \\\"minimum_version\\\": \\\"110\\\",\\r\\n  \\\"update_title\\\": \\\"Update Required\\\",\\r\\n  \\\"update_message\\\": \\\"A newer version of Ilays is available. Update to continue studying and quizzing.\\\"\\r\\n}\"}'),
(9, 'a2d434f0-e8ef-46b3-a5ab-74c0127a184f', 1, 'Update', 'App\\Models\\Config', 2, 'App\\Models\\Config', 2, 'App\\Models\\Config', 2, '', 'finished', '', '2026-09-25 04:57:29', '2026-09-25 04:57:29', '{\"value\":\"{\\r\\n  \\\"enabled\\\": 1,\\r\\n  \\\"title\\\": \\\"Under Maintenance\\\",\\r\\n  \\\"message\\\": \\\"We are currently performing scheduled maintenance. Please try again later.\\\"\\r\\n}\"}', '{\"value\":\"{\\r\\n  \\\"enabled\\\": 0,\\r\\n  \\\"title\\\": \\\"Under Maintenance\\\",\\r\\n  \\\"message\\\": \\\"We are currently performing scheduled maintenance. Please try again later.\\\"\\r\\n}\"}'),
(10, 'a2d44565-134b-419e-ad0d-5dbed8ba5652', 1, 'Create', 'App\\Models\\Config', 3, 'App\\Models\\Config', 3, 'App\\Models\\Config', 3, '', 'finished', '', '2026-09-25 05:43:30', '2026-09-25 05:43:30', NULL, '{\"key\":\"primary_color\",\"value\":\"#063d9a\",\"description\":null,\"created_at\":\"2026-09-25T08:43:30.000000Z\",\"id\":3}'),
(11, 'a2d4458f-9ed7-4d5d-a274-53a480533bec', 1, 'Update', 'App\\Models\\Config', 2, 'App\\Models\\Config', 2, 'App\\Models\\Config', 2, '', 'finished', '', '2026-09-25 05:43:58', '2026-09-25 05:43:58', '{\"value\":\"{\\r\\n  \\\"enabled\\\": 0,\\r\\n  \\\"title\\\": \\\"Under Maintenance\\\",\\r\\n  \\\"message\\\": \\\"We are currently performing scheduled maintenance. Please try again later.\\\"\\r\\n}\"}', '{\"value\":\"{\\r\\n  \\\"enabled\\\": false,\\r\\n  \\\"title\\\": \\\"Under Maintenance\\\",\\r\\n  \\\"message\\\": \\\"We are currently performing scheduled maintenance. Please try again later.\\\"\\r\\n}\"}'),
(12, 'a2d44651-13b7-4f0d-b4db-12e724eee153', 1, 'Update', 'App\\Models\\Config', 3, 'App\\Models\\Config', 3, 'App\\Models\\Config', 3, '', 'finished', '', '2026-09-25 05:46:04', '2026-09-25 05:46:04', '{\"value\":\"#063d9a\"}', '{\"value\":\"#063d9b\"}'),
(13, 'a2d465e7-c2bd-4be8-8f21-8f45c35c00a0', 1, 'Delete', 'App\\Models\\Config', 3, 'App\\Models\\Config', 3, 'App\\Models\\Config', 3, '', 'finished', '', '2026-09-25 07:14:24', '2026-09-25 07:14:24', NULL, NULL),
(14, 'a2d861ca-25d6-49fb-9720-b5e48256d464', 1, 'Create', 'App\\Models\\StudySet', 1, 'App\\Models\\StudySet', 1, 'App\\Models\\StudySet', 1, '', 'finished', '', '2026-09-27 06:46:12', '2026-09-27 06:46:12', NULL, '{\"user_id\":1,\"title\":\"test\",\"description\":\"test1\",\"visible_to\":\"everyone\",\"editable_by\":\"just_me\",\"created_at\":\"2026-09-27T09:46:12.000000Z\",\"id\":1}'),
(15, 'a2d861f1-275c-4075-9650-7b9c1b2f6d40', 1, 'Create', 'App\\Models\\Flashcard', 1, 'App\\Models\\Flashcard', 1, 'App\\Models\\Flashcard', 1, '', 'finished', '', '2026-09-27 06:46:38', '2026-09-27 06:46:38', NULL, '{\"study_set_id\":1,\"term\":\"1\",\"definition\":\"one\",\"position\":0,\"created_at\":\"2026-09-27T09:46:38.000000Z\",\"id\":1}'),
(16, 'a2da205b-c69f-40eb-b12d-1476f28fc952', 1, 'Delete', 'App\\Models\\User', 7, 'App\\Models\\User', 7, 'App\\Models\\User', 7, '', 'finished', '', '2026-09-28 03:34:54', '2026-09-28 03:34:54', NULL, NULL),
(17, 'a2da6e32-184e-4831-8659-7c7c583536e1', 1, 'Create', 'App\\Models\\Post', 7, 'App\\Models\\Post', 7, 'App\\Models\\Post', 7, '', 'finished', '', '2026-09-28 07:12:33', '2026-09-28 07:12:33', NULL, '{\"user_id\":1,\"body\":\"hi anf afjkas fjksajfkjs fkjsa dfkasjkd fkjsad nf kjsdfkjasdkjfnaskd jfhkjasdfh kjsdfkjsdfsdj kfjhsad jfkasklkjfsa\",\"image_path\":\"posts\\/BYwf2dwoRXvxw5QiwG3iU5FmRHqveCeqdkdT2cFc.png\",\"visible_to\":\"everyone\",\"created_at\":\"2026-09-28T10:12:33.000000Z\",\"id\":7}'),
(18, 'a2dc5d95-29e5-454b-8584-dde05a72d4a9', 1, 'Dismiss', 'App\\Models\\Report', 1, 'App\\Models\\Report', 1, 'App\\Models\\Report', 1, 'a:0:{}', 'finished', '', '2026-09-29 06:17:45', '2026-09-29 06:17:45', NULL, NULL),
(19, 'a2dc5db9-aaaa-4cfd-a729-bfba4ee4facf', 1, 'Restore content', 'App\\Models\\Report', 1, 'App\\Models\\Report', 1, 'App\\Models\\Report', 1, 'a:0:{}', 'finished', '', '2026-09-29 06:18:09', '2026-09-29 06:18:09', NULL, NULL),
(20, 'a2dc5dd7-75de-41cc-ac8b-8e861853b714', 1, 'Remove content', 'App\\Models\\Report', 1, 'App\\Models\\Report', 1, 'App\\Models\\Report', 1, 'a:0:{}', 'finished', '', '2026-09-29 06:18:29', '2026-09-29 06:18:29', NULL, NULL),
(21, 'a2dc5ef9-093b-439e-ae49-639acca76e02', 1, 'Restore content', 'App\\Models\\Report', 2, 'App\\Models\\Report', 2, 'App\\Models\\Report', 2, 'a:0:{}', 'finished', '', '2026-09-29 06:21:38', '2026-09-29 06:21:38', NULL, NULL),
(22, 'a2dc5f0c-202c-4f70-974d-baf7bf653da6', 1, 'Remove content', 'App\\Models\\Report', 2, 'App\\Models\\Report', 2, 'App\\Models\\Report', 2, 'a:0:{}', 'finished', '', '2026-09-29 06:21:51', '2026-09-29 06:21:51', NULL, NULL),
(23, 'a2dc5f16-4787-46e7-a29b-be5322eb075c', 1, 'Remove content', 'App\\Models\\Report', 2, 'App\\Models\\Report', 2, 'App\\Models\\Report', 2, 'a:0:{}', 'finished', '', '2026-09-29 06:21:58', '2026-09-29 06:21:58', NULL, NULL),
(24, 'a2dc5f25-505f-4d25-aada-0c46f7b53234', 1, 'Restore content', 'App\\Models\\Report', 2, 'App\\Models\\Report', 2, 'App\\Models\\Report', 2, 'a:0:{}', 'finished', '', '2026-09-29 06:22:07', '2026-09-29 06:22:07', NULL, NULL),
(25, 'a2dc6109-fa3b-4c42-93a2-65a4e3992b46', 1, 'Remove content', 'App\\Models\\Report', 2, 'App\\Models\\Report', 2, 'App\\Models\\Report', 2, 'a:0:{}', 'finished', '', '2026-09-29 06:27:25', '2026-09-29 06:27:25', NULL, NULL),
(26, 'a2dc6300-31a6-4436-a3db-40e3a6029211', 1, 'Remove content', 'App\\Models\\Report', 2, 'App\\Models\\Report', 2, 'App\\Models\\Report', 2, 'a:0:{}', 'finished', '', '2026-09-29 06:32:54', '2026-09-29 06:32:54', NULL, NULL),
(27, 'a2dc632c-529a-4ecd-8bd1-952d0deacf9e', 1, 'Remove content', 'App\\Models\\Report', 3, 'App\\Models\\Report', 3, 'App\\Models\\Report', 3, 'a:0:{}', 'finished', '', '2026-09-29 06:33:23', '2026-09-29 06:33:23', NULL, NULL),
(28, 'a2dc6337-fb1c-4a39-a2b6-1dcda32e629a', 1, 'Dismiss', 'App\\Models\\Report', 3, 'App\\Models\\Report', 3, 'App\\Models\\Report', 3, 'a:0:{}', 'finished', '', '2026-09-29 06:33:31', '2026-09-29 06:33:31', NULL, NULL),
(29, 'a2dc6345-512e-448e-9e80-2fef5b6acec2', 1, 'Remove content', 'App\\Models\\Report', 3, 'App\\Models\\Report', 3, 'App\\Models\\Report', 3, 'a:0:{}', 'finished', '', '2026-09-29 06:33:39', '2026-09-29 06:33:39', NULL, NULL),
(30, 'a2dc63d9-1708-496c-b32f-f26c5f26ea6e', 1, 'Restore content', 'App\\Models\\Report', 3, 'App\\Models\\Report', 3, 'App\\Models\\Report', 3, 'a:0:{}', 'finished', '', '2026-09-29 06:35:16', '2026-09-29 06:35:16', NULL, NULL),
(31, 'a2dc6da1-13f4-4953-b41d-6e5abc9b33f9', 1, 'Delete', 'App\\Models\\Report', 4, 'App\\Models\\Report', 4, 'App\\Models\\Report', 4, '', 'finished', '', '2026-09-29 07:02:37', '2026-09-29 07:02:37', NULL, NULL),
(32, 'a2dc6db0-02d3-4962-a97a-3e72b51dd9b1', 1, 'Update', 'App\\Models\\Config', 4, 'App\\Models\\Config', 4, 'App\\Models\\Config', 4, '', 'finished', '', '2026-09-29 07:02:47', '2026-09-29 07:02:47', '{\"value\":\"3\"}', '{\"value\":\"1\"}'),
(33, 'a2dc6dd3-59b8-4d0a-8047-0835a0f190f8', 1, 'Delete', 'App\\Models\\Report', 5, 'App\\Models\\Report', 5, 'App\\Models\\Report', 5, '', 'finished', '', '2026-09-29 07:03:10', '2026-09-29 07:03:10', NULL, NULL),
(34, 'a2dc70a5-2fc6-4c10-801c-c40a74f6cf57', 1, 'Dismiss', 'App\\Models\\Report', 6, 'App\\Models\\Report', 6, 'App\\Models\\Report', 6, 'a:0:{}', 'finished', '', '2026-09-29 07:11:03', '2026-09-29 07:11:03', NULL, NULL),
(35, 'a2dc715e-2081-4e28-87be-edc30a9a9496', 1, 'Dismiss', 'App\\Models\\Report', 7, 'App\\Models\\Report', 7, 'App\\Models\\Report', 7, 'a:0:{}', 'finished', '', '2026-09-29 07:13:04', '2026-09-29 07:13:05', NULL, NULL),
(36, 'a2dc739a-0bc8-4a07-b1e1-187f5be10baf', 1, 'Update', 'App\\Models\\Config', 4, 'App\\Models\\Config', 4, 'App\\Models\\Config', 4, '', 'finished', '', '2026-09-29 07:19:19', '2026-09-29 07:19:19', '{\"value\":\"1\"}', '{\"value\":\"2\"}'),
(37, 'a2e4ea94-9d4c-453b-a89e-e68ac2892eb0', 1, 'Update', 'App\\Models\\Flashcard', 202, 'App\\Models\\Flashcard', 202, 'App\\Models\\Flashcard', 202, '', 'finished', '', '2026-10-03 12:18:38', '2026-10-03 12:18:38', '{\"definition\":\"Able to recover quickly\"}', '{\"definition\":\"Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly, Able to recover quickly,\"}'),
(38, 'a2e64b85-1ca3-4264-9932-9dc8d3c894d5', 1, 'Create', 'App\\Models\\SponsoredAd', 1, 'App\\Models\\SponsoredAd', 1, 'App\\Models\\SponsoredAd', 1, '', 'finished', '', '2026-10-04 04:45:31', '2026-10-04 04:45:31', NULL, '{\"logo\":\"ads\\/logos\\/teCM9cupAk9b3RQEed8NE4WoxQvhFfDct2tg4sJx.png\",\"advertiser\":\"Salaam Banki\",\"title\":\"Soo dhawaada\",\"body\":\"Waa tijaabo cusub iyo banki cusub, Waa tijaabo cusub iyo banki cusub, Waa tijaabo cusub iyo banki cusub, Waa tijaabo cusub iyo banki cusub, Waa tijaabo cusub iyo banki cusub, Waa tijaabo cusub iyo banki cusub, Waa tijaabo cusub iyo banki cusub,\",\"image\":\"ads\\/images\\/CN27LalOfMsMCFKNczJnuvSQNVLpLDRzznQWuDAP.jpg\",\"cta_label\":\"Taabo\",\"url\":\"https:\\/\\/kulmiss.com\",\"active\":true,\"priority\":0,\"starts_at\":null,\"ends_at\":null,\"created_at\":\"2026-10-04T07:45:31.000000Z\",\"id\":1}'),
(39, 'a2e6998f-d821-47e5-a3bd-fd94361a8233', 1, 'Create', 'App\\Models\\SponsoredAd', 2, 'App\\Models\\SponsoredAd', 2, 'App\\Models\\SponsoredAd', 2, '', 'finished', '', '2026-10-04 08:23:45', '2026-10-04 08:23:45', NULL, '{\"advertiser\":\"Africa Banki\",\"title\":\"Soo dhawaada\",\"body\":\"Waa tijaabo cusub iyo banki cusub, Waa tijaabo cusub iyo banki cusub, Waa tijaabo cusub iyo banki cusub, Waa tijaabo cusub iyo banki cusub, Waa tijaabo cusub iyo banki cusub, Waa tijaabo cusub iyo banki cusub, Waa tijaabo cusub iyo banki cusub,\",\"cta_label\":\"Taabo\",\"url\":\"https:\\/\\/kulmiss.com\",\"active\":true,\"priority\":0,\"starts_at\":null,\"ends_at\":null,\"created_at\":\"2026-10-04T11:23:45.000000Z\",\"id\":2}'),
(40, 'a2e81d8f-7d20-4048-ba7c-093cfca1b077', 1, 'Create', 'App\\Models\\Subscription', 1, 'App\\Models\\Subscription', 1, 'App\\Models\\Subscription', 1, '', 'finished', '', '2026-10-05 02:28:40', '2026-10-05 02:28:40', NULL, '{\"user_id\":8,\"plan_id\":2,\"is_trial\":false,\"starts_at\":\"2026-10-05T05:28:40.000000Z\",\"ends_at\":\"2027-10-05T05:28:40.000000Z\",\"created_at\":\"2026-10-05T05:28:40.000000Z\",\"id\":1}'),
(41, 'a2e824df-c647-41dd-93e5-53600e7dfd58', 1, 'Update', 'App\\Models\\Subscription', 1, 'App\\Models\\Subscription', 1, 'App\\Models\\Subscription', 1, '', 'finished', '', '2026-10-05 02:49:07', '2026-10-05 02:49:07', '{\"ends_at\":\"2027-10-05T05:28:40.000000Z\"}', '{\"ends_at\":\"2025-10-05T05:28:40.000000Z\"}'),
(42, 'a2e825c0-cb11-4dd3-ad93-d3eaa56f1942', 1, 'Update', 'App\\Models\\Subscription', 1, 'App\\Models\\Subscription', 1, 'App\\Models\\Subscription', 1, '', 'finished', '', '2026-10-05 02:51:35', '2026-10-05 02:51:35', '{\"ends_at\":\"2025-10-05T05:28:40.000000Z\"}', '{\"ends_at\":\"2028-10-05T05:28:40.000000Z\"}'),
(43, 'a2e82626-b4c7-46a8-8e6f-ccc2d9b58180', 1, 'Update', 'App\\Models\\Subscription', 1, 'App\\Models\\Subscription', 1, 'App\\Models\\Subscription', 1, '', 'finished', '', '2026-10-05 02:52:41', '2026-10-05 02:52:41', '{\"ends_at\":\"2028-10-05T05:28:40.000000Z\"}', '{\"ends_at\":\"2025-10-05T05:28:40.000000Z\"}'),
(44, 'a2e826a9-e38a-46bf-955a-305ecc390697', 1, 'Update', 'App\\Models\\Subscription', 1, 'App\\Models\\Subscription', 1, 'App\\Models\\Subscription', 1, '', 'finished', '', '2026-10-05 02:54:07', '2026-10-05 02:54:07', '{\"ends_at\":\"2025-10-05T05:28:40.000000Z\"}', '{\"ends_at\":\"2028-10-05T05:28:40.000000Z\"}'),
(45, 'a2e828d3-76e8-4820-b146-17a80aeca1fe', 1, 'Update', 'App\\Models\\Subscription', 1, 'App\\Models\\Subscription', 1, 'App\\Models\\Subscription', 1, '', 'finished', '', '2026-10-05 03:00:10', '2026-10-05 03:00:10', '{\"ends_at\":\"2028-10-05T05:28:40.000000Z\"}', '{\"ends_at\":\"2025-10-05T05:28:40.000000Z\"}'),
(46, 'a2ea4a23-7fe2-4b24-91ba-995d367fbf6f', 1, 'Reset onboarding', 'App\\Models\\User', 8, 'App\\Models\\User', 8, 'App\\Models\\User', 8, 'a:0:{}', 'finished', '', '2026-10-06 04:24:58', '2026-10-06 04:24:58', NULL, NULL),
(47, 'a2ea4c82-bd7f-410c-ae3e-7a9c92190651', 1, 'Delete', 'App\\Models\\User', 8, 'App\\Models\\User', 8, 'App\\Models\\User', 8, '', 'finished', '', '2026-10-06 04:31:36', '2026-10-06 04:31:36', NULL, NULL),
(48, 'a2eaa049-516e-4b40-8578-7e2d0712b436', 1, 'Set status', 'App\\Models\\SupportReport', 1, 'App\\Models\\SupportReport', 1, 'App\\Models\\SupportReport', 1, 'a:1:{s:6:\"status\";s:8:\"resolved\";}', 'finished', '', '2026-10-06 08:25:52', '2026-10-06 08:25:52', NULL, NULL),
(49, 'a2f257c3-5b2d-4091-99b7-34207ce9567c', 1, 'Send test achievement push', 'App\\Models\\User', 314, 'App\\Models\\User', 314, 'App\\Models\\User', 314, 'a:2:{s:14:\"achievement_id\";s:1:\"8\";s:6:\"in_app\";b:1;}', 'finished', '', '2026-10-10 04:29:42', '2026-10-10 04:29:47', NULL, NULL),
(50, 'a2f25821-482e-4c1f-9ba5-b64108cc5563', 1, 'Send test achievement push', 'App\\Models\\User', 314, 'App\\Models\\User', 314, 'App\\Models\\User', 314, 'a:2:{s:14:\"achievement_id\";s:2:\"68\";s:6:\"in_app\";b:1;}', 'finished', '', '2026-10-10 04:30:43', '2026-10-10 04:30:43', NULL, NULL),
(51, 'a2f25862-b641-4468-917d-5cea1ada0803', 1, 'Send test achievement push', 'App\\Models\\User', 314, 'App\\Models\\User', 314, 'App\\Models\\User', 314, 'a:2:{s:14:\"achievement_id\";s:2:\"68\";s:6:\"in_app\";b:1;}', 'finished', '', '2026-10-10 04:31:26', '2026-10-10 04:31:26', NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cache`
--

INSERT INTO `cache` (`key`, `value`, `expiration`) VALUES
('ilays_cache_config:global:daily_reminder_time', 's:5:\"19:00\";', 1791667374);

-- --------------------------------------------------------

--
-- Table structure for table `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `collections`
--

CREATE TABLE `collections` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `configs`
--

CREATE TABLE `configs` (
  `id` bigint UNSIGNED NOT NULL,
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` text COLLATE utf8mb4_unicode_ci,
  `description` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `configs`
--

INSERT INTO `configs` (`id`, `key`, `value`, `description`, `created_at`, `updated_at`) VALUES
(1, 'app_update', '{\r\n  \"minimum_version\": \"110\",\r\n  \"update_title\": \"Update Required\",\r\n  \"update_message\": \"A newer version of Ilays is available. Update to continue studying and quizzing.\"\r\n}', 'Global minimum app version settings', '2026-09-25 03:31:35', '2026-09-25 04:31:05'),
(2, 'maintenance', '{\r\n  \"enabled\": false,\r\n  \"title\": \"Under Maintenance\",\r\n  \"message\": \"We are currently performing scheduled maintenance. Please try again later.\"\r\n}', 'Global maintenance mode settings', '2026-09-25 04:24:24', '2026-09-25 05:43:58'),
(4, 'report_auto_hide_threshold', '2', NULL, '2026-09-29 06:59:22', '2026-09-29 07:19:19'),
(5, 'post_max_images', '4', 'Maximum photos per post.', '2026-09-29 07:25:37', '2026-09-29 07:25:37'),
(6, 'post_max_topics', '3', 'Maximum topic tags per post.', '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(7, 'topic_max_length', '30', 'Maximum characters in a topic name.', '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(8, 'posts_enabled', '1', 'Show posts in the app: 1 = on, 0 = off (hides the feed posts, Post button, Posts tabs and search results).', '2026-10-10 02:47:10', '2026-10-10 02:47:10'),
(9, 'sets_enabled', '1', 'Show flashcard sets in the app: 1 = on, 0 = off (hides sets in the feed, home games and rows, library, profiles, search and the create button).', '2026-10-10 02:51:16', '2026-10-10 02:51:16'),
(10, 'app_name', 'Ilays', 'The app\'s name, shown on web pages, share previews, notifications and in the app. Change it here to rename everywhere.', '2026-10-10 16:58:39', '2026-10-10 16:58:39'),
(11, 'daily_reminders_enabled', '1', 'Daily study reminder (push + in-app) for people who have not opened the app today: 1 = on, 0 = off.', '2026-10-10 17:11:08', '2026-10-10 17:11:08'),
(12, 'daily_reminder_time', '19:00', 'When the daily reminder goes out, Somalia time (HH:MM, 24h).', '2026-10-10 17:11:08', '2026-10-10 17:11:08');

-- --------------------------------------------------------

--
-- Table structure for table `device_tokens`
--

CREATE TABLE `device_tokens` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `token` varchar(512) COLLATE utf8mb4_unicode_ci NOT NULL,
  `platform` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'android',
  `last_seen_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `device_tokens`
--

INSERT INTO `device_tokens` (`id`, `user_id`, `token`, `platform`, `last_seen_at`, `created_at`, `updated_at`) VALUES
(2, 243, 'dNsAiB4uQcK_tjIaRaAd9c:APA91bGm7OqUW7KXquSnJadebeX_8aQdGjacia8WKGWfdWkdSOCsq4MMA3Dve6sdG1eEl_Z2cqOIEbw2tiAlP_c2wplBM7oi3M6kmGywm7PCUpuZ28u_pms', 'android', '2026-10-04 05:06:14', '2026-09-30 02:00:01', '2026-10-04 05:06:14'),
(6, 243, 'cwtXkBRHQbu6iRvOfuFHrK:APA91bFoFfQ7NZaUO2Aitiw4RxLkiZIneBU1ikI2SzY-Mp-Ydm_qrv5amZmih8L58MDGcuyQr-f5W61_i320BcokfaqKmfRQUuLyhn5deScm9sWdNpqP46I', 'android', '2026-10-07 07:02:11', '2026-10-07 07:02:11', '2026-10-07 07:02:11');

-- --------------------------------------------------------

--
-- Table structure for table `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint UNSIGNED NOT NULL,
  `uuid` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `flashcards`
--

CREATE TABLE `flashcards` (
  `id` bigint UNSIGNED NOT NULL,
  `study_set_id` bigint UNSIGNED NOT NULL,
  `term` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `definition` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `image_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `position` int UNSIGNED NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `flashcards`
--

INSERT INTO `flashcards` (`id`, `study_set_id`, `term`, `definition`, `image_path`, `position`, `created_at`, `updated_at`) VALUES
(1, 1, 'Nucleus', 'Controls the cell and contains DNA', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(2, 1, 'Mitochondria', 'Releases energy through respiration', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(3, 1, 'Ribosome', 'Makes proteins', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(4, 1, 'Cell membrane', 'Controls what enters and leaves the cell', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(5, 1, 'Chloroplast', 'Site of photosynthesis in plant cells', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(6, 1, 'Cell wall', 'Made of cellulose; supports plant cells', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(7, 1, 'Vacuole', 'Stores cell sap in plant cells', NULL, 6, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(8, 2, 'H', 'Hydrogen', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(9, 2, 'He', 'Helium', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(10, 2, 'Li', 'Lithium', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(11, 2, 'C', 'Carbon', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(12, 2, 'N', 'Nitrogen', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(13, 2, 'O', 'Oxygen', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(14, 2, 'Na', 'Sodium', NULL, 6, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(15, 2, 'Mg', 'Magnesium', NULL, 7, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(16, 2, 'Cl', 'Chlorine', NULL, 8, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(17, 2, 'Ca', 'Calcium', NULL, 9, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(18, 2, 'K', 'Potassium', NULL, 10, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(19, 2, 'S', 'Sulfur', NULL, 11, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(20, 3, 'Speed', 'Distance ÷ time', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(21, 3, 'Force', 'Mass × acceleration', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(22, 3, 'Density', 'Mass ÷ volume', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(23, 3, 'Work done', 'Force × distance', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(24, 3, 'Power', 'Work ÷ time', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(25, 3, 'Ohm\'s law', 'V = I × R', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(26, 3, 'Pressure', 'Force ÷ area', NULL, 6, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(27, 3, 'Kinetic energy', '½ × m × v²', NULL, 7, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(28, 4, '1 July 1960', 'Independence and union of the north and south', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(29, 4, '26 June 1960', 'British Somaliland gains independence', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(30, 4, '1972', 'Somali script officially adopted (Latin alphabet)', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(31, 4, 'Mogadishu', 'Capital city of Somalia', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(32, 4, 'Aden Abdulle Osman', 'First President of Somalia', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(33, 4, 'Somali Youth League', 'Leading independence movement, founded 1943', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(34, 5, 'Abundant', 'Existing in large quantities', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(35, 5, 'Reluctant', 'Unwilling and hesitant', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(36, 5, 'Diligent', 'Hard-working and careful', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(37, 5, 'Ambiguous', 'Having more than one meaning', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(38, 5, 'Resilient', 'Able to recover quickly', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(39, 5, 'Meticulous', 'Showing great attention to detail', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(40, 5, 'Candid', 'Truthful and straightforward', NULL, 6, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(41, 5, 'Inevitable', 'Certain to happen', NULL, 7, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(42, 6, 'Climate', 'Average weather over a long period', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(43, 6, 'Humidity', 'Amount of water vapour in the air', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(44, 6, 'Monsoon', 'Seasonal wind bringing heavy rain', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(45, 6, 'Drought', 'Long period with little or no rain', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(46, 6, 'Isotherm', 'Line joining places of equal temperature', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(47, 6, 'Precipitation', 'Rain, snow, sleet or hail', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(48, 7, 'a² − b²', '(a + b)(a − b)', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(49, 7, '(a + b)²', 'a² + 2ab + b²', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(50, 7, 'aᵐ × aⁿ', 'aᵐ⁺ⁿ', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(51, 7, 'aᵐ ÷ aⁿ', 'aᵐ⁻ⁿ', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(52, 7, 'a⁰', '1', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(53, 7, 'Quadratic formula', 'x = (−b ± √(b² − 4ac)) / 2a', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(54, 8, 'Heart', 'Pumps blood around the body', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(55, 8, 'Lungs', 'Site of gas exchange', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(56, 8, 'Kidneys', 'Filter blood and make urine', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(57, 8, 'Liver', 'Breaks down toxins and makes bile', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(58, 8, 'Small intestine', 'Absorbs digested food', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(59, 8, 'Brain', 'Controls the nervous system', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(60, 9, 'Shahada', 'Declaration of faith', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(61, 9, 'Salah', 'Five daily prayers', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(62, 9, 'Zakat', 'Giving to those in need', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(63, 9, 'Sawm', 'Fasting in Ramadan', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(64, 9, 'Hajj', 'Pilgrimage to Makkah', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(65, 10, 'Acid', 'pH below 7; turns blue litmus red', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(66, 10, 'Base', 'pH above 7; turns red litmus blue', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(67, 10, 'Neutralisation', 'Acid + base → salt + water', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(68, 10, 'Indicator', 'Substance that changes colour with pH', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(69, 10, 'Hydrochloric acid', 'HCl', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(70, 10, 'Sodium hydroxide', 'NaOH', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(71, 11, 'Profit', 'Revenue minus costs', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(72, 11, 'Capital', 'Money used to start a business', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(73, 11, 'Invoice', 'Bill sent to a customer', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(74, 11, 'Wholesaler', 'Buys in bulk and sells to retailers', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(75, 11, 'Inflation', 'General rise in prices over time', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(76, 11, 'Budget', 'Plan of income and spending', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(77, 12, 'Reflection', 'Light bouncing off a surface', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(78, 12, 'Refraction', 'Bending of light between materials', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(79, 12, 'Focal length', 'Distance from lens to focal point', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(80, 12, 'Convex lens', 'Converges light rays', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(81, 12, 'Concave lens', 'Diverges light rays', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(82, 12, 'Speed of light', '3 × 10⁸ m/s', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(83, 13, 'Marhaban', 'Hello', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(84, 13, 'Shukran', 'Thank you', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(85, 13, 'Kitab', 'Book', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(86, 13, 'Madrasa', 'School', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(87, 13, 'Qalam', 'Pen', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(88, 13, 'Ma\'a salama', 'Goodbye', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(89, 14, 'CPU', 'Processes instructions; the brain of the computer', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(90, 14, 'RAM', 'Temporary memory used while running programs', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(91, 14, 'Operating system', 'Software that manages the computer', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(92, 14, 'Input device', 'Keyboard, mouse, scanner', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(93, 14, 'Output device', 'Monitor, printer, speakers', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(94, 14, 'Hard drive', 'Permanent storage for files', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(95, 15, 'Photosynthesis', 'Plants make glucose using light', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(96, 15, 'Chlorophyll', 'Green pigment that absorbs light', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(97, 15, 'Word equation', 'Carbon dioxide + water → glucose + oxygen', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(98, 15, 'Stomata', 'Pores in leaves for gas exchange', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(99, 15, 'Limiting factor', 'Light, CO₂ or temperature', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(100, 16, 'Newton\'s 1st law', 'An object stays at rest or moves steadily unless a force acts', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(101, 16, 'Newton\'s 2nd law', 'F = m × a', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(102, 16, 'Newton\'s 3rd law', 'Every action has an equal and opposite reaction', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(103, 16, 'Velocity', 'Speed in a given direction', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(104, 16, 'Acceleration', 'Change in velocity ÷ time', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(105, 16, 'Friction', 'Force that opposes motion', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(106, 17, 'Area of a circle', 'πr²', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(107, 17, 'Circumference', '2πr', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(108, 17, 'Area of a triangle', '½ × base × height', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(109, 17, 'Angles in a triangle', 'Add up to 180°', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(110, 17, 'Pythagoras', 'a² + b² = c²', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(111, 17, 'Right angle', 'Exactly 90°', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(112, 18, 'Nairobi', 'Capital of Kenya', 'flashcards/demo/card_112.jpg', 0, '2026-10-10 17:17:09', '2026-10-10 17:17:36'),
(113, 18, 'Addis Ababa', 'Capital of Ethiopia', 'flashcards/demo/card_113.jpg', 1, '2026-10-10 17:17:09', '2026-10-10 17:17:37'),
(114, 18, 'Djibouti', 'Capital of Djibouti', 'flashcards/demo/card_114.jpg', 2, '2026-10-10 17:17:09', '2026-10-10 17:17:38'),
(115, 18, 'Nile', 'Longest river in Africa', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(116, 18, 'Sahara', 'Largest hot desert in the world', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(117, 18, 'Kilimanjaro', 'Highest mountain in Africa', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(118, 19, 'Magac', 'Noun', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(119, 19, 'Fal', 'Verb', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(120, 19, 'Tilmaame', 'Adjective', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(121, 19, 'Magac-u-yaal', 'Pronoun', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(122, 19, 'Weer', 'Sentence', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(123, 20, 'Current', 'Flow of charge, measured in amps', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(124, 20, 'Voltage', 'Potential difference, measured in volts', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(125, 20, 'Resistance', 'Opposition to current, measured in ohms', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(126, 20, 'Series circuit', 'One path for current', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(127, 20, 'Parallel circuit', 'More than one path for current', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(128, 20, 'Fuse', 'Melts to protect a circuit', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(129, 21, 'DNA', 'Molecule that carries genetic information', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(130, 21, 'Gene', 'Section of DNA coding for a protein', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(131, 21, 'Allele', 'Different version of a gene', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(132, 21, 'Dominant', 'Allele expressed with one copy', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(133, 21, 'Recessive', 'Allele expressed only with two copies', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(134, 21, 'Chromosome', 'Long coiled strand of DNA', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(135, 22, 'Mean', 'Sum of values ÷ number of values', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(136, 22, 'Median', 'Middle value when ordered', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(137, 22, 'Mode', 'Most common value', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(138, 22, 'Range', 'Largest minus smallest value', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(139, 22, 'Probability', 'Chance of an event, from 0 to 1', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(140, 23, '1939', 'War begins in Europe', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(141, 23, '1945', 'War ends', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(142, 23, 'Allies', 'UK, USA, USSR and others', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(143, 23, 'Axis', 'Germany, Italy and Japan', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(144, 23, 'United Nations', 'Founded in 1945 to keep peace', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(145, 24, 'Ionic bond', 'Transfer of electrons between atoms', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(146, 24, 'Covalent bond', 'Sharing of electrons', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(147, 24, 'Metallic bond', 'Sea of delocalised electrons', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(148, 24, 'Ion', 'Atom that has gained or lost electrons', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(149, 24, 'Molecule', 'Two or more atoms bonded together', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(150, 25, 'Ecosystem', 'Living things and their environment', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(151, 25, 'Producer', 'Makes its own food, e.g. plants', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(152, 25, 'Consumer', 'Eats other organisms', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(153, 25, 'Decomposer', 'Breaks down dead material', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(154, 25, 'Food chain', 'Shows who eats whom', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(155, 25, 'Habitat', 'Where an organism lives', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(156, 26, 'Asset', 'Something the business owns', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(157, 26, 'Liability', 'Something the business owes', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(158, 26, 'Debit', 'Left side of an account', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(159, 26, 'Credit', 'Right side of an account', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(160, 26, 'Balance sheet', 'Shows assets, liabilities and capital', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(161, 27, 'Noun', 'Name of a person, place or thing', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(162, 27, 'Verb', 'Action or state word', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(163, 27, 'Adverb', 'Describes a verb', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(164, 27, 'Preposition', 'Shows position, e.g. on, under', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(165, 27, 'Past perfect', 'had + past participle', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(166, 27, 'Conjunction', 'Joins clauses, e.g. and, but', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(167, 28, 'Year of the Elephant', 'Year of the Prophet’s ﷺ birth', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(168, 28, 'Hijrah', 'Migration from Makkah to Madinah', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(169, 28, 'Badr', 'First major battle, 2 AH', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(170, 28, 'Treaty of Hudaybiyyah', 'Peace treaty with Quraysh, 6 AH', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(171, 28, 'Conquest of Makkah', '8 AH', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(172, 29, 'Vacuole', 'Stores cell sap in plant cells', 'flashcards/demo/card_172.jpg', 0, '2026-10-10 17:17:09', '2026-10-10 17:17:28'),
(173, 29, 'Mitochondria', 'Releases energy through respiration', 'flashcards/demo/card_173.jpg', 1, '2026-10-10 17:17:09', '2026-10-10 17:17:30'),
(174, 29, 'Cell membrane', 'Controls what enters and leaves the cell', 'flashcards/demo/card_174.jpg', 2, '2026-10-10 17:17:09', '2026-10-10 17:17:31'),
(175, 29, 'Nucleus', 'Controls the cell and contains DNA', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(176, 29, 'Ribosome', 'Makes proteins', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(177, 30, 'Li', 'Lithium', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(178, 30, 'Cl', 'Chlorine', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(179, 30, 'K', 'Potassium', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(180, 30, 'Na', 'Sodium', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(181, 30, 'Ca', 'Calcium', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(182, 30, 'H', 'Hydrogen', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(183, 30, 'He', 'Helium', NULL, 6, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(184, 30, 'C', 'Carbon', NULL, 7, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(185, 30, 'Mg', 'Magnesium', NULL, 8, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(186, 30, 'S', 'Sulfur', NULL, 9, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(187, 31, 'Pressure', 'Force ÷ area', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(188, 31, 'Power', 'Work ÷ time', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(189, 31, 'Ohm\'s law', 'V = I × R', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(190, 31, 'Kinetic energy', '½ × m × v²', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(191, 31, 'Speed', 'Distance ÷ time', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(192, 31, 'Density', 'Mass ÷ volume', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(193, 32, 'Somali Youth League', 'Leading independence movement, founded 1943', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(194, 32, 'Aden Abdulle Osman', 'First President of Somalia', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(195, 32, '1 July 1960', 'Independence and union of the north and south', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(196, 32, '1972', 'Somali script officially adopted (Latin alphabet)', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(197, 33, 'Inevitable', 'Certain to happen', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(198, 33, 'Resilient', 'Able to recover quickly', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(199, 33, 'Ambiguous', 'Having more than one meaning', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(200, 33, 'Diligent', 'Hard-working and careful', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(201, 33, 'Abundant', 'Existing in large quantities', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(202, 33, 'Meticulous', 'Showing great attention to detail', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(203, 34, 'Humidity', 'Amount of water vapour in the air', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(204, 34, 'Drought', 'Long period with little or no rain', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(205, 34, 'Precipitation', 'Rain, snow, sleet or hail', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(206, 34, 'Monsoon', 'Seasonal wind bringing heavy rain', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(207, 35, '(a + b)²', 'a² + 2ab + b²', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(208, 35, 'a² − b²', '(a + b)(a − b)', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(209, 35, 'aᵐ × aⁿ', 'aᵐ⁺ⁿ', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(210, 35, 'aᵐ ÷ aⁿ', 'aᵐ⁻ⁿ', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(211, 36, 'Kidneys', 'Filter blood and make urine', 'flashcards/demo/card_211.jpg', 0, '2026-10-10 17:17:09', '2026-10-10 17:17:23'),
(212, 36, 'Small intestine', 'Absorbs digested food', 'flashcards/demo/card_212.jpg', 1, '2026-10-10 17:17:09', '2026-10-10 17:17:25'),
(213, 36, 'Liver', 'Breaks down toxins and makes bile', 'flashcards/demo/card_213.jpg', 2, '2026-10-10 17:17:09', '2026-10-10 17:17:27'),
(214, 36, 'Lungs', 'Site of gas exchange', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(215, 37, 'Salah', 'Five daily prayers', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(216, 37, 'Sawm', 'Fasting in Ramadan', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(217, 37, 'Zakat', 'Giving to those in need', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(218, 37, 'Shahada', 'Declaration of faith', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(219, 38, 'Neutralisation', 'Acid + base → salt + water', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(220, 38, 'Base', 'pH above 7; turns red litmus blue', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(221, 38, 'Sodium hydroxide', 'NaOH', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(222, 38, 'Indicator', 'Substance that changes colour with pH', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(223, 39, 'Capital', 'Money used to start a business', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(224, 39, 'Wholesaler', 'Buys in bulk and sells to retailers', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(225, 39, 'Profit', 'Revenue minus costs', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(226, 39, 'Invoice', 'Bill sent to a customer', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(227, 40, 'Focal length', 'Distance from lens to focal point', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(228, 40, 'Concave lens', 'Diverges light rays', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(229, 40, 'Speed of light', '3 × 10⁸ m/s', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(230, 40, 'Refraction', 'Bending of light between materials', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(231, 41, 'Kitab', 'Book', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(232, 41, 'Madrasa', 'School', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(233, 41, 'Qalam', 'Pen', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(234, 41, 'Shukran', 'Thank you', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(235, 42, 'Input device', 'Keyboard, mouse, scanner', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(236, 42, 'Hard drive', 'Permanent storage for files', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(237, 42, 'CPU', 'Processes instructions; the brain of the computer', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(238, 42, 'Operating system', 'Software that manages the computer', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(239, 43, 'Chlorophyll', 'Green pigment that absorbs light', 'flashcards/demo/card_239.jpg', 0, '2026-10-10 17:17:09', '2026-10-10 17:17:12'),
(240, 43, 'Stomata', 'Pores in leaves for gas exchange', 'flashcards/demo/card_240.jpg', 1, '2026-10-10 17:17:09', '2026-10-10 17:17:14'),
(241, 43, 'Limiting factor', 'Light, CO₂ or temperature', 'flashcards/demo/card_241.jpg', 2, '2026-10-10 17:17:09', '2026-10-10 17:17:16'),
(242, 43, 'Word equation', 'Carbon dioxide + water → glucose + oxygen', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(243, 44, 'Velocity', 'Speed in a given direction', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(244, 44, 'Friction', 'Force that opposes motion', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(245, 44, 'Acceleration', 'Change in velocity ÷ time', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(246, 44, 'Newton\'s 2nd law', 'F = m × a', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(247, 45, 'Angles in a triangle', 'Add up to 180°', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(248, 45, 'Area of a circle', 'πr²', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(249, 45, 'Circumference', '2πr', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(250, 45, 'Pythagoras', 'a² + b² = c²', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(251, 46, 'Nairobi', 'Capital of Kenya', 'flashcards/demo/card_251.jpg', 0, '2026-10-10 17:17:09', '2026-10-10 17:17:18'),
(252, 46, 'Nile', 'Longest river in Africa', 'flashcards/demo/card_252.jpg', 1, '2026-10-10 17:17:09', '2026-10-10 17:17:20'),
(253, 46, 'Kilimanjaro', 'Highest mountain in Africa', 'flashcards/demo/card_253.jpg', 2, '2026-10-10 17:17:09', '2026-10-10 17:17:21'),
(254, 46, 'Sahara', 'Largest hot desert in the world', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(255, 47, 'Weer', 'Sentence', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(256, 47, 'Fal', 'Verb', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(257, 47, 'Magac-u-yaal', 'Pronoun', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(258, 47, 'Magac', 'Noun', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(259, 48, 'Voltage', 'Potential difference, measured in volts', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(260, 48, 'Fuse', 'Melts to protect a circuit', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(261, 48, 'Current', 'Flow of charge, measured in amps', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(262, 48, 'Resistance', 'Opposition to current, measured in ohms', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(263, 49, 'DNA', 'Molecule that carries genetic information', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(264, 49, 'Recessive', 'Allele expressed only with two copies', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(265, 49, 'Gene', 'Section of DNA coding for a protein', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(266, 49, 'Allele', 'Different version of a gene', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(267, 50, 'Probability', 'Chance of an event, from 0 to 1', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(268, 50, 'Range', 'Largest minus smallest value', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(269, 50, 'Mean', 'Sum of values ÷ number of values', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(270, 50, 'Mode', 'Most common value', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(271, 51, 'Allies', 'UK, USA, USSR and others', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(272, 51, '1945', 'War ends', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(273, 51, '1939', 'War begins in Europe', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(274, 51, 'Axis', 'Germany, Italy and Japan', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(275, 52, 'Covalent bond', 'Sharing of electrons', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(276, 52, 'Ion', 'Atom that has gained or lost electrons', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(277, 52, 'Metallic bond', 'Sea of delocalised electrons', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(278, 52, 'Molecule', 'Two or more atoms bonded together', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(279, 53, 'Food chain', 'Shows who eats whom', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(280, 53, 'Ecosystem', 'Living things and their environment', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(281, 53, 'Producer', 'Makes its own food, e.g. plants', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(282, 53, 'Decomposer', 'Breaks down dead material', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(283, 54, 'Liability', 'Something the business owes', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(284, 54, 'Debit', 'Left side of an account', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(285, 54, 'Balance sheet', 'Shows assets, liabilities and capital', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(286, 54, 'Credit', 'Right side of an account', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(287, 55, 'Adverb', 'Describes a verb', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(288, 55, 'Verb', 'Action or state word', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(289, 55, 'Conjunction', 'Joins clauses, e.g. and, but', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(290, 55, 'Preposition', 'Shows position, e.g. on, under', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(291, 56, 'Conquest of Makkah', '8 AH', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(292, 56, 'Hijrah', 'Migration from Makkah to Madinah', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(293, 56, 'Year of the Elephant', 'Year of the Prophet’s ﷺ birth', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(294, 56, 'Treaty of Hudaybiyyah', 'Peace treaty with Quraysh, 6 AH', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(295, 57, 'Nucleus', 'Controls the cell and contains DNA', 'flashcards/demo/card_295.jpg', 0, '2026-10-10 17:17:09', '2026-10-10 17:17:32'),
(296, 57, 'Mitochondria', 'Releases energy through respiration', 'flashcards/demo/card_296.jpg', 1, '2026-10-10 17:17:09', '2026-10-10 17:17:34'),
(297, 57, 'Ribosome', 'Makes proteins', 'flashcards/demo/card_297.jpg', 2, '2026-10-10 17:17:09', '2026-10-10 17:17:35'),
(298, 57, 'Cell membrane', 'Controls what enters and leaves the cell', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(299, 57, 'Chloroplast', 'Site of photosynthesis in plant cells', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(300, 57, 'Cell wall', 'Made of cellulose; supports plant cells', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(301, 57, 'Vacuole', 'Stores cell sap in plant cells', NULL, 6, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(302, 58, 'H', 'Hydrogen', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(303, 58, 'He', 'Helium', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(304, 58, 'Li', 'Lithium', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(305, 58, 'C', 'Carbon', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(306, 58, 'N', 'Nitrogen', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(307, 58, 'O', 'Oxygen', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(308, 58, 'Na', 'Sodium', NULL, 6, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(309, 58, 'Mg', 'Magnesium', NULL, 7, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(310, 58, 'Cl', 'Chlorine', NULL, 8, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(311, 58, 'Ca', 'Calcium', NULL, 9, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(312, 58, 'K', 'Potassium', NULL, 10, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(313, 58, 'S', 'Sulfur', NULL, 11, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(314, 59, 'Speed', 'Distance ÷ time', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(315, 59, 'Force', 'Mass × acceleration', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(316, 59, 'Density', 'Mass ÷ volume', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(317, 59, 'Work done', 'Force × distance', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(318, 59, 'Power', 'Work ÷ time', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(319, 59, 'Ohm\'s law', 'V = I × R', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(320, 59, 'Pressure', 'Force ÷ area', NULL, 6, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(321, 59, 'Kinetic energy', '½ × m × v²', NULL, 7, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(322, 60, '1 July 1960', 'Independence and union of the north and south', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(323, 60, '26 June 1960', 'British Somaliland gains independence', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(324, 60, '1972', 'Somali script officially adopted (Latin alphabet)', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(325, 60, 'Mogadishu', 'Capital city of Somalia', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(326, 60, 'Aden Abdulle Osman', 'First President of Somalia', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(327, 60, 'Somali Youth League', 'Leading independence movement, founded 1943', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(328, 61, 'Abundant', 'Existing in large quantities', NULL, 0, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(329, 61, 'Reluctant', 'Unwilling and hesitant', NULL, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(330, 61, 'Diligent', 'Hard-working and careful', NULL, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(331, 61, 'Ambiguous', 'Having more than one meaning', NULL, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(332, 61, 'Resilient', 'Able to recover quickly', NULL, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(333, 61, 'Meticulous', 'Showing great attention to detail', NULL, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(334, 61, 'Candid', 'Truthful and straightforward', NULL, 6, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(335, 61, 'Inevitable', 'Certain to happen', NULL, 7, '2026-10-10 17:17:09', '2026-10-10 17:17:09');

-- --------------------------------------------------------

--
-- Table structure for table `flashcard_bookmarks`
--

CREATE TABLE `flashcard_bookmarks` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `flashcard_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `flashcard_bookmarks`
--

INSERT INTO `flashcard_bookmarks` (`id`, `user_id`, `flashcard_id`, `created_at`, `updated_at`) VALUES
(1, 314, 21, '2026-10-04 02:19:51', '2026-10-04 02:19:51'),
(2, 314, 76, '2026-10-08 21:19:51', '2026-10-08 21:19:51'),
(3, 314, 22, '2026-10-10 03:19:51', '2026-10-10 03:19:51'),
(4, 314, 23, '2026-10-09 03:19:51', '2026-10-09 03:19:51'),
(5, 314, 318, '2026-10-05 08:19:51', '2026-10-05 08:19:51'),
(6, 314, 72, '2026-10-04 15:19:51', '2026-10-04 15:19:51');

-- --------------------------------------------------------

--
-- Table structure for table `flashcard_progress`
--

CREATE TABLE `flashcard_progress` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `flashcard_id` bigint UNSIGNED NOT NULL,
  `status` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `times_known` int UNSIGNED NOT NULL DEFAULT '0',
  `times_missed` int UNSIGNED NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `flashcard_progress`
--

INSERT INTO `flashcard_progress` (`id`, `user_id`, `flashcard_id`, `status`, `times_known`, `times_missed`, `created_at`, `updated_at`) VALUES
(1, 314, 299, 'mastered', 4, 1, '2026-10-09 15:05:51', '2026-10-10 15:05:51'),
(2, 314, 296, 'mastered', 3, 1, '2026-10-07 14:50:51', '2026-10-10 14:50:51'),
(3, 314, 295, 'mastered', 4, 0, '2026-10-08 15:09:51', '2026-10-10 15:09:51'),
(4, 314, 301, 'mastered', 3, 1, '2026-10-08 15:00:51', '2026-10-10 15:00:51'),
(5, 314, 297, 'mastered', 3, 1, '2026-10-08 15:13:51', '2026-10-10 15:13:51'),
(6, 314, 300, 'mastered', 2, 1, '2026-10-09 15:06:51', '2026-10-10 15:06:51'),
(7, 314, 298, 'learning', 1, 1, '2026-10-08 14:52:51', '2026-10-10 14:52:51'),
(8, 314, 305, 'mastered', 3, 1, '2026-10-06 16:03:51', '2026-10-09 16:03:51'),
(9, 314, 313, 'mastered', 3, 1, '2026-10-08 15:52:51', '2026-10-09 15:52:51'),
(10, 314, 302, 'mastered', 3, 0, '2026-10-06 16:05:51', '2026-10-09 16:05:51'),
(11, 314, 311, 'mastered', 2, 0, '2026-10-09 16:02:51', '2026-10-09 16:02:51'),
(12, 314, 303, 'mastered', 4, 1, '2026-10-09 15:49:51', '2026-10-09 15:49:51'),
(13, 314, 312, 'learning', 1, 2, '2026-10-06 16:13:51', '2026-10-09 16:13:51'),
(14, 314, 310, 'learning', 1, 2, '2026-10-08 16:18:51', '2026-10-09 16:18:51'),
(15, 314, 304, 'learning', 0, 3, '2026-10-08 15:59:51', '2026-10-09 15:59:51'),
(16, 314, 309, 'learning', 0, 1, '2026-10-07 15:49:51', '2026-10-09 15:49:51'),
(17, 314, 318, 'mastered', 5, 0, '2026-10-08 13:00:51', '2026-10-08 13:00:51'),
(18, 314, 320, 'learning', 1, 3, '2026-10-06 13:18:51', '2026-10-08 13:18:51'),
(19, 314, 315, 'learning', 1, 2, '2026-10-07 12:53:51', '2026-10-08 12:53:51'),
(20, 314, 23, 'mastered', 2, 1, '2026-10-07 13:16:51', '2026-10-07 13:16:51'),
(21, 314, 21, 'mastered', 4, 1, '2026-10-05 13:18:51', '2026-10-07 13:18:51'),
(22, 314, 27, 'mastered', 4, 1, '2026-10-06 12:57:51', '2026-10-07 12:57:51'),
(23, 314, 25, 'mastered', 5, 0, '2026-10-07 13:09:51', '2026-10-07 13:09:51'),
(24, 314, 20, 'learning', 0, 3, '2026-10-05 12:56:51', '2026-10-07 12:56:51'),
(25, 314, 26, 'learning', 0, 1, '2026-10-06 12:49:51', '2026-10-07 12:49:51'),
(26, 314, 75, 'mastered', 3, 1, '2026-10-03 17:01:51', '2026-10-06 17:01:51'),
(27, 314, 73, 'learning', 1, 3, '2026-10-03 16:50:51', '2026-10-06 16:50:51'),
(28, 314, 76, 'learning', 0, 3, '2026-10-03 16:59:51', '2026-10-06 16:59:51'),
(29, 375, 333, 'mastered', 2, 0, '2026-09-29 20:18:51', '2026-10-01 20:18:51'),
(30, 375, 332, 'mastered', 3, 1, '2026-09-29 20:01:51', '2026-10-01 20:01:51'),
(31, 375, 331, 'learning', 1, 2, '2026-09-29 19:55:51', '2026-10-01 19:55:51'),
(32, 375, 329, 'learning', 0, 2, '2026-09-28 19:54:51', '2026-10-01 19:54:51'),
(33, 375, 23, 'mastered', 5, 0, '2026-10-01 04:01:51', '2026-10-02 04:01:51'),
(34, 375, 20, 'mastered', 4, 0, '2026-10-01 04:07:51', '2026-10-02 04:07:51'),
(35, 375, 26, 'mastered', 5, 0, '2026-09-30 04:19:51', '2026-10-02 04:19:51'),
(36, 375, 25, 'mastered', 4, 1, '2026-09-29 04:07:51', '2026-10-02 04:07:51'),
(37, 375, 22, 'mastered', 5, 0, '2026-10-02 04:01:51', '2026-10-02 04:01:51'),
(38, 375, 27, 'learning', 1, 2, '2026-09-29 03:51:51', '2026-10-02 03:51:51'),
(39, 375, 21, 'learning', 0, 2, '2026-09-30 04:10:51', '2026-10-02 04:10:51'),
(40, 375, 313, 'mastered', 5, 1, '2026-09-20 05:51:51', '2026-09-23 05:51:51'),
(41, 375, 309, 'learning', 0, 2, '2026-09-23 06:13:51', '2026-09-23 06:13:51'),
(42, 375, 304, 'learning', 0, 3, '2026-09-22 05:56:51', '2026-09-23 05:56:51'),
(43, 376, 154, 'mastered', 4, 1, '2026-10-06 15:05:51', '2026-10-09 15:05:51'),
(44, 376, 153, 'mastered', 2, 0, '2026-10-08 15:02:51', '2026-10-09 15:02:51'),
(45, 376, 155, 'mastered', 2, 1, '2026-10-09 15:17:51', '2026-10-09 15:17:51'),
(46, 376, 150, 'mastered', 3, 1, '2026-10-09 14:53:51', '2026-10-09 14:53:51'),
(47, 376, 151, 'learning', 0, 1, '2026-10-09 15:04:51', '2026-10-09 15:04:51'),
(48, 376, 152, 'learning', 0, 3, '2026-10-07 15:11:51', '2026-10-09 15:11:51'),
(49, 377, 45, 'mastered', 5, 0, '2026-09-27 03:50:51', '2026-09-29 03:50:51'),
(50, 377, 44, 'mastered', 5, 1, '2026-09-28 04:09:51', '2026-09-29 04:09:51'),
(51, 377, 42, 'learning', 1, 3, '2026-09-28 04:19:51', '2026-09-29 04:19:51'),
(52, 378, 138, 'mastered', 2, 1, '2026-09-18 09:01:51', '2026-09-20 09:01:51'),
(53, 378, 135, 'learning', 1, 1, '2026-09-17 08:55:51', '2026-09-20 08:55:51'),
(54, 379, 110, 'mastered', 3, 1, '2026-09-22 06:57:51', '2026-09-22 06:57:51'),
(55, 379, 111, 'mastered', 5, 0, '2026-09-19 06:56:51', '2026-09-22 06:56:51'),
(56, 379, 106, 'mastered', 2, 1, '2026-09-21 07:09:51', '2026-09-22 07:09:51'),
(57, 379, 107, 'learning', 0, 1, '2026-09-20 06:54:51', '2026-09-22 06:54:51'),
(58, 379, 158, 'mastered', 5, 0, '2026-09-27 04:58:51', '2026-09-27 04:58:51'),
(59, 379, 160, 'mastered', 3, 1, '2026-09-26 05:14:51', '2026-09-27 05:14:51'),
(60, 379, 156, 'learning', 0, 3, '2026-09-26 04:52:51', '2026-09-27 04:52:51'),
(61, 379, 157, 'learning', 0, 2, '2026-09-24 05:01:51', '2026-09-27 05:01:51'),
(62, 380, 174, 'mastered', 4, 1, '2026-10-05 03:10:51', '2026-10-06 03:10:51'),
(63, 380, 172, 'mastered', 5, 1, '2026-10-03 02:55:51', '2026-10-06 02:55:51'),
(64, 380, 173, 'mastered', 2, 1, '2026-10-06 02:49:51', '2026-10-06 02:49:51'),
(65, 380, 176, 'learning', 1, 2, '2026-10-05 02:50:51', '2026-10-06 02:50:51'),
(66, 380, 164, 'mastered', 3, 0, '2026-09-26 08:51:51', '2026-09-26 08:51:51'),
(67, 380, 162, 'learning', 1, 3, '2026-09-24 09:08:51', '2026-09-26 09:08:51'),
(68, 380, 95, 'mastered', 2, 1, '2026-10-04 06:56:51', '2026-10-06 06:56:51'),
(69, 380, 96, 'mastered', 2, 1, '2026-10-05 06:58:51', '2026-10-06 06:58:51'),
(70, 380, 99, 'mastered', 2, 1, '2026-10-05 07:01:51', '2026-10-06 07:01:51'),
(71, 380, 98, 'mastered', 4, 1, '2026-10-03 07:02:51', '2026-10-06 07:02:51'),
(72, 380, 97, 'learning', 0, 2, '2026-10-03 07:01:51', '2026-10-06 07:01:51'),
(73, 381, 237, 'mastered', 3, 1, '2026-10-03 14:05:51', '2026-10-05 14:05:51'),
(74, 381, 235, 'mastered', 4, 0, '2026-10-03 13:52:51', '2026-10-05 13:52:51'),
(75, 381, 238, 'learning', 1, 3, '2026-10-04 14:08:51', '2026-10-05 14:08:51'),
(76, 381, 7, 'mastered', 4, 1, '2026-10-06 03:06:51', '2026-10-08 03:06:51'),
(77, 381, 4, 'learning', 0, 1, '2026-10-07 03:10:51', '2026-10-08 03:10:51'),
(78, 381, 5, 'learning', 0, 1, '2026-10-08 03:10:51', '2026-10-08 03:10:51'),
(79, 382, 335, 'mastered', 3, 0, '2026-09-22 00:14:51', '2026-09-24 00:14:51'),
(80, 382, 330, 'mastered', 3, 1, '2026-09-22 00:05:51', '2026-09-24 00:05:51'),
(81, 382, 328, 'mastered', 5, 1, '2026-09-24 00:05:51', '2026-09-24 00:05:51'),
(82, 382, 334, 'mastered', 5, 0, '2026-09-23 00:16:51', '2026-09-24 00:16:51'),
(83, 382, 331, 'mastered', 5, 1, '2026-09-21 23:50:51', '2026-09-23 23:50:51'),
(84, 382, 333, 'learning', 1, 3, '2026-09-24 00:17:51', '2026-09-24 00:17:51'),
(85, 382, 127, 'mastered', 2, 1, '2026-09-19 18:02:51', '2026-09-22 18:02:51'),
(86, 382, 128, 'mastered', 2, 1, '2026-09-22 17:50:51', '2026-09-22 17:50:51'),
(87, 382, 123, 'mastered', 5, 1, '2026-09-22 18:13:51', '2026-09-22 18:13:51'),
(88, 382, 125, 'mastered', 3, 1, '2026-09-20 18:13:51', '2026-09-22 18:13:51'),
(89, 382, 126, 'learning', 1, 3, '2026-09-20 18:12:51', '2026-09-22 18:12:51'),
(90, 383, 110, 'mastered', 2, 1, '2026-09-21 12:54:51', '2026-09-24 12:54:51'),
(91, 383, 109, 'mastered', 2, 0, '2026-09-23 12:49:51', '2026-09-24 12:49:51'),
(92, 383, 107, 'mastered', 2, 1, '2026-09-24 12:59:51', '2026-09-24 12:59:51'),
(93, 383, 108, 'mastered', 4, 0, '2026-09-22 13:00:51', '2026-09-24 13:00:51'),
(94, 383, 111, 'learning', 0, 2, '2026-09-23 13:05:51', '2026-09-24 13:05:51'),
(95, 383, 106, 'learning', 1, 2, '2026-09-23 12:51:51', '2026-09-24 12:51:51'),
(96, 383, 74, 'mastered', 3, 0, '2026-10-02 23:13:51', '2026-10-02 23:13:51'),
(97, 383, 73, 'mastered', 4, 0, '2026-10-01 22:58:51', '2026-10-02 22:58:51'),
(98, 383, 72, 'mastered', 3, 0, '2026-09-29 23:02:51', '2026-10-02 23:02:51'),
(99, 383, 76, 'mastered', 4, 0, '2026-10-02 23:07:51', '2026-10-02 23:07:51'),
(100, 383, 75, 'learning', 1, 2, '2026-10-02 23:02:51', '2026-10-02 23:02:51'),
(101, 383, 161, 'mastered', 3, 0, '2026-10-05 02:05:51', '2026-10-07 02:05:51'),
(102, 383, 166, 'learning', 1, 3, '2026-10-06 02:08:51', '2026-10-07 02:08:51'),
(103, 383, 165, 'learning', 1, 2, '2026-10-07 01:53:51', '2026-10-07 01:53:51'),
(104, 384, 207, 'mastered', 5, 1, '2026-10-05 06:10:51', '2026-10-06 06:10:51'),
(105, 384, 210, 'learning', 1, 1, '2026-10-06 06:16:51', '2026-10-06 06:16:51'),
(106, 384, 65, 'mastered', 4, 0, '2026-09-23 16:59:51', '2026-09-23 16:59:51'),
(107, 384, 66, 'mastered', 4, 1, '2026-09-22 17:15:51', '2026-09-23 17:15:51'),
(108, 384, 70, 'mastered', 2, 1, '2026-09-23 16:56:51', '2026-09-23 16:56:51'),
(109, 384, 67, 'mastered', 3, 1, '2026-09-22 17:07:51', '2026-09-23 17:07:51'),
(110, 384, 69, 'learning', 1, 1, '2026-09-21 16:53:51', '2026-09-23 16:53:51'),
(111, 385, 237, 'mastered', 4, 0, '2026-10-02 04:52:51', '2026-10-02 04:52:51'),
(112, 385, 238, 'learning', 1, 2, '2026-10-01 05:19:51', '2026-10-02 05:19:51'),
(113, 386, 62, 'mastered', 4, 1, '2026-09-29 14:09:51', '2026-09-30 14:09:51'),
(114, 386, 64, 'mastered', 4, 1, '2026-09-29 14:08:51', '2026-09-30 14:08:51'),
(115, 386, 63, 'learning', 0, 1, '2026-09-29 13:52:51', '2026-09-30 13:52:51'),
(116, 387, 325, 'mastered', 3, 0, '2026-09-27 07:51:51', '2026-09-30 07:51:51'),
(117, 387, 324, 'mastered', 5, 1, '2026-09-27 08:06:51', '2026-09-30 08:06:51'),
(118, 387, 323, 'learning', 0, 1, '2026-09-29 08:10:51', '2026-09-30 08:10:51'),
(119, 387, 218, 'mastered', 2, 1, '2026-09-20 15:49:51', '2026-09-22 15:49:51'),
(120, 387, 216, 'mastered', 2, 1, '2026-09-21 15:52:51', '2026-09-22 15:52:51'),
(121, 387, 217, 'learning', 0, 1, '2026-09-22 16:07:51', '2026-09-22 16:07:51'),
(122, 387, 138, 'mastered', 2, 1, '2026-10-03 18:03:51', '2026-10-04 18:03:51'),
(123, 387, 136, 'mastered', 4, 0, '2026-10-02 18:08:51', '2026-10-04 18:08:51'),
(124, 387, 135, 'learning', 1, 1, '2026-10-04 18:01:51', '2026-10-04 18:01:51'),
(125, 388, 292, 'mastered', 4, 1, '2026-10-03 05:50:51', '2026-10-05 05:50:51'),
(126, 388, 294, 'learning', 1, 1, '2026-10-02 05:58:51', '2026-10-05 05:58:51'),
(127, 389, 175, 'mastered', 5, 0, '2026-10-02 12:56:51', '2026-10-02 12:56:51'),
(128, 389, 172, 'learning', 0, 3, '2026-10-02 13:19:51', '2026-10-02 13:19:51'),
(129, 389, 174, 'learning', 1, 3, '2026-10-02 13:13:51', '2026-10-02 13:13:51'),
(130, 389, 83, 'mastered', 2, 0, '2026-09-21 23:03:51', '2026-09-22 23:03:51'),
(131, 389, 87, 'learning', 1, 2, '2026-09-20 23:11:51', '2026-09-22 23:11:51'),
(132, 389, 22, 'mastered', 4, 0, '2026-10-02 10:59:51', '2026-10-02 10:59:51'),
(133, 389, 26, 'mastered', 2, 0, '2026-09-29 10:57:51', '2026-10-02 10:57:51'),
(134, 389, 23, 'mastered', 4, 0, '2026-10-01 11:09:51', '2026-10-02 11:09:51'),
(135, 389, 21, 'mastered', 3, 1, '2026-10-02 10:55:51', '2026-10-02 10:55:51'),
(136, 389, 27, 'learning', 0, 1, '2026-10-02 11:03:51', '2026-10-02 11:03:51'),
(137, 389, 24, 'learning', 1, 2, '2026-10-02 10:55:51', '2026-10-02 10:55:51'),
(138, 390, 151, 'mastered', 2, 0, '2026-09-19 05:58:51', '2026-09-20 05:58:51'),
(139, 390, 152, 'mastered', 5, 1, '2026-09-17 06:19:51', '2026-09-20 06:19:51'),
(140, 390, 155, 'learning', 0, 3, '2026-09-19 05:58:51', '2026-09-20 05:58:51'),
(141, 390, 329, 'mastered', 5, 0, '2026-10-08 01:05:51', '2026-10-09 01:05:51'),
(142, 390, 332, 'mastered', 5, 0, '2026-10-07 01:18:51', '2026-10-09 01:18:51'),
(143, 390, 334, 'mastered', 4, 0, '2026-10-08 01:07:51', '2026-10-09 01:07:51'),
(144, 390, 335, 'mastered', 4, 1, '2026-10-08 01:04:51', '2026-10-09 01:04:51'),
(145, 390, 333, 'learning', 0, 3, '2026-10-06 01:13:51', '2026-10-09 01:13:51'),
(146, 391, 174, 'mastered', 4, 1, '2026-10-02 22:15:51', '2026-10-04 22:15:51'),
(147, 391, 172, 'mastered', 4, 1, '2026-10-01 21:59:51', '2026-10-04 21:59:51'),
(148, 391, 175, 'mastered', 5, 0, '2026-10-01 22:15:51', '2026-10-04 22:15:51'),
(149, 391, 176, 'learning', 1, 1, '2026-10-02 22:19:51', '2026-10-04 22:19:51'),
(150, 391, 173, 'learning', 0, 1, '2026-10-03 22:19:51', '2026-10-04 22:19:51'),
(151, 392, 64, 'mastered', 2, 1, '2026-09-20 06:19:51', '2026-09-23 06:19:51'),
(152, 392, 62, 'mastered', 2, 0, '2026-09-20 05:55:51', '2026-09-23 05:55:51'),
(153, 392, 60, 'mastered', 3, 1, '2026-09-22 05:58:51', '2026-09-23 05:58:51'),
(154, 392, 61, 'learning', 1, 2, '2026-09-23 06:09:51', '2026-09-23 06:09:51'),
(155, 392, 63, 'learning', 0, 3, '2026-09-22 06:09:51', '2026-09-23 06:09:51'),
(156, 393, 246, 'mastered', 5, 0, '2026-10-02 14:00:51', '2026-10-05 14:00:51'),
(157, 393, 243, 'learning', 1, 1, '2026-10-04 13:57:51', '2026-10-05 13:57:51'),
(158, 394, 289, 'mastered', 4, 0, '2026-09-30 22:08:51', '2026-10-03 22:08:51'),
(159, 394, 288, 'mastered', 2, 1, '2026-10-02 21:58:51', '2026-10-03 21:58:51'),
(160, 394, 290, 'mastered', 4, 0, '2026-09-30 22:00:51', '2026-10-03 22:00:51'),
(161, 394, 287, 'learning', 1, 3, '2026-09-30 22:18:51', '2026-10-03 22:18:51'),
(162, 395, 242, 'mastered', 4, 1, '2026-09-24 06:12:51', '2026-09-27 06:12:51'),
(163, 395, 241, 'mastered', 3, 1, '2026-09-26 06:15:51', '2026-09-27 06:15:51'),
(164, 395, 239, 'learning', 1, 2, '2026-09-25 06:16:51', '2026-09-27 06:16:51'),
(165, 395, 289, 'mastered', 4, 1, '2026-10-04 17:05:51', '2026-10-06 17:05:51'),
(166, 395, 287, 'learning', 0, 2, '2026-10-03 16:54:51', '2026-10-06 16:54:51'),
(167, 395, 230, 'mastered', 3, 1, '2026-09-25 17:54:51', '2026-09-25 17:54:51'),
(168, 395, 228, 'mastered', 3, 1, '2026-09-24 17:58:51', '2026-09-25 17:58:51'),
(169, 395, 229, 'learning', 0, 2, '2026-09-25 17:50:51', '2026-09-25 17:50:51'),
(170, 396, 3, 'mastered', 2, 0, '2026-09-18 12:02:51', '2026-09-20 12:02:51'),
(171, 396, 2, 'mastered', 2, 0, '2026-09-19 12:19:51', '2026-09-20 12:19:51'),
(172, 396, 5, 'mastered', 2, 1, '2026-09-18 12:18:51', '2026-09-20 12:18:51'),
(173, 396, 6, 'mastered', 3, 0, '2026-09-18 12:03:51', '2026-09-20 12:03:51'),
(174, 396, 4, 'learning', 1, 2, '2026-09-20 11:49:51', '2026-09-20 11:49:51'),
(175, 397, 202, 'mastered', 3, 1, '2026-09-21 09:11:51', '2026-09-21 09:11:51'),
(176, 397, 199, 'mastered', 2, 1, '2026-09-18 09:14:51', '2026-09-21 09:14:51'),
(177, 397, 198, 'mastered', 5, 1, '2026-09-19 08:52:51', '2026-09-21 08:52:51'),
(178, 397, 197, 'mastered', 2, 0, '2026-09-19 09:15:51', '2026-09-21 09:15:51'),
(179, 397, 200, 'learning', 1, 3, '2026-09-20 09:18:51', '2026-09-21 09:18:51'),
(180, 397, 188, 'mastered', 5, 1, '2026-09-19 20:56:51', '2026-09-19 20:56:51'),
(181, 397, 190, 'mastered', 4, 1, '2026-09-17 21:02:51', '2026-09-19 21:02:51'),
(182, 397, 192, 'learning', 1, 1, '2026-09-19 20:55:51', '2026-09-19 20:55:51'),
(183, 398, 127, 'mastered', 2, 0, '2026-09-30 10:19:51', '2026-10-02 10:19:51'),
(184, 398, 124, 'mastered', 3, 1, '2026-10-02 10:03:51', '2026-10-02 10:03:51'),
(185, 398, 126, 'mastered', 5, 1, '2026-09-30 10:18:51', '2026-10-02 10:18:51'),
(186, 398, 128, 'learning', 1, 1, '2026-09-30 09:50:51', '2026-10-02 09:50:51'),
(187, 398, 123, 'learning', 1, 3, '2026-10-02 10:00:51', '2026-10-02 10:00:51'),
(188, 399, 108, 'mastered', 4, 0, '2026-09-18 23:16:51', '2026-09-20 23:16:51'),
(189, 399, 111, 'learning', 0, 2, '2026-09-19 23:16:51', '2026-09-20 23:16:51'),
(190, 399, 173, 'mastered', 4, 0, '2026-10-01 09:55:51', '2026-10-01 09:55:51'),
(191, 399, 174, 'mastered', 5, 1, '2026-09-29 09:58:51', '2026-10-01 09:58:51'),
(192, 399, 175, 'mastered', 3, 0, '2026-09-30 10:03:51', '2026-10-01 10:03:51'),
(193, 399, 176, 'learning', 0, 1, '2026-09-29 10:19:51', '2026-10-01 10:19:51'),
(194, 399, 325, 'mastered', 5, 1, '2026-10-01 21:52:51', '2026-10-03 21:52:51'),
(195, 399, 327, 'mastered', 5, 1, '2026-10-02 22:09:51', '2026-10-03 22:09:51'),
(196, 399, 322, 'mastered', 2, 1, '2026-09-30 22:13:51', '2026-10-03 22:13:51'),
(197, 399, 326, 'mastered', 2, 0, '2026-10-02 22:10:51', '2026-10-03 22:10:51'),
(198, 399, 323, 'learning', 0, 2, '2026-10-03 21:54:51', '2026-10-03 21:54:51'),
(199, 400, 249, 'mastered', 3, 1, '2026-10-07 10:19:51', '2026-10-10 10:19:51'),
(200, 400, 248, 'mastered', 4, 1, '2026-10-10 09:54:51', '2026-10-10 09:54:51'),
(201, 400, 247, 'learning', 1, 1, '2026-10-09 10:04:51', '2026-10-10 10:04:51'),
(202, 400, 229, 'mastered', 5, 1, '2026-09-26 09:09:51', '2026-09-29 09:09:51'),
(203, 400, 228, 'learning', 1, 1, '2026-09-29 09:09:51', '2026-09-29 09:09:51'),
(204, 401, 264, 'mastered', 3, 1, '2026-10-07 16:56:51', '2026-10-08 16:56:51'),
(205, 401, 265, 'learning', 0, 3, '2026-10-06 17:16:51', '2026-10-08 17:16:51'),
(206, 402, 256, 'mastered', 4, 1, '2026-09-25 14:55:51', '2026-09-28 14:55:51'),
(207, 402, 257, 'mastered', 4, 1, '2026-09-25 15:14:51', '2026-09-28 15:14:51'),
(208, 402, 258, 'learning', 1, 1, '2026-09-27 15:15:51', '2026-09-28 15:15:51'),
(209, 402, 109, 'mastered', 5, 0, '2026-10-02 00:19:51', '2026-10-02 00:19:51'),
(210, 402, 106, 'learning', 0, 3, '2026-10-02 00:12:51', '2026-10-02 00:12:51'),
(211, 403, 173, 'mastered', 4, 1, '2026-09-28 08:49:51', '2026-09-30 08:49:51'),
(212, 403, 174, 'mastered', 2, 0, '2026-09-27 08:49:51', '2026-09-30 08:49:51'),
(213, 403, 176, 'learning', 1, 1, '2026-09-28 08:52:51', '2026-09-30 08:52:51'),
(214, 404, 105, 'mastered', 4, 1, '2026-10-04 16:11:51', '2026-10-05 16:11:51'),
(215, 404, 102, 'mastered', 3, 0, '2026-10-02 16:06:51', '2026-10-05 16:06:51'),
(216, 404, 103, 'mastered', 4, 0, '2026-10-02 15:57:51', '2026-10-05 15:57:51'),
(217, 404, 104, 'mastered', 5, 1, '2026-10-03 16:18:51', '2026-10-05 16:18:51'),
(218, 404, 101, 'learning', 0, 2, '2026-10-04 15:49:51', '2026-10-05 15:49:51'),
(219, 404, 303, 'mastered', 4, 1, '2026-10-02 16:49:51', '2026-10-04 16:49:51'),
(220, 404, 312, 'mastered', 5, 1, '2026-10-01 17:11:51', '2026-10-04 17:11:51'),
(221, 404, 311, 'mastered', 4, 0, '2026-10-03 16:59:51', '2026-10-04 16:59:51'),
(222, 404, 305, 'mastered', 5, 0, '2026-10-04 17:00:51', '2026-10-04 17:00:51'),
(223, 404, 302, 'mastered', 3, 1, '2026-10-04 17:16:51', '2026-10-04 17:16:51'),
(224, 404, 310, 'mastered', 2, 0, '2026-10-02 16:57:51', '2026-10-04 16:57:51'),
(225, 404, 309, 'mastered', 5, 0, '2026-10-02 17:06:51', '2026-10-04 17:06:51'),
(226, 404, 304, 'learning', 1, 1, '2026-10-01 17:11:51', '2026-10-04 17:11:51'),
(227, 404, 306, 'learning', 1, 2, '2026-10-02 17:08:51', '2026-10-04 17:08:51'),
(228, 404, 308, 'learning', 1, 3, '2026-10-03 17:13:51', '2026-10-04 17:13:51'),
(229, 404, 307, 'learning', 1, 1, '2026-10-03 17:16:51', '2026-10-04 17:16:51');

-- --------------------------------------------------------

--
-- Table structure for table `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint UNSIGNED NOT NULL,
  `queue` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `attempts` tinyint UNSIGNED NOT NULL,
  `reserved_at` int UNSIGNED DEFAULT NULL,
  `available_at` int UNSIGNED NOT NULL,
  `created_at` int UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `job_batches`
--

CREATE TABLE `job_batches` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_jobs` int NOT NULL,
  `pending_jobs` int NOT NULL,
  `failed_jobs` int NOT NULL,
  `failed_job_ids` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `options` mediumtext COLLATE utf8mb4_unicode_ci,
  `cancelled_at` int DEFAULT NULL,
  `created_at` int NOT NULL,
  `finished_at` int DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `match_scores`
--

CREATE TABLE `match_scores` (
  `id` bigint UNSIGNED NOT NULL,
  `study_set_id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `time_ms` int UNSIGNED NOT NULL,
  `plays` int UNSIGNED NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `match_scores`
--

INSERT INTO `match_scores` (`id`, `study_set_id`, `user_id`, `time_ms`, `plays`, `created_at`, `updated_at`) VALUES
(1, 12, 385, 14998, 6, '2026-10-03 12:06:59', '2026-10-03 12:06:59'),
(2, 12, 375, 35536, 2, '2026-09-25 18:40:59', '2026-09-25 18:40:59'),
(3, 12, 401, 36249, 8, '2026-10-06 13:11:59', '2026-10-06 13:11:59'),
(4, 12, 402, 35256, 3, '2026-10-06 03:18:59', '2026-10-06 03:18:59'),
(5, 12, 399, 24336, 4, '2026-10-08 15:57:59', '2026-10-08 15:57:59'),
(6, 12, 390, 35669, 9, '2026-10-10 15:24:59', '2026-10-10 15:24:59'),
(7, 12, 378, 10557, 9, '2026-10-08 04:49:59', '2026-10-08 04:49:59'),
(8, 12, 381, 40466, 6, '2026-10-04 14:13:59', '2026-10-04 14:13:59'),
(9, 12, 404, 23450, 6, '2026-09-27 06:53:59', '2026-09-27 06:53:59'),
(10, 12, 314, 19500, 3, '2026-10-09 17:19:59', '2026-10-09 17:19:59'),
(11, 11, 377, 41483, 9, '2026-10-09 08:10:59', '2026-10-09 08:10:59'),
(12, 11, 376, 29735, 5, '2026-10-06 06:11:59', '2026-10-06 06:11:59'),
(13, 11, 393, 31518, 1, '2026-09-30 08:24:59', '2026-09-30 08:24:59'),
(14, 11, 384, 22104, 3, '2026-09-26 08:31:59', '2026-09-26 08:31:59'),
(15, 11, 383, 13611, 7, '2026-09-30 05:16:59', '2026-09-30 05:16:59'),
(16, 11, 399, 28067, 6, '2026-10-06 10:16:59', '2026-10-06 10:16:59'),
(17, 11, 400, 22098, 7, '2026-09-28 06:09:59', '2026-09-28 06:09:59'),
(18, 11, 375, 21621, 7, '2026-10-06 20:20:59', '2026-10-06 20:20:59'),
(19, 11, 382, 23609, 1, '2026-10-06 21:35:59', '2026-10-06 21:35:59'),
(20, 11, 398, 41679, 1, '2026-10-08 10:08:59', '2026-10-08 10:08:59'),
(21, 11, 403, 10568, 5, '2026-09-29 13:18:59', '2026-09-29 13:18:59'),
(22, 11, 380, 36684, 7, '2026-09-25 19:10:59', '2026-09-25 19:10:59'),
(23, 11, 314, 22500, 3, '2026-10-08 17:19:59', '2026-10-08 17:19:59'),
(24, 6, 396, 22058, 3, '2026-10-06 13:31:59', '2026-10-06 13:31:59'),
(25, 6, 399, 15442, 1, '2026-09-28 01:49:59', '2026-09-28 01:49:59'),
(26, 6, 393, 25920, 4, '2026-10-04 10:35:59', '2026-10-04 10:35:59'),
(27, 6, 385, 40339, 5, '2026-09-29 03:30:59', '2026-09-29 03:30:59'),
(28, 6, 375, 17433, 7, '2026-10-09 12:52:59', '2026-10-09 12:52:59'),
(29, 6, 378, 12383, 8, '2026-10-02 03:17:59', '2026-10-02 03:17:59'),
(30, 6, 381, 34538, 7, '2026-09-27 13:42:59', '2026-09-27 13:42:59'),
(31, 6, 404, 12549, 1, '2026-10-03 14:16:59', '2026-10-03 14:16:59'),
(32, 6, 376, 24385, 6, '2026-10-05 03:30:59', '2026-10-05 03:30:59'),
(33, 6, 395, 35984, 3, '2026-10-03 22:47:59', '2026-10-03 22:47:59'),
(34, 6, 386, 16181, 4, '2026-10-07 00:16:59', '2026-10-07 00:16:59'),
(35, 4, 401, 22792, 6, '2026-10-01 20:37:59', '2026-10-01 20:37:59'),
(36, 4, 392, 21601, 5, '2026-10-08 01:50:59', '2026-10-08 01:50:59'),
(37, 4, 387, 35163, 6, '2026-09-26 04:51:59', '2026-09-26 04:51:59'),
(38, 4, 388, 21232, 4, '2026-10-06 08:48:59', '2026-10-06 08:48:59'),
(39, 4, 400, 18039, 8, '2026-10-08 23:16:59', '2026-10-08 23:16:59'),
(40, 4, 377, 28262, 5, '2026-09-29 18:06:59', '2026-09-29 18:06:59'),
(41, 4, 379, 27536, 7, '2026-10-01 02:37:59', '2026-10-01 02:37:59'),
(42, 4, 378, 41922, 9, '2026-09-27 23:24:59', '2026-09-27 23:24:59'),
(43, 4, 375, 14292, 2, '2026-10-07 14:59:59', '2026-10-07 14:59:59'),
(44, 61, 402, 37793, 1, '2026-09-27 10:34:59', '2026-09-27 10:34:59'),
(45, 61, 384, 41809, 8, '2026-10-08 06:05:59', '2026-10-08 06:05:59'),
(46, 61, 399, 9681, 6, '2026-10-03 13:44:59', '2026-10-03 13:44:59'),
(47, 61, 401, 18637, 3, '2026-09-29 16:01:59', '2026-09-29 16:01:59'),
(48, 61, 396, 41820, 5, '2026-10-03 13:34:59', '2026-10-03 13:34:59'),
(49, 61, 378, 17167, 7, '2026-09-29 14:32:59', '2026-09-29 14:32:59'),
(50, 61, 398, 29881, 3, '2026-10-04 20:00:59', '2026-10-04 20:00:59'),
(51, 61, 385, 17625, 2, '2026-10-02 01:55:59', '2026-10-02 01:55:59'),
(52, 61, 376, 15676, 9, '2026-10-07 08:13:59', '2026-10-07 08:13:59'),
(53, 61, 388, 24037, 7, '2026-10-04 07:40:59', '2026-10-04 07:40:59'),
(54, 61, 380, 22291, 1, '2026-10-01 01:44:59', '2026-10-01 01:44:59'),
(55, 20, 398, 40617, 2, '2026-09-28 12:05:59', '2026-09-28 12:05:59'),
(56, 20, 397, 38120, 2, '2026-10-06 09:51:59', '2026-10-06 09:51:59'),
(57, 20, 393, 20998, 3, '2026-09-28 11:44:59', '2026-09-28 11:44:59'),
(58, 20, 396, 35659, 7, '2026-09-28 20:02:59', '2026-09-28 20:02:59'),
(59, 20, 376, 39713, 2, '2026-10-04 17:25:59', '2026-10-04 17:25:59'),
(60, 20, 392, 16478, 7, '2026-10-06 04:06:59', '2026-10-06 04:06:59'),
(61, 20, 391, 23581, 5, '2026-10-08 17:53:59', '2026-10-08 17:53:59'),
(62, 20, 383, 37266, 8, '2026-10-04 13:39:59', '2026-10-04 13:39:59'),
(63, 20, 375, 13690, 9, '2026-09-29 22:44:59', '2026-09-29 22:44:59'),
(64, 1, 396, 18945, 6, '2026-10-10 06:09:59', '2026-10-10 06:09:59'),
(65, 1, 395, 16049, 3, '2026-10-01 19:19:59', '2026-10-01 19:19:59'),
(66, 1, 388, 18571, 7, '2026-10-03 06:32:59', '2026-10-03 06:32:59'),
(67, 1, 400, 11187, 1, '2026-10-02 07:19:59', '2026-10-02 07:19:59'),
(68, 1, 379, 21847, 7, '2026-10-05 21:11:59', '2026-10-05 21:11:59'),
(69, 1, 389, 9914, 9, '2026-10-03 02:10:59', '2026-10-03 02:10:59'),
(70, 16, 382, 41217, 3, '2026-10-03 08:33:59', '2026-10-03 08:33:59'),
(71, 16, 383, 38809, 8, '2026-09-30 08:03:59', '2026-09-30 08:03:59'),
(72, 16, 396, 31219, 1, '2026-10-03 03:44:59', '2026-10-03 03:44:59'),
(73, 16, 392, 34627, 2, '2026-10-04 06:17:59', '2026-10-04 06:17:59'),
(74, 16, 381, 40873, 1, '2026-10-04 16:53:59', '2026-10-04 16:53:59'),
(75, 16, 404, 10618, 6, '2026-09-28 16:09:59', '2026-09-28 16:09:59'),
(76, 16, 377, 29307, 4, '2026-10-07 11:23:59', '2026-10-07 11:23:59'),
(77, 16, 385, 11237, 4, '2026-09-26 11:29:59', '2026-09-26 11:29:59'),
(78, 16, 402, 17113, 2, '2026-10-06 12:33:59', '2026-10-06 12:33:59'),
(79, 16, 387, 15275, 9, '2026-09-28 20:45:59', '2026-09-28 20:45:59'),
(80, 16, 384, 27478, 9, '2026-10-09 02:53:59', '2026-10-09 02:53:59'),
(81, 16, 389, 9488, 3, '2026-10-01 06:08:59', '2026-10-01 06:08:59'),
(82, 58, 391, 31883, 9, '2026-10-03 01:58:59', '2026-10-03 01:58:59'),
(83, 58, 399, 35968, 2, '2026-09-28 03:14:59', '2026-09-28 03:14:59'),
(84, 58, 400, 18675, 8, '2026-09-26 07:00:59', '2026-09-26 07:00:59'),
(85, 58, 383, 17090, 5, '2026-09-26 02:27:59', '2026-09-26 02:27:59'),
(86, 58, 382, 15515, 4, '2026-09-27 02:22:59', '2026-09-27 02:22:59'),
(87, 58, 388, 10964, 1, '2026-09-28 04:50:59', '2026-09-28 04:50:59'),
(88, 7, 400, 32726, 8, '2026-10-09 00:39:59', '2026-10-09 00:39:59'),
(89, 7, 395, 9843, 1, '2026-10-10 12:30:59', '2026-10-10 12:30:59'),
(90, 7, 398, 25170, 3, '2026-09-26 11:54:59', '2026-09-26 11:54:59'),
(91, 7, 391, 10629, 4, '2026-09-27 14:21:59', '2026-09-27 14:21:59'),
(92, 7, 396, 13675, 6, '2026-10-10 05:34:59', '2026-10-10 05:34:59'),
(93, 7, 383, 38807, 8, '2026-10-03 14:57:59', '2026-10-03 14:57:59'),
(94, 7, 375, 10269, 3, '2026-10-06 18:29:59', '2026-10-06 18:29:59'),
(95, 7, 404, 10218, 6, '2026-10-04 03:31:59', '2026-10-04 03:31:59'),
(96, 7, 403, 22837, 6, '2026-09-29 17:50:59', '2026-09-29 17:50:59'),
(97, 7, 384, 11136, 7, '2026-10-04 00:27:59', '2026-10-04 00:27:59'),
(98, 7, 380, 18759, 6, '2026-10-10 02:17:59', '2026-10-10 02:17:59'),
(99, 7, 386, 22760, 9, '2026-10-07 13:01:59', '2026-10-07 13:01:59'),
(100, 7, 388, 13798, 3, '2026-10-06 05:33:59', '2026-10-06 05:33:59'),
(101, 7, 399, 36255, 8, '2026-09-29 11:19:59', '2026-09-29 11:19:59');

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` int UNSIGNED NOT NULL,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2018_01_01_000000_create_action_events_table', 1),
(5, '2019_05_10_000000_add_fields_to_action_events_table', 1),
(6, '2021_08_25_193039_create_nova_notifications_table', 1),
(7, '2022_04_26_000000_add_fields_to_nova_notifications_table', 1),
(8, '2022_12_19_000000_create_field_attachments_table', 1),
(9, '2026_09_24_093734_add_two_factor_columns_to_users_table', 1),
(10, '2026_09_24_093735_create_passkeys_table', 1),
(11, '2026_09_24_184403_create_collections_table', 2),
(12, '2026_09_25_060151_create_questions_table', 2),
(13, '2026_09_25_062820_create_configs_table', 3),
(14, '2026_09_27_094034_create_study_sets_table', 4),
(15, '2026_09_27_094035_create_flashcards_table', 4),
(16, '2026_09_28_040020_add_uid_to_users_table', 5),
(17, '2026_09_28_040158_make_password_nullable_in_users_table', 6),
(18, '2026_09_28_044929_add_photo_description_and_status_to_users_table', 7),
(19, '2026_09_28_045622_create_personal_access_tokens_table', 8),
(20, '2026_09_28_090203_create_posts_table', 9),
(21, '2026_09_28_093527_add_visible_to_to_posts_table', 10),
(22, '2026_09_29_084100_create_post_likes_table', 11),
(23, '2026_09_29_090612_create_reports_table', 12),
(24, '2026_09_29_095534_add_auto_hidden_at_to_posts_and_study_sets', 13),
(25, '2026_09_29_102519_create_post_images_table', 14),
(26, '2026_09_29_104634_create_topics_tables', 15),
(27, '2026_09_29_111914_create_study_set_topic_table', 16),
(28, '2026_09_30_042129_create_push_tables', 17),
(29, '2026_09_30_054141_create_achievements_tables', 18),
(30, '2026_09_30_060808_create_study_sessions_table', 19),
(31, '2026_09_30_163138_create_flashcard_progress_table', 20),
(32, '2026_10_01_033905_create_flashcard_bookmarks_table', 21),
(33, '2026_10_03_084952_add_image_path_to_flashcards_table', 22),
(34, '2026_10_04_073303_create_sponsored_ads_table', 23),
(35, '2026_10_04_120218_create_study_set_bookmarks_table', 24),
(36, '2026_10_05_051048_create_subscriptions_tables', 25),
(37, '2026_10_05_054344_add_phone_to_users_table', 26),
(38, '2026_10_05_093752_add_note_to_payments_table', 27),
(39, '2026_10_05_095744_add_name_changed_at_to_users_table', 28),
(40, '2026_10_06_070926_add_onboarding_fields_to_users_table', 29),
(41, '2026_10_06_105556_create_user_devices_table', 30),
(42, '2026_10_06_110323_add_meta_to_user_devices_table', 31),
(43, '2026_10_06_111328_create_support_reports_table', 32),
(44, '2026_10_08_062020_create_match_scores_table', 33),
(45, '2026_10_08_070518_add_mode_to_study_sessions_table', 34),
(46, '2026_10_10_090000_add_performance_indexes', 35),
(47, '2026_10_10_100000_add_posts_enabled_config', 36),
(48, '2026_10_10_110000_add_sets_enabled_config', 37),
(49, '2026_10_10_120000_create_speed_round_scores_table', 38),
(50, '2026_10_10_130000_create_search_logs_table', 39),
(51, '2026_10_10_140000_add_app_name_config', 40),
(52, '2026_10_10_150000_add_daily_reminders', 41);

-- --------------------------------------------------------

--
-- Table structure for table `nova_field_attachments`
--

CREATE TABLE `nova_field_attachments` (
  `id` int UNSIGNED NOT NULL,
  `attachable_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `attachable_id` bigint UNSIGNED NOT NULL,
  `attachment` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `disk` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `url` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `nova_notifications`
--

CREATE TABLE `nova_notifications` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `notifiable_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `notifiable_id` bigint UNSIGNED NOT NULL,
  `data` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `read_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `nova_pending_field_attachments`
--

CREATE TABLE `nova_pending_field_attachments` (
  `id` int UNSIGNED NOT NULL,
  `draft_id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `attachment` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `disk` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `passkeys`
--

CREATE TABLE `passkeys` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `credential_id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `credential` json NOT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `payments`
--

CREATE TABLE `payments` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `plan_id` bigint UNSIGNED NOT NULL,
  `phone` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` decimal(8,2) NOT NULL,
  `status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `transaction_id` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `note` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `payments`
--

INSERT INTO `payments` (`id`, `user_id`, `plan_id`, `phone`, `amount`, `status`, `transaction_id`, `note`, `created_at`, `updated_at`) VALUES
(7, 388, 2, '616513924', 15.00, 'success', 'DEMO7SVBCZOU8F', NULL, '2026-09-16 17:19:59', '2026-09-16 17:19:59'),
(8, 381, 1, '611047514', 2.00, 'success', 'DEMOAO2Q4MVB5L', NULL, '2026-10-09 17:19:59', '2026-10-09 17:19:59'),
(9, 379, 1, '613531335', 2.00, 'success', 'DEMOMA0BZ7IO2N', NULL, '2026-09-23 17:19:59', '2026-09-23 17:19:59'),
(10, 390, 2, '611118785', 15.00, 'success', 'DEMOTI5DXPKDRF', NULL, '2026-09-26 17:19:59', '2026-09-26 17:19:59'),
(11, 402, 1, '611213813', 2.00, 'success', 'DEMOIPDIGRNB8E', NULL, '2026-10-07 17:19:59', '2026-10-07 17:19:59'),
(12, 387, 1, '611095028', 2.00, 'success', 'DEMOTSJZD7RSRJ', NULL, '2026-09-24 17:19:59', '2026-09-24 17:19:59'),
(13, 393, 2, '611142542', 15.00, 'success', 'DEMOONZVIRWSZH', NULL, '2026-09-25 17:19:59', '2026-09-25 17:19:59'),
(14, 380, 1, '615060099', 2.00, 'success', 'DEMONSS9BQEBQW', NULL, '2026-08-26 17:19:59', '2026-08-26 17:19:59'),
(15, 386, 2, '614778026', 15.00, 'failed', NULL, 'Wrong PIN', '2026-10-04 17:19:59', '2026-10-04 17:19:59'),
(16, 399, 1, '611190056', 2.00, 'failed', NULL, 'Declined: insufficient balance', '2026-10-09 17:19:59', '2026-10-09 17:19:59'),
(17, 401, 2, '616125944', 15.00, 'failed', NULL, 'Cancelled on the phone', '2026-09-30 17:19:59', '2026-09-30 17:19:59'),
(18, 377, 1, '612283071', 2.00, 'failed', NULL, 'Timed out waiting for PIN', '2026-09-21 17:19:59', '2026-09-21 17:19:59');

-- --------------------------------------------------------

--
-- Table structure for table `personal_access_tokens`
--

CREATE TABLE `personal_access_tokens` (
  `id` bigint UNSIGNED NOT NULL,
  `tokenable_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenable_id` bigint UNSIGNED NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `abilities` text COLLATE utf8mb4_unicode_ci,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `personal_access_tokens`
--

INSERT INTO `personal_access_tokens` (`id`, `tokenable_type`, `tokenable_id`, `name`, `token`, `abilities`, `last_used_at`, `expires_at`, `created_at`, `updated_at`) VALUES
(1, 'App\\Models\\User', 7, 'auth_token', '3b648dd8fbc479cd2bf2f42c5719f96f86baf899ed85ad4985305e44be2941c9', '[\"*\"]', NULL, NULL, '2026-09-28 01:56:32', '2026-09-28 01:56:32'),
(2, 'App\\Models\\User', 7, 'auth_token', 'b631738540d29398e6f04cee3bb3f28dbeb94807c33c1795b7a493dc63af6b36', '[\"*\"]', NULL, NULL, '2026-09-28 02:27:25', '2026-09-28 02:27:25'),
(3, 'App\\Models\\User', 7, 'auth_token', 'ea4aa3081e2fb5adc8b3bd7d54b94ed05860bffa7417d71bfd81af1bd48c7b7b', '[\"*\"]', NULL, NULL, '2026-09-28 02:30:56', '2026-09-28 02:30:56'),
(4, 'App\\Models\\User', 7, 'auth_token', 'b7355a682deb8c2533a1ce0ecd1f859f7a6a133ea31887b28db5328f6151c8d8', '[\"*\"]', NULL, NULL, '2026-09-28 02:49:33', '2026-09-28 02:49:33'),
(5, 'App\\Models\\User', 7, 'auth_token', '2122a060f2a1403c52593a6dab2f1688245147a528382b33b1e778ce84c126d1', '[\"*\"]', '2026-09-28 03:25:27', NULL, '2026-09-28 02:51:49', '2026-09-28 03:25:27'),
(6, 'App\\Models\\User', 7, 'auth_token', '20d22010384b594e097dab423311755ac78b9c506bd58265d82c1b1a512dcf4c', '[\"*\"]', NULL, NULL, '2026-09-28 03:26:07', '2026-09-28 03:26:07'),
(7, 'App\\Models\\User', 7, 'auth_token', 'fd748d8308790961b62f58280e8aa0fd0a9f71bc255e22fcd6bf9703f92efd78', '[\"*\"]', '2026-09-28 03:27:11', NULL, '2026-09-28 03:27:11', '2026-09-28 03:27:11'),
(8, 'App\\Models\\User', 8, 'auth_token', '605693108355cc3a6c2fa47b3be88b5ecae9aff4990c4704e9be360142814f48', '[\"*\"]', '2026-10-06 04:17:27', NULL, '2026-09-28 03:36:18', '2026-10-06 04:17:27'),
(9, 'App\\Models\\User', 243, 'auth_token', '6d5b1789714e96e362657512b8acfc97642d13ff95041db32ba84a8f611600a4', '[\"*\"]', '2026-10-04 05:06:36', NULL, '2026-09-29 09:04:14', '2026-10-04 05:06:36'),
(10, 'App\\Models\\User', 8, 'auth_token', '20a29fdcf4ecbb6a3011f9d2efd657b0b93f072476d6a4369a3d749bba96c641', '[\"*\"]', '2026-10-05 07:07:07', NULL, '2026-10-04 09:45:18', '2026-10-05 07:07:07'),
(11, 'App\\Models\\User', 8, 'auth_token', '72b7876d6523ff80802f372cf3b921c39761d4b670b001d444cbce01f217113d', '[\"*\"]', '2026-10-06 04:27:46', NULL, '2026-10-06 04:19:21', '2026-10-06 04:27:46'),
(12, 'App\\Models\\User', 314, 'auth_token', '435972f0521e4cbdb1408d74e94cad10b556df36e0cffa77e98895da80608f44', '[\"*\"]', '2026-10-07 03:34:14', NULL, '2026-10-06 04:36:35', '2026-10-07 03:34:14'),
(13, 'App\\Models\\User', 314, 'auth_token', '317c49ede1754f68a3b1680291340a5a0dfa806f192f6479d5cac351d467ccd1', '[\"*\"]', '2026-10-07 04:19:36', NULL, '2026-10-07 03:39:48', '2026-10-07 04:19:36'),
(14, 'App\\Models\\User', 243, 'auth_token', '93728834be875fd6fff8cee648359930614f79464b6a4175dc1bdae988fe92be', '[\"*\"]', '2026-10-07 07:02:11', NULL, '2026-10-07 07:02:10', '2026-10-07 07:02:11'),
(15, 'App\\Models\\User', 314, 'auth_token', 'ef17bc099d321786b3b5335cf5ceada9ee07e4d2d227daf4c249627f3a35b682', '[\"*\"]', NULL, NULL, '2026-10-10 01:43:20', '2026-10-10 01:43:20'),
(16, 'App\\Models\\User', 314, 'auth_token', '3123b18fa25d6f7482d93ce329dbebfa6883ae1ee74905fd55219e78b0166d70', '[\"*\"]', NULL, NULL, '2026-10-10 01:44:18', '2026-10-10 01:44:18'),
(17, 'App\\Models\\User', 314, 'auth_token', 'd5f6bf78659020e7729d6b8cb0a80b967fa70d41a2f820afff41b9b67b116bfb', '[\"*\"]', '2026-10-10 01:58:47', NULL, '2026-10-10 01:58:41', '2026-10-10 01:58:47'),
(18, 'App\\Models\\User', 314, 'auth_token', '7a76bd385426328bd0b9b450ea539ac6375b17f4c099d7a44c0ce149a6a4ff53', '[\"*\"]', '2026-10-10 02:26:03', NULL, '2026-10-10 02:23:06', '2026-10-10 02:26:03');

-- --------------------------------------------------------

--
-- Table structure for table `plans`
--

CREATE TABLE `plans` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `price` decimal(8,2) NOT NULL,
  `days` int UNSIGNED NOT NULL,
  `trial_days` int UNSIGNED NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `plans`
--

INSERT INTO `plans` (`id`, `name`, `price`, `days`, `trial_days`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'Monthly', 2.00, 30, 0, 1, '2026-10-05 02:16:49', '2026-10-05 02:16:49'),
(2, 'Yearly', 15.00, 365, 7, 1, '2026-10-05 02:16:50', '2026-10-05 02:16:50');

-- --------------------------------------------------------

--
-- Table structure for table `posts`
--

CREATE TABLE `posts` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `body` text COLLATE utf8mb4_unicode_ci,
  `image_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `visible_to` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'everyone',
  `auto_hidden_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `posts`
--

INSERT INTO `posts` (`id`, `user_id`, `body`, `image_path`, `visible_to`, `auto_hidden_at`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 378, 'Just finished revising the whole biology syllabus 🙌 Who else is starting past papers this week?', 'posts/demo_0.jpg', 'everyone', NULL, '2026-08-31 17:58:38', '2026-08-31 17:58:38', NULL),
(2, 385, 'Tip: make flashcards for every formula in physics. Saved me so much time before the mock exam.', NULL, 'everyone', NULL, '2026-08-27 07:56:40', '2026-08-27 07:56:40', NULL),
(3, 392, 'Study group at the library tomorrow after Asr. Chemistry acids & bases. Everyone welcome!', 'posts/demo_20.jpg', 'everyone', NULL, '2026-09-10 17:16:40', '2026-09-10 17:16:40', NULL),
(4, 399, 'Does anyone have good notes on the Somali independence chapter? Mine are a mess 😅', NULL, 'everyone', NULL, '2026-09-26 01:50:41', '2026-09-26 01:50:41', NULL),
(5, 376, 'My desk setup for the exam season. Coffee, notes, and zero distractions.', 'posts/demo_40.jpg', 'everyone', NULL, '2026-09-10 13:24:41', '2026-09-10 13:24:41', NULL),
(6, 383, '30 days until the national exam. We can do this 💪', NULL, 'everyone', NULL, '2026-08-27 15:03:44', '2026-08-27 15:03:44', NULL),
(7, 390, 'Finally understood the quadratic formula after watching it explained three different ways.', 'posts/demo_60.jpg', 'just_me', NULL, '2026-08-25 17:21:44', '2026-08-25 17:21:44', NULL),
(8, 397, 'Reminder: take breaks! 25 minutes study, 5 minutes rest. It actually works.', NULL, 'everyone', NULL, '2026-10-04 20:38:46', '2026-10-04 20:38:46', NULL),
(9, 404, 'Shared my Cell Biology set, go check it out and tell me if I missed anything.', 'posts/demo_80.jpg', 'everyone', NULL, '2026-09-25 20:02:46', '2026-09-25 20:02:46', NULL),
(10, 381, 'Early morning revision hits different ☀️', NULL, 'people_with_link', NULL, '2026-09-29 18:53:47', '2026-09-29 18:53:47', NULL),
(11, 388, 'Which is harder for you: chemistry or physics? I think chemistry.', 'posts/demo_100.jpg', 'everyone', NULL, '2026-10-02 14:21:47', '2026-10-02 14:21:47', NULL),
(12, 395, 'Got 18/20 on the practice test today. Flashcards are the secret 🔥', NULL, 'everyone', NULL, '2026-09-13 06:31:55', '2026-09-13 06:31:55', NULL),
(13, 402, 'Anyone else struggling with English vocabulary? Let\'s quiz each other.', 'posts/demo_120.jpg', 'everyone', NULL, '2026-09-13 19:24:55', '2026-09-13 19:24:55', NULL),
(14, 379, 'Beautiful evening to finish the geography chapter.', NULL, 'everyone', NULL, '2026-09-16 13:46:13', '2026-09-16 13:46:13', NULL),
(15, 386, 'Past paper 2019 was so much harder than 2020. Be ready!', 'posts/demo_140.jpg', 'everyone', NULL, '2026-10-03 17:50:13', '2026-10-03 17:50:13', NULL),
(16, 393, 'Made a new set for Islamic Studies. Short but covers the basics.', NULL, 'everyone', NULL, '2026-10-09 11:55:17', '2026-10-09 11:55:17', NULL),
(17, 400, 'Library is full today, everyone is serious now 📚', 'posts/demo_160.jpg', 'everyone', NULL, '2026-09-04 03:26:17', '2026-09-04 03:26:17', NULL),
(18, 377, 'Maths tip: write the formula first, then plug in the numbers. Fewer silly mistakes.', NULL, 'everyone', NULL, '2026-10-03 19:20:19', '2026-10-03 19:20:19', NULL),
(19, 384, 'Group photo from our study circle last weekend!', 'posts/demo_180.jpg', 'everyone', NULL, '2026-09-14 12:20:19', '2026-09-14 12:20:19', NULL),
(20, 391, 'Good luck to everyone sitting exams this month. Kulligeen waan guuleysan doonnaa 🤲', NULL, 'just_me', NULL, '2026-10-08 21:16:23', '2026-10-08 21:16:23', NULL),
(21, 398, 'Genetics finally makes sense. Dominant vs recessive is easy once you draw the Punnett square.', 'posts/demo_200.jpg', 'everyone', NULL, '2026-09-20 19:50:23', '2026-09-20 19:50:23', NULL),
(22, 375, 'Who wants to start a WhatsApp group for Form 4 maths?', NULL, 'everyone', NULL, '2026-09-18 15:26:27', '2026-09-18 15:26:27', NULL),
(23, 382, 'Revision snack of the day: dates and tea ☕', 'posts/demo_220.jpg', 'everyone', NULL, '2026-09-06 19:56:27', '2026-09-06 19:56:27', NULL),
(24, 389, 'Tried the Pomodoro method for a week. 10/10 would recommend.', NULL, 'everyone', NULL, '2026-09-18 04:17:28', '2026-09-18 04:17:28', NULL),
(25, 396, 'Electricity chapter is tough. Series vs parallel circuits trips me up every time.', 'posts/demo_240.jpg', 'everyone', NULL, '2026-10-10 03:26:28', '2026-10-10 03:26:28', NULL),
(26, 403, 'Don\'t forget: past papers are the best teachers.', NULL, 'everyone', NULL, '2026-09-29 05:02:32', '2026-09-29 05:02:32', NULL),
(27, 380, 'Just made a set on World War II, 5 key facts you must know.', 'posts/demo_260.jpg', 'people_with_link', NULL, '2026-09-04 02:40:32', '2026-09-04 02:40:32', NULL),
(28, 387, 'Anyone know a good way to memorise the periodic table? I\'m on element 12 😂', NULL, 'everyone', NULL, '2026-10-05 01:03:36', '2026-10-05 01:03:36', NULL),
(29, 394, 'Sunset walk after a long day of accounting revision.', 'posts/demo_280.jpg', 'everyone', NULL, '2026-09-20 19:22:36', '2026-09-20 19:22:36', NULL),
(30, 401, 'Teacher said this year\'s exam will focus on algebra. Practice, practice, practice!', NULL, 'everyone', NULL, '2026-09-23 13:13:38', '2026-09-23 13:13:38', NULL),
(31, 378, 'Studying with friends > studying alone. Change my mind.', 'posts/demo_300.jpg', 'everyone', NULL, '2026-10-06 23:41:38', '2026-10-06 23:41:38', NULL),
(32, 385, 'Finished all my English grammar flashcards. Onto literature next.', NULL, 'everyone', NULL, '2026-09-30 22:46:41', '2026-09-30 22:46:41', NULL),
(33, 392, 'My notes for the ecology chapter. Food chains everywhere 🌿', 'posts/demo_320.jpg', 'just_me', NULL, '2026-09-07 12:10:41', '2026-09-07 12:10:41', NULL),
(34, 399, 'Can someone explain refraction in simple words?', NULL, 'everyone', NULL, '2026-09-17 09:13:44', '2026-09-17 09:13:44', NULL),
(35, 376, 'Alhamdulillah, got my mock exam results back. Hard work pays off!', 'posts/demo_340.jpg', 'everyone', NULL, '2026-09-19 05:36:44', '2026-09-19 05:36:44', NULL),
(36, 383, 'Morning motivation: small progress every day adds up.', NULL, 'everyone', NULL, '2026-09-08 08:49:47', '2026-09-08 08:49:47', NULL),
(37, 390, 'Who else studies better at night? 🌙', 'posts/demo_360.jpg', 'everyone', NULL, '2026-09-12 20:14:47', '2026-09-12 20:14:47', NULL),
(38, 397, 'New set: Africa capitals. Test yourself!', NULL, 'everyone', NULL, '2026-09-13 01:26:52', '2026-09-13 01:26:52', NULL),
(39, 404, 'The statistics chapter is surprisingly fun. Mean, median, mode 🎯', 'posts/demo_380.jpg', 'everyone', NULL, '2026-10-08 04:56:52', '2026-10-08 04:56:52', NULL),
(40, 381, 'Remember to sleep well before the exam. Your brain needs it.', NULL, 'everyone', NULL, '2026-09-13 20:24:58', '2026-09-13 20:24:58', NULL),
(41, 386, NULL, 'posts/demo_10100.jpg', 'everyone', NULL, '2026-10-09 12:39:17', '2026-10-09 12:39:17', NULL),
(42, 397, NULL, 'posts/demo_10200.jpg', 'everyone', NULL, '2026-10-05 03:04:26', '2026-10-05 03:04:26', NULL),
(43, 378, NULL, 'posts/demo_10300.jpg', 'everyone', NULL, '2026-10-01 20:48:28', '2026-10-01 20:48:28', NULL),
(44, 389, NULL, 'posts/demo_10400.jpg', 'everyone', NULL, '2026-10-06 17:09:44', '2026-10-06 17:09:44', NULL),
(45, 400, NULL, 'posts/demo_10500.jpg', 'everyone', NULL, '2026-09-19 19:56:46', '2026-09-19 19:56:46', NULL),
(46, 381, NULL, 'posts/demo_10600.jpg', 'everyone', NULL, '2026-09-14 19:05:51', '2026-09-14 19:05:51', NULL),
(47, 314, 'Just made my first Ilays set — Biology cells. Tell me what you think! 🧬', NULL, 'everyone', NULL, '2026-10-07 12:19:51', '2026-10-07 12:19:51', NULL),
(48, 314, 'Anyone else revising for the national exam this month? Let’s study together 📚', NULL, 'everyone', NULL, '2026-10-08 12:19:51', '2026-10-08 12:19:51', NULL),
(49, 314, 'Tip: study 20 minutes, rest 5. My flashcards finally stick!', NULL, 'everyone', NULL, '2026-10-09 12:19:51', '2026-10-09 12:19:51', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `post_images`
--

CREATE TABLE `post_images` (
  `id` bigint UNSIGNED NOT NULL,
  `post_id` bigint UNSIGNED NOT NULL,
  `path` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `position` tinyint UNSIGNED NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `post_images`
--

INSERT INTO `post_images` (`id`, `post_id`, `path`, `position`, `created_at`, `updated_at`) VALUES
(1, 1, 'posts/demo_0.jpg', 0, '2026-10-10 17:17:40', '2026-10-10 17:17:40'),
(2, 3, 'posts/demo_20.jpg', 0, '2026-10-10 17:17:41', '2026-10-10 17:17:41'),
(3, 5, 'posts/demo_40.jpg', 0, '2026-10-10 17:17:44', '2026-10-10 17:17:44'),
(4, 5, 'posts/demo_41.jpg', 1, '2026-10-10 17:17:44', '2026-10-10 17:17:44'),
(5, 7, 'posts/demo_60.jpg', 0, '2026-10-10 17:17:46', '2026-10-10 17:17:46'),
(6, 7, 'posts/demo_61.jpg', 1, '2026-10-10 17:17:46', '2026-10-10 17:17:46'),
(7, 9, 'posts/demo_80.jpg', 0, '2026-10-10 17:17:47', '2026-10-10 17:17:47'),
(8, 11, 'posts/demo_100.jpg', 0, '2026-10-10 17:17:55', '2026-10-10 17:17:55'),
(9, 11, 'posts/demo_101.jpg', 1, '2026-10-10 17:17:55', '2026-10-10 17:17:55'),
(10, 13, 'posts/demo_120.jpg', 0, '2026-10-10 17:18:13', '2026-10-10 17:18:13'),
(11, 13, 'posts/demo_121.jpg', 1, '2026-10-10 17:18:13', '2026-10-10 17:18:13'),
(12, 13, 'posts/demo_122.jpg', 2, '2026-10-10 17:18:13', '2026-10-10 17:18:13'),
(13, 15, 'posts/demo_140.jpg', 0, '2026-10-10 17:18:17', '2026-10-10 17:18:17'),
(14, 15, 'posts/demo_141.jpg', 1, '2026-10-10 17:18:17', '2026-10-10 17:18:17'),
(15, 15, 'posts/demo_142.jpg', 2, '2026-10-10 17:18:17', '2026-10-10 17:18:17'),
(16, 17, 'posts/demo_160.jpg', 0, '2026-10-10 17:18:19', '2026-10-10 17:18:19'),
(17, 17, 'posts/demo_161.jpg', 1, '2026-10-10 17:18:19', '2026-10-10 17:18:19'),
(18, 19, 'posts/demo_180.jpg', 0, '2026-10-10 17:18:23', '2026-10-10 17:18:23'),
(19, 19, 'posts/demo_181.jpg', 1, '2026-10-10 17:18:23', '2026-10-10 17:18:23'),
(20, 19, 'posts/demo_182.jpg', 2, '2026-10-10 17:18:23', '2026-10-10 17:18:23'),
(21, 21, 'posts/demo_200.jpg', 0, '2026-10-10 17:18:27', '2026-10-10 17:18:27'),
(22, 21, 'posts/demo_201.jpg', 1, '2026-10-10 17:18:27', '2026-10-10 17:18:27'),
(23, 21, 'posts/demo_202.jpg', 2, '2026-10-10 17:18:27', '2026-10-10 17:18:27'),
(24, 23, 'posts/demo_220.jpg', 0, '2026-10-10 17:18:28', '2026-10-10 17:18:28'),
(25, 25, 'posts/demo_240.jpg', 0, '2026-10-10 17:18:32', '2026-10-10 17:18:32'),
(26, 25, 'posts/demo_241.jpg', 1, '2026-10-10 17:18:32', '2026-10-10 17:18:32'),
(27, 25, 'posts/demo_242.jpg', 2, '2026-10-10 17:18:32', '2026-10-10 17:18:32'),
(28, 27, 'posts/demo_260.jpg', 0, '2026-10-10 17:18:36', '2026-10-10 17:18:36'),
(29, 27, 'posts/demo_261.jpg', 1, '2026-10-10 17:18:36', '2026-10-10 17:18:36'),
(30, 27, 'posts/demo_262.jpg', 2, '2026-10-10 17:18:36', '2026-10-10 17:18:36'),
(31, 29, 'posts/demo_280.jpg', 0, '2026-10-10 17:18:38', '2026-10-10 17:18:38'),
(32, 31, 'posts/demo_300.jpg', 0, '2026-10-10 17:18:41', '2026-10-10 17:18:41'),
(33, 31, 'posts/demo_301.jpg', 1, '2026-10-10 17:18:41', '2026-10-10 17:18:41'),
(34, 31, 'posts/demo_302.jpg', 2, '2026-10-10 17:18:41', '2026-10-10 17:18:41'),
(35, 33, 'posts/demo_320.jpg', 0, '2026-10-10 17:18:44', '2026-10-10 17:18:44'),
(36, 33, 'posts/demo_321.jpg', 1, '2026-10-10 17:18:44', '2026-10-10 17:18:44'),
(37, 35, 'posts/demo_340.jpg', 0, '2026-10-10 17:18:47', '2026-10-10 17:18:47'),
(38, 35, 'posts/demo_341.jpg', 1, '2026-10-10 17:18:47', '2026-10-10 17:18:47'),
(39, 35, 'posts/demo_342.jpg', 2, '2026-10-10 17:18:47', '2026-10-10 17:18:47'),
(40, 37, 'posts/demo_360.jpg', 0, '2026-10-10 17:18:52', '2026-10-10 17:18:52'),
(41, 37, 'posts/demo_361.jpg', 1, '2026-10-10 17:18:52', '2026-10-10 17:18:52'),
(42, 37, 'posts/demo_362.jpg', 2, '2026-10-10 17:18:52', '2026-10-10 17:18:52'),
(43, 39, 'posts/demo_380.jpg', 0, '2026-10-10 17:18:58', '2026-10-10 17:18:58'),
(44, 39, 'posts/demo_381.jpg', 1, '2026-10-10 17:18:58', '2026-10-10 17:18:58'),
(45, 39, 'posts/demo_382.jpg', 2, '2026-10-10 17:18:58', '2026-10-10 17:18:58'),
(46, 41, 'posts/demo_10100.jpg', 0, '2026-10-10 17:19:17', '2026-10-10 17:19:17'),
(47, 41, 'posts/demo_10101.jpg', 1, '2026-10-10 17:19:17', '2026-10-10 17:19:17'),
(48, 41, 'posts/demo_10102.jpg', 2, '2026-10-10 17:19:17', '2026-10-10 17:19:17'),
(49, 41, 'posts/demo_10103.jpg', 3, '2026-10-10 17:19:17', '2026-10-10 17:19:17'),
(50, 42, 'posts/demo_10200.jpg', 0, '2026-10-10 17:19:26', '2026-10-10 17:19:26'),
(51, 43, 'posts/demo_10300.jpg', 0, '2026-10-10 17:19:28', '2026-10-10 17:19:28'),
(52, 44, 'posts/demo_10400.jpg', 0, '2026-10-10 17:19:44', '2026-10-10 17:19:44'),
(53, 44, 'posts/demo_10401.jpg', 1, '2026-10-10 17:19:44', '2026-10-10 17:19:44'),
(54, 44, 'posts/demo_10402.jpg', 2, '2026-10-10 17:19:44', '2026-10-10 17:19:44'),
(55, 44, 'posts/demo_10403.jpg', 3, '2026-10-10 17:19:44', '2026-10-10 17:19:44'),
(56, 45, 'posts/demo_10500.jpg', 0, '2026-10-10 17:19:46', '2026-10-10 17:19:46'),
(57, 46, 'posts/demo_10600.jpg', 0, '2026-10-10 17:19:51', '2026-10-10 17:19:51'),
(58, 46, 'posts/demo_10601.jpg', 1, '2026-10-10 17:19:51', '2026-10-10 17:19:51'),
(59, 46, 'posts/demo_10602.jpg', 2, '2026-10-10 17:19:51', '2026-10-10 17:19:51'),
(60, 46, 'posts/demo_10603.jpg', 3, '2026-10-10 17:19:51', '2026-10-10 17:19:51');

-- --------------------------------------------------------

--
-- Table structure for table `post_likes`
--

CREATE TABLE `post_likes` (
  `id` bigint UNSIGNED NOT NULL,
  `post_id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `post_likes`
--

INSERT INTO `post_likes` (`id`, `post_id`, `user_id`, `created_at`, `updated_at`) VALUES
(1, 1, 401, '2026-09-01 14:40:38', '2026-09-01 14:40:38'),
(2, 1, 398, '2026-08-31 22:45:38', '2026-08-31 22:45:38'),
(3, 1, 376, '2026-09-02 07:27:38', '2026-09-02 07:27:38'),
(4, 1, 375, '2026-09-02 14:13:38', '2026-09-02 14:13:38'),
(5, 1, 383, '2026-09-01 00:31:38', '2026-09-01 00:31:38'),
(6, 1, 391, '2026-08-31 19:34:38', '2026-08-31 19:34:38'),
(7, 1, 392, '2026-09-02 04:01:38', '2026-09-02 04:01:38'),
(8, 2, 404, '2026-08-28 03:10:40', '2026-08-28 03:10:40'),
(9, 2, 388, '2026-08-29 03:12:40', '2026-08-29 03:12:40'),
(10, 2, 381, '2026-08-28 15:49:40', '2026-08-28 15:49:40'),
(11, 2, 402, '2026-08-28 08:17:40', '2026-08-28 08:17:40'),
(12, 2, 389, '2026-08-28 20:05:40', '2026-08-28 20:05:40'),
(13, 2, 390, '2026-08-28 19:27:40', '2026-08-28 19:27:40'),
(14, 3, 377, '2026-09-12 06:23:40', '2026-09-12 06:23:40'),
(15, 3, 400, '2026-09-11 02:53:40', '2026-09-11 02:53:40'),
(16, 4, 393, '2026-09-27 17:57:41', '2026-09-27 17:57:41'),
(17, 4, 375, '2026-09-27 22:04:41', '2026-09-27 22:04:41'),
(18, 4, 402, '2026-09-26 11:02:41', '2026-09-26 11:02:41'),
(19, 4, 397, '2026-09-27 00:00:41', '2026-09-27 00:00:41'),
(20, 5, 390, '2026-09-12 02:10:41', '2026-09-12 02:10:41'),
(21, 6, 388, '2026-08-29 12:42:44', '2026-08-29 12:42:44'),
(22, 6, 382, '2026-08-28 17:13:44', '2026-08-28 17:13:44'),
(23, 6, 385, '2026-08-29 12:23:44', '2026-08-29 12:23:44'),
(24, 6, 381, '2026-08-27 20:01:44', '2026-08-27 20:01:44'),
(25, 6, 395, '2026-08-28 21:38:44', '2026-08-28 21:38:44'),
(26, 6, 401, '2026-08-28 03:00:44', '2026-08-28 03:00:44'),
(27, 6, 403, '2026-08-27 22:53:44', '2026-08-27 22:53:44'),
(28, 8, 387, '2026-10-06 01:41:46', '2026-10-06 01:41:46'),
(29, 8, 383, '2026-10-06 02:03:46', '2026-10-06 02:03:46'),
(30, 8, 389, '2026-10-06 17:24:46', '2026-10-06 17:24:46'),
(31, 8, 403, '2026-10-06 20:03:46', '2026-10-06 20:03:46'),
(32, 8, 399, '2026-10-04 21:36:46', '2026-10-04 21:36:46'),
(33, 8, 400, '2026-10-05 14:01:46', '2026-10-05 14:01:46'),
(34, 8, 392, '2026-10-06 19:38:46', '2026-10-06 19:38:46'),
(35, 8, 386, '2026-10-06 14:27:46', '2026-10-06 14:27:46'),
(36, 8, 395, '2026-10-06 09:28:46', '2026-10-06 09:28:46'),
(37, 9, 379, '2026-09-26 12:51:46', '2026-09-26 12:51:46'),
(38, 9, 402, '2026-09-27 08:40:46', '2026-09-27 08:40:46'),
(39, 9, 378, '2026-09-27 12:51:46', '2026-09-27 12:51:46'),
(40, 9, 388, '2026-09-27 11:05:46', '2026-09-27 11:05:46'),
(41, 10, 385, '2026-10-01 03:55:47', '2026-10-01 03:55:47'),
(42, 10, 396, '2026-10-01 15:07:47', '2026-10-01 15:07:47'),
(43, 10, 395, '2026-09-30 16:03:47', '2026-09-30 16:03:47'),
(44, 10, 382, '2026-09-30 20:22:47', '2026-09-30 20:22:47'),
(45, 10, 393, '2026-09-30 01:56:47', '2026-09-30 01:56:47'),
(46, 10, 379, '2026-09-30 17:40:47', '2026-09-30 17:40:47'),
(47, 10, 404, '2026-10-01 02:39:47', '2026-10-01 02:39:47'),
(48, 10, 387, '2026-09-29 22:19:47', '2026-09-29 22:19:47'),
(49, 10, 380, '2026-09-30 09:01:47', '2026-09-30 09:01:47'),
(50, 10, 376, '2026-10-01 04:17:47', '2026-10-01 04:17:47'),
(51, 10, 383, '2026-09-29 19:24:47', '2026-09-29 19:24:47'),
(52, 10, 390, '2026-09-30 18:23:47', '2026-09-30 18:23:47'),
(53, 10, 397, '2026-09-30 03:56:47', '2026-09-30 03:56:47'),
(54, 11, 379, '2026-10-02 14:31:47', '2026-10-02 14:31:47'),
(55, 11, 397, '2026-10-03 18:45:47', '2026-10-03 18:45:47'),
(56, 11, 382, '2026-10-03 18:21:47', '2026-10-03 18:21:47'),
(57, 12, 390, '2026-09-14 13:29:55', '2026-09-14 13:29:55'),
(58, 12, 388, '2026-09-14 15:54:55', '2026-09-14 15:54:55'),
(59, 13, 391, '2026-09-14 02:55:55', '2026-09-14 02:55:55'),
(60, 13, 376, '2026-09-15 16:05:55', '2026-09-15 16:05:55'),
(61, 13, 382, '2026-09-14 21:52:55', '2026-09-14 21:52:55'),
(62, 13, 387, '2026-09-14 09:21:55', '2026-09-14 09:21:55'),
(63, 13, 383, '2026-09-14 14:50:55', '2026-09-14 14:50:55'),
(64, 13, 401, '2026-09-14 12:40:55', '2026-09-14 12:40:55'),
(65, 15, 384, '2026-10-04 08:29:13', '2026-10-04 08:29:13'),
(66, 15, 387, '2026-10-05 09:09:13', '2026-10-05 09:09:13'),
(67, 15, 401, '2026-10-04 13:40:13', '2026-10-04 13:40:13'),
(68, 15, 404, '2026-10-04 03:24:13', '2026-10-04 03:24:13'),
(69, 15, 396, '2026-10-04 19:19:13', '2026-10-04 19:19:13'),
(70, 15, 385, '2026-10-05 00:02:13', '2026-10-05 00:02:13'),
(71, 15, 403, '2026-10-04 14:17:13', '2026-10-04 14:17:13'),
(72, 15, 399, '2026-10-04 02:32:13', '2026-10-04 02:32:13'),
(73, 15, 394, '2026-10-04 20:00:13', '2026-10-04 20:00:13'),
(74, 15, 393, '2026-10-04 08:43:13', '2026-10-04 08:43:13'),
(75, 15, 389, '2026-10-04 07:05:13', '2026-10-04 07:05:13'),
(76, 15, 377, '2026-10-05 17:00:13', '2026-10-05 17:00:13'),
(77, 15, 375, '2026-10-04 01:30:13', '2026-10-04 01:30:13'),
(78, 15, 390, '2026-10-04 20:26:13', '2026-10-04 20:26:13'),
(79, 15, 378, '2026-10-04 03:42:13', '2026-10-04 03:42:13'),
(80, 15, 397, '2026-10-05 10:19:13', '2026-10-05 10:19:13'),
(81, 15, 398, '2026-10-05 07:17:13', '2026-10-05 07:17:13'),
(82, 15, 382, '2026-10-04 03:03:13', '2026-10-04 03:03:13'),
(83, 15, 388, '2026-10-04 17:06:13', '2026-10-04 17:06:13'),
(84, 15, 402, '2026-10-03 17:58:13', '2026-10-03 17:58:13'),
(85, 15, 392, '2026-10-03 19:50:13', '2026-10-03 19:50:13'),
(86, 15, 395, '2026-10-04 03:57:13', '2026-10-04 03:57:13'),
(87, 15, 379, '2026-10-05 11:48:13', '2026-10-05 11:48:13'),
(88, 15, 400, '2026-10-04 14:26:13', '2026-10-04 14:26:13'),
(89, 16, 395, '2026-10-10 03:26:17', '2026-10-10 03:26:17'),
(90, 16, 394, '2026-10-10 11:47:17', '2026-10-10 11:47:17'),
(91, 17, 375, '2026-09-04 13:15:17', '2026-09-04 13:15:17'),
(92, 17, 393, '2026-09-05 08:49:17', '2026-09-05 08:49:17'),
(93, 18, 401, '2026-10-04 20:41:19', '2026-10-04 20:41:19'),
(94, 18, 379, '2026-10-05 09:53:19', '2026-10-05 09:53:19'),
(95, 19, 375, '2026-09-15 08:56:19', '2026-09-15 08:56:19'),
(96, 19, 394, '2026-09-16 05:32:19', '2026-09-16 05:32:19'),
(97, 19, 403, '2026-09-16 07:53:19', '2026-09-16 07:53:19'),
(98, 19, 390, '2026-09-16 04:41:19', '2026-09-16 04:41:19'),
(99, 19, 393, '2026-09-15 23:56:19', '2026-09-15 23:56:19'),
(100, 19, 378, '2026-09-15 01:48:19', '2026-09-15 01:48:19'),
(101, 19, 395, '2026-09-14 17:34:19', '2026-09-14 17:34:19'),
(102, 19, 385, '2026-09-15 01:47:19', '2026-09-15 01:47:19'),
(103, 19, 389, '2026-09-15 18:37:19', '2026-09-15 18:37:19'),
(104, 19, 398, '2026-09-16 07:10:19', '2026-09-16 07:10:19'),
(105, 19, 396, '2026-09-16 04:30:19', '2026-09-16 04:30:19'),
(106, 21, 402, '2026-09-21 21:30:23', '2026-09-21 21:30:23'),
(107, 21, 380, '2026-09-20 20:14:23', '2026-09-20 20:14:23'),
(108, 21, 387, '2026-09-21 02:15:23', '2026-09-21 02:15:23'),
(109, 21, 381, '2026-09-21 08:30:23', '2026-09-21 08:30:23'),
(110, 22, 397, '2026-09-20 02:46:27', '2026-09-20 02:46:27'),
(111, 22, 379, '2026-09-19 02:02:27', '2026-09-19 02:02:27'),
(112, 23, 377, '2026-09-07 20:58:27', '2026-09-07 20:58:27'),
(113, 23, 387, '2026-09-08 14:10:27', '2026-09-08 14:10:27'),
(114, 23, 386, '2026-09-06 21:19:27', '2026-09-06 21:19:27'),
(115, 23, 399, '2026-09-07 07:38:27', '2026-09-07 07:38:27'),
(116, 23, 375, '2026-09-08 13:13:27', '2026-09-08 13:13:27'),
(117, 23, 383, '2026-09-08 04:15:27', '2026-09-08 04:15:27'),
(118, 23, 392, '2026-09-08 04:40:27', '2026-09-08 04:40:27'),
(119, 24, 400, '2026-09-19 10:26:28', '2026-09-19 10:26:28'),
(120, 24, 403, '2026-09-19 14:26:28', '2026-09-19 14:26:28'),
(121, 24, 399, '2026-09-19 00:28:28', '2026-09-19 00:28:28'),
(122, 27, 400, '2026-09-05 10:49:32', '2026-09-05 10:49:32'),
(123, 27, 384, '2026-09-04 21:28:32', '2026-09-04 21:28:32'),
(124, 27, 385, '2026-09-04 04:19:32', '2026-09-04 04:19:32'),
(125, 27, 399, '2026-09-04 18:31:32', '2026-09-04 18:31:32'),
(126, 27, 382, '2026-09-05 13:08:32', '2026-09-05 13:08:32'),
(127, 28, 400, '2026-10-06 01:11:36', '2026-10-06 01:11:36'),
(128, 28, 386, '2026-10-05 07:56:36', '2026-10-05 07:56:36'),
(129, 28, 383, '2026-10-05 05:46:36', '2026-10-05 05:46:36'),
(130, 28, 398, '2026-10-06 06:32:36', '2026-10-06 06:32:36'),
(131, 29, 404, '2026-09-21 20:10:36', '2026-09-21 20:10:36'),
(132, 29, 379, '2026-09-21 19:52:36', '2026-09-21 19:52:36'),
(133, 30, 392, '2026-09-25 08:03:38', '2026-09-25 08:03:38'),
(134, 31, 387, '2026-10-08 02:02:38', '2026-10-08 02:02:38'),
(135, 31, 389, '2026-10-08 05:42:38', '2026-10-08 05:42:38'),
(136, 31, 400, '2026-10-08 02:16:38', '2026-10-08 02:16:38'),
(137, 31, 385, '2026-10-07 22:38:38', '2026-10-07 22:38:38'),
(138, 31, 402, '2026-10-08 21:41:38', '2026-10-08 21:41:38'),
(139, 31, 381, '2026-10-08 20:11:38', '2026-10-08 20:11:38'),
(140, 31, 398, '2026-10-07 00:18:38', '2026-10-07 00:18:38'),
(141, 32, 379, '2026-09-30 23:39:41', '2026-09-30 23:39:41'),
(142, 32, 380, '2026-10-02 06:41:41', '2026-10-02 06:41:41'),
(143, 32, 386, '2026-10-01 08:40:41', '2026-10-01 08:40:41'),
(144, 32, 376, '2026-10-01 15:14:41', '2026-10-01 15:14:41'),
(145, 32, 377, '2026-10-02 04:24:41', '2026-10-02 04:24:41'),
(146, 32, 396, '2026-10-02 02:44:41', '2026-10-02 02:44:41'),
(147, 34, 392, '2026-09-17 10:34:44', '2026-09-17 10:34:44'),
(148, 34, 387, '2026-09-18 00:52:44', '2026-09-18 00:52:44'),
(149, 34, 394, '2026-09-18 17:47:44', '2026-09-18 17:47:44'),
(150, 34, 381, '2026-09-19 04:35:44', '2026-09-19 04:35:44'),
(151, 34, 377, '2026-09-18 06:22:44', '2026-09-18 06:22:44'),
(152, 34, 393, '2026-09-17 22:26:44', '2026-09-17 22:26:44'),
(153, 34, 383, '2026-09-17 10:44:44', '2026-09-17 10:44:44'),
(154, 34, 391, '2026-09-17 18:09:44', '2026-09-17 18:09:44'),
(155, 35, 403, '2026-09-20 20:06:44', '2026-09-20 20:06:44'),
(156, 35, 380, '2026-09-19 19:19:44', '2026-09-19 19:19:44'),
(157, 35, 399, '2026-09-20 06:05:44', '2026-09-20 06:05:44'),
(158, 36, 380, '2026-09-10 00:49:47', '2026-09-10 00:49:47'),
(159, 36, 375, '2026-09-10 06:51:47', '2026-09-10 06:51:47'),
(160, 37, 402, '2026-09-14 16:25:47', '2026-09-14 16:25:47'),
(161, 37, 399, '2026-09-13 13:15:47', '2026-09-13 13:15:47'),
(162, 37, 376, '2026-09-14 04:58:47', '2026-09-14 04:58:47'),
(163, 37, 404, '2026-09-13 16:38:47', '2026-09-13 16:38:47'),
(164, 37, 395, '2026-09-14 19:49:47', '2026-09-14 19:49:47'),
(165, 38, 401, '2026-09-13 21:37:52', '2026-09-13 21:37:52'),
(166, 38, 391, '2026-09-13 23:21:52', '2026-09-13 23:21:52'),
(167, 38, 403, '2026-09-14 07:58:52', '2026-09-14 07:58:52'),
(168, 38, 402, '2026-09-13 07:58:52', '2026-09-13 07:58:52'),
(169, 38, 381, '2026-09-13 20:40:52', '2026-09-13 20:40:52'),
(170, 38, 380, '2026-09-14 23:48:52', '2026-09-14 23:48:52'),
(171, 38, 393, '2026-09-13 12:22:52', '2026-09-13 12:22:52'),
(172, 38, 375, '2026-09-13 12:27:52', '2026-09-13 12:27:52'),
(173, 38, 385, '2026-09-14 20:16:52', '2026-09-14 20:16:52'),
(174, 38, 404, '2026-09-14 14:12:52', '2026-09-14 14:12:52'),
(175, 38, 379, '2026-09-14 21:45:52', '2026-09-14 21:45:52'),
(176, 38, 387, '2026-09-14 14:59:52', '2026-09-14 14:59:52'),
(177, 38, 382, '2026-09-15 00:02:52', '2026-09-15 00:02:52'),
(178, 38, 390, '2026-09-15 00:54:52', '2026-09-15 00:54:52'),
(179, 38, 377, '2026-09-14 21:48:52', '2026-09-14 21:48:52'),
(180, 38, 376, '2026-09-13 16:06:52', '2026-09-13 16:06:52'),
(181, 38, 389, '2026-09-13 12:49:52', '2026-09-13 12:49:52'),
(182, 38, 394, '2026-09-13 20:10:52', '2026-09-13 20:10:52'),
(183, 38, 386, '2026-09-14 08:01:52', '2026-09-14 08:01:52'),
(184, 38, 388, '2026-09-13 21:12:52', '2026-09-13 21:12:52'),
(185, 38, 396, '2026-09-14 20:45:52', '2026-09-14 20:45:52'),
(186, 38, 399, '2026-09-14 15:24:52', '2026-09-14 15:24:52'),
(187, 38, 384, '2026-09-13 11:51:52', '2026-09-13 11:51:52'),
(188, 38, 378, '2026-09-13 10:48:52', '2026-09-13 10:48:52'),
(189, 39, 389, '2026-10-08 13:50:52', '2026-10-08 13:50:52'),
(190, 39, 392, '2026-10-08 20:23:52', '2026-10-08 20:23:52'),
(191, 39, 402, '2026-10-09 13:19:52', '2026-10-09 13:19:52'),
(192, 39, 397, '2026-10-09 23:51:52', '2026-10-09 23:51:52'),
(193, 39, 394, '2026-10-09 04:49:52', '2026-10-09 04:49:52'),
(194, 39, 386, '2026-10-10 00:17:52', '2026-10-10 00:17:52'),
(195, 39, 384, '2026-10-08 17:55:52', '2026-10-08 17:55:52'),
(196, 39, 380, '2026-10-09 05:24:52', '2026-10-09 05:24:52'),
(197, 40, 394, '2026-09-13 22:56:58', '2026-09-13 22:56:58'),
(198, 40, 396, '2026-09-14 01:46:58', '2026-09-14 01:46:58'),
(199, 40, 385, '2026-09-15 16:56:58', '2026-09-15 16:56:58'),
(200, 40, 388, '2026-09-14 23:26:58', '2026-09-14 23:26:58'),
(201, 40, 378, '2026-09-15 04:21:58', '2026-09-15 04:21:58'),
(202, 42, 377, '2026-10-05 15:21:26', '2026-10-05 15:21:26'),
(203, 42, 391, '2026-10-05 19:33:26', '2026-10-05 19:33:26'),
(204, 42, 376, '2026-10-06 15:05:26', '2026-10-06 15:05:26'),
(205, 42, 383, '2026-10-06 02:32:26', '2026-10-06 02:32:26'),
(206, 42, 389, '2026-10-05 13:04:26', '2026-10-05 13:04:26'),
(207, 42, 380, '2026-10-06 03:27:26', '2026-10-06 03:27:26'),
(208, 42, 404, '2026-10-05 03:31:26', '2026-10-05 03:31:26'),
(209, 43, 377, '2026-10-02 07:44:28', '2026-10-02 07:44:28'),
(210, 43, 391, '2026-10-02 04:30:28', '2026-10-02 04:30:28'),
(211, 43, 383, '2026-10-03 05:51:28', '2026-10-03 05:51:28'),
(212, 43, 400, '2026-10-02 07:11:28', '2026-10-02 07:11:28'),
(213, 44, 384, '2026-10-07 06:30:44', '2026-10-07 06:30:44'),
(214, 44, 377, '2026-10-07 03:54:44', '2026-10-07 03:54:44'),
(215, 44, 404, '2026-10-08 02:17:44', '2026-10-08 02:17:44'),
(216, 44, 387, '2026-10-08 06:32:44', '2026-10-08 06:32:44'),
(217, 45, 385, '2026-09-21 13:44:46', '2026-09-21 13:44:46'),
(218, 46, 375, '2026-09-16 05:12:51', '2026-09-16 05:12:51'),
(219, 46, 380, '2026-09-15 17:21:51', '2026-09-15 17:21:51'),
(220, 46, 386, '2026-09-14 19:39:51', '2026-09-14 19:39:51'),
(221, 46, 393, '2026-09-14 21:35:51', '2026-09-14 21:35:51'),
(222, 46, 385, '2026-09-15 07:15:51', '2026-09-15 07:15:51'),
(223, 46, 400, '2026-09-15 18:50:51', '2026-09-15 18:50:51'),
(224, 46, 394, '2026-09-15 07:10:51', '2026-09-15 07:10:51'),
(225, 46, 388, '2026-09-15 18:40:51', '2026-09-15 18:40:51'),
(226, 46, 387, '2026-09-14 20:43:51', '2026-09-14 20:43:51'),
(227, 46, 376, '2026-09-15 11:46:51', '2026-09-15 11:46:51'),
(228, 46, 401, '2026-09-15 22:34:51', '2026-09-15 22:34:51'),
(229, 46, 377, '2026-09-15 03:31:51', '2026-09-15 03:31:51'),
(230, 46, 391, '2026-09-15 15:32:51', '2026-09-15 15:32:51'),
(231, 46, 402, '2026-09-14 20:02:51', '2026-09-14 20:02:51'),
(232, 46, 397, '2026-09-14 22:32:51', '2026-09-14 22:32:51'),
(233, 46, 395, '2026-09-15 09:19:51', '2026-09-15 09:19:51'),
(234, 46, 389, '2026-09-15 15:55:51', '2026-09-15 15:55:51'),
(235, 46, 392, '2026-09-15 19:08:51', '2026-09-15 19:08:51'),
(236, 46, 384, '2026-09-15 11:24:51', '2026-09-15 11:24:51'),
(237, 47, 393, '2026-10-07 13:34:51', '2026-10-07 13:34:51'),
(238, 47, 375, '2026-10-08 03:57:51', '2026-10-08 03:57:51'),
(239, 47, 399, '2026-10-08 04:25:51', '2026-10-08 04:25:51'),
(240, 47, 392, '2026-10-07 13:53:51', '2026-10-07 13:53:51'),
(241, 47, 377, '2026-10-08 17:05:51', '2026-10-08 17:05:51'),
(242, 47, 402, '2026-10-08 03:23:51', '2026-10-08 03:23:51'),
(243, 47, 391, '2026-10-07 15:24:51', '2026-10-07 15:24:51'),
(244, 47, 388, '2026-10-07 17:43:51', '2026-10-07 17:43:51'),
(245, 47, 398, '2026-10-07 23:02:51', '2026-10-07 23:02:51'),
(246, 48, 402, '2026-10-09 04:22:51', '2026-10-09 04:22:51'),
(247, 48, 383, '2026-10-09 07:57:51', '2026-10-09 07:57:51'),
(248, 48, 400, '2026-10-09 11:45:51', '2026-10-09 11:45:51'),
(249, 48, 380, '2026-10-08 19:30:51', '2026-10-08 19:30:51'),
(250, 48, 396, '2026-10-09 07:17:51', '2026-10-09 07:17:51'),
(251, 49, 391, '2026-10-10 02:02:51', '2026-10-10 02:02:51'),
(252, 49, 385, '2026-10-10 13:13:51', '2026-10-10 13:13:51'),
(253, 49, 394, '2026-10-10 13:21:51', '2026-10-10 13:21:51'),
(254, 49, 382, '2026-10-10 00:31:51', '2026-10-10 00:31:51');

-- --------------------------------------------------------

--
-- Table structure for table `post_topic`
--

CREATE TABLE `post_topic` (
  `post_id` bigint UNSIGNED NOT NULL,
  `topic_id` bigint UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `post_topic`
--

INSERT INTO `post_topic` (`post_id`, `topic_id`) VALUES
(18, 1),
(47, 1),
(30, 2),
(5, 3),
(8, 3),
(27, 3),
(17, 4),
(30, 4),
(47, 4),
(34, 5),
(16, 8),
(22, 8),
(27, 8),
(34, 8),
(5, 9),
(32, 9),
(36, 9),
(1, 10),
(8, 10),
(9, 10),
(32, 10),
(10, 13),
(31, 13),
(26, 14),
(29, 14),
(33, 14),
(34, 14),
(29, 15),
(33, 15),
(37, 15),
(38, 15),
(49, 15),
(38, 17),
(48, 17),
(10, 18),
(22, 18),
(30, 18),
(26, 21),
(31, 21),
(11, 22),
(32, 22),
(36, 22),
(1, 23),
(2, 23),
(35, 23),
(36, 23),
(47, 23),
(48, 23),
(34, 24),
(18, 25),
(32, 26),
(3, 27),
(4, 27),
(9, 27),
(21, 27),
(35, 27),
(39, 27),
(40, 27),
(25, 28),
(42, 28);

-- --------------------------------------------------------

--
-- Table structure for table `questions`
--

CREATE TABLE `questions` (
  `id` bigint UNSIGNED NOT NULL,
  `collection_id` bigint UNSIGNED NOT NULL,
  `question_text` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `answer_text` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `reports`
--

CREATE TABLE `reports` (
  `id` bigint UNSIGNED NOT NULL,
  `reporter_id` bigint UNSIGNED NOT NULL,
  `reportable_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `reportable_id` bigint UNSIGNED NOT NULL,
  `reason` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `details` text COLLATE utf8mb4_unicode_ci,
  `status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `reviewed_by` bigint UNSIGNED DEFAULT NULL,
  `reviewed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `reports`
--

INSERT INTO `reports` (`id`, `reporter_id`, `reportable_type`, `reportable_id`, `reason`, `details`, `status`, `reviewed_by`, `reviewed_at`, `created_at`, `updated_at`) VALUES
(1, 396, 'App\\Models\\Post', 35, 'inappropriate', 'This looks copied from a textbook.', 'pending', NULL, NULL, '2026-10-10 17:19:51', '2026-10-10 17:19:51'),
(2, 377, 'App\\Models\\Post', 46, 'inappropriate', 'This looks copied from a textbook.', 'dismissed', NULL, '2026-10-09 17:19:59', '2026-10-10 17:19:51', '2026-10-10 17:19:59'),
(3, 396, 'App\\Models\\Post', 46, 'other', NULL, 'pending', NULL, NULL, '2026-10-10 17:19:51', '2026-10-10 17:19:51'),
(4, 395, 'App\\Models\\Post', 24, 'spam', NULL, 'pending', NULL, NULL, '2026-10-10 17:19:51', '2026-10-10 17:19:51'),
(5, 375, 'App\\Models\\Post', 21, 'copyright', 'Not related to studying.', 'pending', NULL, NULL, '2026-10-10 17:19:51', '2026-10-10 17:19:51'),
(6, 387, 'App\\Models\\Post', 21, 'wrong_info', 'Some of the answers are wrong.', 'pending', NULL, NULL, '2026-10-10 17:19:51', '2026-10-10 17:19:51'),
(7, 400, 'App\\Models\\StudySet', 28, 'inappropriate', 'This looks copied from a textbook.', 'pending', NULL, NULL, '2026-10-10 17:19:51', '2026-10-10 17:19:51'),
(8, 402, 'App\\Models\\StudySet', 28, 'other', NULL, 'dismissed', NULL, '2026-10-09 17:19:59', '2026-10-10 17:19:51', '2026-10-10 17:19:59'),
(9, 380, 'App\\Models\\StudySet', 46, 'other', NULL, 'pending', NULL, NULL, '2026-10-10 17:19:51', '2026-10-10 17:19:51'),
(10, 388, 'App\\Models\\StudySet', 18, 'spam', NULL, 'pending', NULL, NULL, '2026-10-10 17:19:51', '2026-10-10 17:19:51'),
(11, 384, 'App\\Models\\StudySet', 18, 'other', NULL, 'pending', NULL, NULL, '2026-10-10 17:19:51', '2026-10-10 17:19:51');

-- --------------------------------------------------------

--
-- Table structure for table `search_logs`
--

CREATE TABLE `search_logs` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `query` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `topic_id` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `search_logs`
--

INSERT INTO `search_logs` (`id`, `user_id`, `query`, `topic_id`, `created_at`) VALUES
(1, 375, 'biology', NULL, '2026-09-28 18:05:59'),
(2, 375, 'physics', NULL, '2026-09-28 14:21:59'),
(3, 375, 'geography', NULL, '2026-10-09 21:30:59'),
(4, 375, NULL, 5, '2026-10-10 01:51:59'),
(5, 376, 'past papers', NULL, '2026-09-26 06:32:59'),
(6, 376, NULL, 1, '2026-10-01 00:59:59'),
(7, 376, NULL, 25, '2026-09-24 20:35:59'),
(8, 377, 'biology', NULL, '2026-09-14 17:27:59'),
(9, 377, 'algebra', NULL, '2026-10-10 03:10:59'),
(10, 377, 'electricity', NULL, '2026-10-02 05:09:59'),
(11, 377, 'maths', NULL, '2026-10-04 09:46:59'),
(12, 377, NULL, 17, '2026-09-19 10:50:59'),
(13, 378, 'genetics', NULL, '2026-09-18 08:36:59'),
(14, 378, 'electricity', NULL, '2026-09-19 19:32:59'),
(15, 379, 'islamic studies', NULL, '2026-09-26 19:28:59'),
(16, 379, 'genetics', NULL, '2026-09-24 10:24:59'),
(17, 380, 'islamic studies', NULL, '2026-09-30 18:52:59'),
(18, 380, NULL, 6, '2026-09-21 02:28:59'),
(19, 381, 'cell', NULL, '2026-09-17 07:16:59'),
(20, 381, 'english vocabulary', NULL, '2026-09-18 08:28:59'),
(21, 381, 'geography', NULL, '2026-09-23 04:14:59'),
(22, 381, 'islamic studies', NULL, '2026-09-23 21:26:59'),
(23, 381, NULL, 23, '2026-09-26 22:00:59'),
(24, 382, 'chemistry formulas', NULL, '2026-09-29 03:21:59'),
(25, 382, NULL, 1, '2026-10-10 02:01:59'),
(26, 382, NULL, 18, '2026-09-16 02:58:59'),
(27, 383, 'biology', NULL, '2026-10-04 06:30:59'),
(28, 383, NULL, 5, '2026-10-03 05:06:59'),
(29, 383, NULL, 9, '2026-10-04 16:50:59'),
(30, 384, 'history dates', NULL, '2026-09-29 13:34:59'),
(31, 385, 'periodic table', NULL, '2026-10-10 13:00:59'),
(32, 386, 'geography', NULL, '2026-09-26 01:22:59'),
(33, 387, 'biology', NULL, '2026-10-06 08:46:59'),
(34, 387, 'chemistry formulas', NULL, '2026-09-28 12:30:59'),
(35, 387, 'past papers', NULL, '2026-10-04 08:45:59'),
(36, 387, NULL, 16, '2026-10-01 01:08:59'),
(37, 388, 'cell', NULL, '2026-10-06 05:40:59'),
(38, 388, 'periodic table', NULL, '2026-09-24 22:03:59'),
(39, 388, 'electricity', NULL, '2026-10-01 13:57:59'),
(40, 388, NULL, 24, '2026-10-08 00:09:59'),
(41, 389, 'past papers', NULL, '2026-09-29 20:37:59'),
(42, 389, 'english vocabulary', NULL, '2026-10-06 08:18:59'),
(43, 389, 'history dates', NULL, '2026-09-24 21:50:59'),
(44, 389, NULL, 4, '2026-09-18 20:35:59'),
(45, 389, NULL, 20, '2026-10-03 22:28:59'),
(46, 390, 'cell', NULL, '2026-09-16 03:33:59'),
(47, 391, 'physics', NULL, '2026-09-16 10:45:59'),
(48, 391, 'english vocabulary', NULL, '2026-09-28 04:53:59'),
(49, 391, 'geography', NULL, '2026-10-05 08:02:59'),
(50, 391, 'maths', NULL, '2026-10-02 10:31:59'),
(51, 392, 'geography', NULL, '2026-10-07 19:18:59'),
(52, 393, 'algebra', NULL, '2026-10-04 15:37:59'),
(53, 393, NULL, 3, '2026-10-07 18:27:59'),
(54, 393, NULL, 15, '2026-09-27 02:19:59'),
(55, 394, 'chemistry formulas', NULL, '2026-09-27 02:32:59'),
(56, 394, 'geography', NULL, '2026-09-15 22:52:59'),
(57, 394, 'genetics', NULL, '2026-09-30 16:29:59'),
(58, 395, 'biology', NULL, '2026-10-03 22:10:59'),
(59, 395, 'periodic table', NULL, '2026-10-05 10:50:59'),
(60, 395, 'islamic studies', NULL, '2026-09-15 23:08:59'),
(61, 396, 'biology', NULL, '2026-09-20 17:25:59'),
(62, 396, 'cell', NULL, '2026-09-28 08:53:59'),
(63, 396, 'maths', NULL, '2026-09-28 18:18:59'),
(64, 396, NULL, 5, '2026-09-24 11:36:59'),
(65, 396, NULL, 7, '2026-09-16 10:00:59'),
(66, 397, 'biology', NULL, '2026-10-09 05:11:59'),
(67, 397, 'chemistry formulas', NULL, '2026-09-27 04:25:59'),
(68, 397, 'physics', NULL, '2026-10-04 15:07:59'),
(69, 397, 'english vocabulary', NULL, '2026-09-17 20:10:59'),
(70, 397, NULL, 1, '2026-09-20 04:54:59'),
(71, 397, NULL, 12, '2026-09-29 09:44:59'),
(72, 398, 'cell', NULL, '2026-10-03 11:30:59'),
(73, 398, 'periodic table', NULL, '2026-09-29 01:32:59'),
(74, 398, NULL, 16, '2026-09-15 11:43:59'),
(75, 399, 'islamic studies', NULL, '2026-10-04 07:29:59'),
(76, 399, NULL, 23, '2026-10-10 10:52:59'),
(77, 400, 'periodic table', NULL, '2026-09-16 06:49:59'),
(78, 400, 'past papers', NULL, '2026-10-03 01:33:59'),
(79, 400, 'english vocabulary', NULL, '2026-10-08 17:21:59'),
(80, 400, 'maths', NULL, '2026-09-16 20:49:59'),
(81, 401, 'physics', NULL, '2026-10-01 10:36:59'),
(82, 401, 'islamic studies', NULL, '2026-10-09 19:27:59'),
(83, 401, NULL, 4, '2026-10-09 12:33:59'),
(84, 402, 'islamic studies', NULL, '2026-09-24 20:10:59'),
(85, 402, 'genetics', NULL, '2026-09-25 00:43:59'),
(86, 402, NULL, 26, '2026-10-07 19:06:59'),
(87, 403, 'chemistry formulas', NULL, '2026-10-08 07:27:59'),
(88, 403, NULL, 9, '2026-09-21 10:35:59'),
(89, 403, NULL, 15, '2026-09-29 06:27:59'),
(90, 404, 'past papers', NULL, '2026-09-24 19:06:59'),
(91, 314, 'biology', NULL, '2026-10-10 15:19:59'),
(92, 314, 'cell biology', NULL, '2026-10-09 15:19:59'),
(93, 314, 'photosynthesis', NULL, '2026-10-08 15:19:59'),
(94, 314, 'chemistry', NULL, '2026-10-07 15:19:59'),
(95, 314, NULL, 1, '2026-10-09 17:19:59'),
(96, 314, NULL, 2, '2026-10-09 17:19:59');

-- --------------------------------------------------------

--
-- Table structure for table `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text COLLATE utf8mb4_unicode_ci,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_activity` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `sessions`
--

INSERT INTO `sessions` (`id`, `user_id`, `ip_address`, `user_agent`, `payload`, `last_activity`) VALUES
('YM67ywlE3XjgFDVCmHON9e98bZRuJkjDAcY29kym', 1, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/154.0.0.0 Safari/537.36', 'YTo0OntzOjY6Il90b2tlbiI7czo0MDoidTVRWFJQR0lTSzZpYWwyZ21hWm9OS3prSldoSXR6ajNGd3B3MWZ5VSI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6NzQ6Imh0dHA6Ly8xMjcuMC4wLjE6ODAwMC9hZG1pbi9yZXNvdXJjZXMvdXNlcnM/dXNlcnNfcGFnZT0xJnVzZXJzX3NlYXJjaD1teWFwIjtzOjU6InJvdXRlIjtzOjE2OiJub3ZhLnBhZ2VzLmluZGV4Ijt9czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319czo1MDoibG9naW5fd2ViXzU5YmEzNmFkZGMyYjJmOTQwMTU4MGYwMTRjN2Y1OGVhNGUzMDk4OWQiO2k6MTt9', 1791617593);

-- --------------------------------------------------------

--
-- Table structure for table `speed_round_scores`
--

CREATE TABLE `speed_round_scores` (
  `id` bigint UNSIGNED NOT NULL,
  `study_set_id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `seconds` smallint UNSIGNED NOT NULL,
  `score` int UNSIGNED NOT NULL,
  `correct` smallint UNSIGNED NOT NULL DEFAULT '0',
  `best_streak` smallint UNSIGNED NOT NULL DEFAULT '0',
  `plays` int UNSIGNED NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `speed_round_scores`
--

INSERT INTO `speed_round_scores` (`id`, `study_set_id`, `user_id`, `seconds`, `score`, `correct`, `best_streak`, `plays`, `created_at`, `updated_at`) VALUES
(1, 12, 385, 120, 2200, 20, 8, 2, '2026-10-03 12:06:59', '2026-10-03 12:06:59'),
(2, 12, 375, 60, 1062, 9, 4, 5, '2026-09-25 18:40:59', '2026-09-25 18:40:59'),
(3, 12, 375, 90, 1196, 13, 7, 4, '2026-09-25 18:40:59', '2026-09-25 18:40:59'),
(4, 12, 401, 30, 730, 10, 6, 3, '2026-10-06 13:11:59', '2026-10-06 13:11:59'),
(5, 12, 402, 60, 1248, 12, 5, 3, '2026-10-06 03:18:59', '2026-10-06 03:18:59'),
(6, 12, 399, 30, 632, 8, 2, 3, '2026-10-08 15:57:59', '2026-10-08 15:57:59'),
(7, 12, 390, 60, 984, 12, 9, 1, '2026-10-10 15:24:59', '2026-10-10 15:24:59'),
(8, 12, 390, 90, 2910, 30, 5, 5, '2026-10-10 15:24:59', '2026-10-10 15:24:59'),
(9, 12, 378, 60, 860, 10, 3, 2, '2026-10-08 04:49:59', '2026-10-08 04:49:59'),
(10, 12, 378, 120, 1380, 20, 9, 4, '2026-10-08 04:49:59', '2026-10-08 04:49:59'),
(11, 12, 381, 90, 1098, 18, 5, 4, '2026-10-04 14:13:59', '2026-10-04 14:13:59'),
(12, 12, 381, 120, 2240, 20, 14, 1, '2026-10-04 14:13:59', '2026-10-04 14:13:59'),
(13, 12, 404, 120, 3570, 30, 24, 1, '2026-09-27 06:53:59', '2026-09-27 06:53:59'),
(14, 12, 314, 60, 980, 12, 7, 2, '2026-10-09 17:19:59', '2026-10-09 17:19:59'),
(15, 11, 377, 60, 900, 10, 5, 3, '2026-10-09 08:10:59', '2026-10-09 08:10:59'),
(16, 11, 377, 120, 1860, 20, 12, 4, '2026-10-09 08:10:59', '2026-10-09 08:10:59'),
(17, 11, 376, 60, 1380, 15, 3, 3, '2026-10-06 06:11:59', '2026-10-06 06:11:59'),
(18, 11, 376, 120, 2070, 30, 3, 2, '2026-10-06 06:11:59', '2026-10-06 06:11:59'),
(19, 11, 393, 60, 2380, 20, 5, 6, '2026-09-30 08:24:59', '2026-09-30 08:24:59'),
(20, 11, 384, 60, 996, 12, 9, 4, '2026-09-26 08:31:59', '2026-09-26 08:31:59'),
(21, 11, 383, 90, 1368, 18, 8, 4, '2026-09-30 05:16:59', '2026-09-30 05:16:59'),
(22, 11, 399, 60, 936, 9, 7, 2, '2026-10-06 10:16:59', '2026-10-06 10:16:59'),
(23, 11, 399, 90, 2034, 18, 10, 6, '2026-10-06 10:16:59', '2026-10-06 10:16:59'),
(24, 11, 400, 60, 790, 10, 6, 5, '2026-09-28 06:09:59', '2026-09-28 06:09:59'),
(25, 11, 375, 90, 1014, 13, 10, 2, '2026-10-06 20:20:59', '2026-10-06 20:20:59'),
(26, 11, 382, 30, 372, 6, 4, 4, '2026-10-06 21:35:59', '2026-10-06 21:35:59'),
(27, 11, 398, 60, 1695, 15, 3, 1, '2026-10-08 10:08:59', '2026-10-08 10:08:59'),
(28, 11, 403, 30, 340, 5, 5, 1, '2026-09-29 13:18:59', '2026-09-29 13:18:59'),
(29, 11, 403, 90, 1530, 18, 8, 3, '2026-09-29 13:18:59', '2026-09-29 13:18:59'),
(30, 11, 380, 30, 395, 5, 5, 4, '2026-09-25 19:10:59', '2026-09-25 19:10:59'),
(31, 11, 314, 60, 980, 12, 7, 2, '2026-10-08 17:19:59', '2026-10-08 17:19:59'),
(32, 6, 396, 30, 432, 6, 5, 2, '2026-10-06 13:31:59', '2026-10-06 13:31:59'),
(33, 6, 396, 120, 2060, 20, 13, 6, '2026-10-06 13:31:59', '2026-10-06 13:31:59'),
(34, 6, 399, 30, 848, 8, 3, 4, '2026-09-28 01:49:59', '2026-09-28 01:49:59'),
(35, 6, 399, 120, 3680, 40, 18, 6, '2026-09-28 01:49:59', '2026-09-28 01:49:59'),
(36, 6, 393, 90, 2576, 23, 6, 2, '2026-10-04 10:35:59', '2026-10-04 10:35:59'),
(37, 6, 385, 30, 666, 6, 2, 4, '2026-09-29 03:30:59', '2026-09-29 03:30:59'),
(38, 6, 375, 60, 1480, 20, 2, 1, '2026-10-09 12:52:59', '2026-10-09 12:52:59'),
(39, 6, 375, 90, 1771, 23, 17, 1, '2026-10-09 12:52:59', '2026-10-09 12:52:59'),
(40, 6, 378, 60, 1104, 12, 4, 6, '2026-10-02 03:17:59', '2026-10-02 03:17:59'),
(41, 6, 378, 120, 4000, 40, 39, 6, '2026-10-02 03:17:59', '2026-10-02 03:17:59'),
(42, 6, 381, 90, 2130, 30, 3, 3, '2026-09-27 13:42:59', '2026-09-27 13:42:59'),
(43, 6, 404, 60, 1500, 15, 14, 1, '2026-10-03 14:16:59', '2026-10-03 14:16:59'),
(44, 6, 404, 120, 2080, 20, 8, 5, '2026-10-03 14:16:59', '2026-10-03 14:16:59'),
(45, 6, 376, 30, 345, 5, 2, 6, '2026-10-05 03:30:59', '2026-10-05 03:30:59'),
(46, 6, 376, 90, 1665, 15, 9, 5, '2026-10-05 03:30:59', '2026-10-05 03:30:59'),
(47, 6, 395, 30, 390, 6, 3, 1, '2026-10-03 22:47:59', '2026-10-03 22:47:59'),
(48, 6, 386, 60, 1440, 12, 11, 1, '2026-10-07 00:16:59', '2026-10-07 00:16:59'),
(49, 4, 401, 30, 880, 10, 4, 1, '2026-10-01 20:37:59', '2026-10-01 20:37:59'),
(50, 4, 401, 90, 2576, 23, 20, 6, '2026-10-01 20:37:59', '2026-10-01 20:37:59'),
(51, 4, 392, 30, 292, 4, 2, 3, '2026-10-08 01:50:59', '2026-10-08 01:50:59'),
(52, 4, 387, 60, 1280, 20, 14, 1, '2026-09-26 04:51:59', '2026-09-26 04:51:59'),
(53, 4, 387, 90, 2300, 23, 20, 2, '2026-09-26 04:51:59', '2026-09-26 04:51:59'),
(54, 4, 388, 90, 1050, 15, 2, 2, '2026-10-06 08:48:59', '2026-10-06 08:48:59'),
(55, 4, 400, 30, 360, 5, 5, 6, '2026-10-08 23:16:59', '2026-10-08 23:16:59'),
(56, 4, 377, 90, 2208, 23, 15, 5, '2026-09-29 18:06:59', '2026-09-29 18:06:59'),
(57, 4, 379, 60, 2260, 20, 13, 4, '2026-10-01 02:37:59', '2026-10-01 02:37:59'),
(58, 4, 378, 90, 2070, 30, 28, 6, '2026-09-27 23:24:59', '2026-09-27 23:24:59'),
(59, 4, 375, 120, 2160, 30, 25, 2, '2026-10-07 14:59:59', '2026-10-07 14:59:59'),
(60, 61, 402, 30, 1010, 10, 7, 2, '2026-09-27 10:34:59', '2026-09-27 10:34:59'),
(61, 61, 384, 60, 1100, 10, 8, 1, '2026-10-08 06:05:59', '2026-10-08 06:05:59'),
(62, 61, 384, 90, 2340, 30, 29, 2, '2026-10-08 06:05:59', '2026-10-08 06:05:59'),
(63, 61, 399, 60, 1260, 12, 8, 4, '2026-10-03 13:44:59', '2026-10-03 13:44:59'),
(64, 61, 399, 90, 1425, 15, 2, 6, '2026-10-03 13:44:59', '2026-10-03 13:44:59'),
(65, 61, 401, 60, 828, 9, 8, 3, '2026-09-29 16:01:59', '2026-09-29 16:01:59'),
(66, 61, 401, 120, 3040, 40, 5, 1, '2026-09-29 16:01:59', '2026-09-29 16:01:59'),
(67, 61, 396, 90, 945, 15, 11, 5, '2026-10-03 13:34:59', '2026-10-03 13:34:59'),
(68, 61, 378, 30, 396, 6, 5, 2, '2026-09-29 14:32:59', '2026-09-29 14:32:59'),
(69, 61, 378, 60, 1260, 15, 9, 1, '2026-09-29 14:32:59', '2026-09-29 14:32:59'),
(70, 61, 398, 30, 575, 5, 5, 1, '2026-10-04 20:00:59', '2026-10-04 20:00:59'),
(71, 61, 398, 120, 1751, 17, 5, 3, '2026-10-04 20:00:59', '2026-10-04 20:00:59'),
(72, 61, 385, 30, 714, 6, 2, 2, '2026-10-02 01:55:59', '2026-10-02 01:55:59'),
(73, 61, 385, 120, 1530, 17, 13, 1, '2026-10-02 01:55:59', '2026-10-02 01:55:59'),
(74, 61, 376, 30, 768, 8, 3, 1, '2026-10-07 08:13:59', '2026-10-07 08:13:59'),
(75, 61, 376, 60, 1050, 15, 7, 6, '2026-10-07 08:13:59', '2026-10-07 08:13:59'),
(76, 61, 388, 60, 684, 9, 4, 6, '2026-10-04 07:40:59', '2026-10-04 07:40:59'),
(77, 61, 380, 30, 384, 4, 3, 1, '2026-10-01 01:44:59', '2026-10-01 01:44:59'),
(78, 61, 380, 90, 3210, 30, 15, 2, '2026-10-01 01:44:59', '2026-10-01 01:44:59'),
(79, 20, 398, 30, 432, 4, 2, 1, '2026-09-28 12:05:59', '2026-09-28 12:05:59'),
(80, 20, 398, 60, 1635, 15, 9, 6, '2026-09-28 12:05:59', '2026-09-28 12:05:59'),
(81, 20, 397, 60, 2080, 20, 20, 6, '2026-10-06 09:51:59', '2026-10-06 09:51:59'),
(82, 20, 393, 60, 1032, 12, 5, 3, '2026-09-28 11:44:59', '2026-09-28 11:44:59'),
(83, 20, 396, 90, 2124, 18, 14, 2, '2026-09-28 20:02:59', '2026-09-28 20:02:59'),
(84, 20, 376, 60, 948, 12, 4, 4, '2026-10-04 17:25:59', '2026-10-04 17:25:59'),
(85, 20, 376, 120, 2720, 40, 6, 5, '2026-10-04 17:25:59', '2026-10-04 17:25:59'),
(86, 20, 392, 90, 1152, 18, 15, 6, '2026-10-06 04:06:59', '2026-10-06 04:06:59'),
(87, 20, 391, 60, 2240, 20, 10, 1, '2026-10-08 17:53:59', '2026-10-08 17:53:59'),
(88, 20, 383, 120, 1530, 17, 8, 1, '2026-10-04 13:39:59', '2026-10-04 13:39:59'),
(89, 20, 375, 30, 385, 5, 5, 2, '2026-09-29 22:44:59', '2026-09-29 22:44:59'),
(90, 1, 396, 30, 264, 4, 4, 4, '2026-10-10 06:09:59', '2026-10-10 06:09:59'),
(91, 1, 396, 60, 1245, 15, 3, 6, '2026-10-10 06:09:59', '2026-10-10 06:09:59'),
(92, 1, 395, 30, 428, 4, 3, 5, '2026-10-01 19:19:59', '2026-10-01 19:19:59'),
(93, 1, 395, 120, 1581, 17, 8, 2, '2026-10-01 19:19:59', '2026-10-01 19:19:59'),
(94, 1, 388, 30, 400, 4, 3, 6, '2026-10-03 06:32:59', '2026-10-03 06:32:59'),
(95, 1, 400, 60, 2300, 20, 12, 4, '2026-10-02 07:19:59', '2026-10-02 07:19:59'),
(96, 1, 400, 120, 2480, 40, 32, 6, '2026-10-02 07:19:59', '2026-10-02 07:19:59'),
(97, 1, 379, 90, 1836, 18, 15, 3, '2026-10-05 21:11:59', '2026-10-05 21:11:59'),
(98, 1, 389, 120, 4160, 40, 29, 1, '2026-10-03 02:10:59', '2026-10-03 02:10:59'),
(99, 16, 382, 30, 585, 5, 4, 3, '2026-10-03 08:33:59', '2026-10-03 08:33:59'),
(100, 16, 382, 120, 1564, 17, 15, 4, '2026-10-03 08:33:59', '2026-10-03 08:33:59'),
(101, 16, 383, 90, 1020, 15, 15, 1, '2026-09-30 08:03:59', '2026-09-30 08:03:59'),
(102, 16, 396, 30, 930, 10, 10, 3, '2026-10-03 03:44:59', '2026-10-03 03:44:59'),
(103, 16, 396, 90, 1656, 18, 6, 5, '2026-10-03 03:44:59', '2026-10-03 03:44:59'),
(104, 16, 392, 60, 910, 10, 6, 2, '2026-10-04 06:17:59', '2026-10-04 06:17:59'),
(105, 16, 392, 90, 1275, 15, 4, 5, '2026-10-04 06:17:59', '2026-10-04 06:17:59'),
(106, 16, 381, 90, 1260, 15, 7, 4, '2026-10-04 16:53:59', '2026-10-04 16:53:59'),
(107, 16, 404, 90, 3480, 30, 8, 3, '2026-09-28 16:09:59', '2026-09-28 16:09:59'),
(108, 16, 377, 30, 324, 4, 3, 3, '2026-10-07 11:23:59', '2026-10-07 11:23:59'),
(109, 16, 377, 90, 1274, 13, 9, 1, '2026-10-07 11:23:59', '2026-10-07 11:23:59'),
(110, 16, 385, 90, 1482, 13, 12, 3, '2026-09-26 11:29:59', '2026-09-26 11:29:59'),
(111, 16, 402, 60, 800, 10, 6, 4, '2026-10-06 12:33:59', '2026-10-06 12:33:59'),
(112, 16, 402, 120, 1921, 17, 16, 3, '2026-10-06 12:33:59', '2026-10-06 12:33:59'),
(113, 16, 387, 30, 632, 8, 3, 1, '2026-09-28 20:45:59', '2026-09-28 20:45:59'),
(114, 16, 384, 60, 840, 12, 4, 1, '2026-10-09 02:53:59', '2026-10-09 02:53:59'),
(115, 16, 384, 120, 2184, 24, 9, 1, '2026-10-09 02:53:59', '2026-10-09 02:53:59'),
(116, 16, 389, 60, 837, 9, 4, 1, '2026-10-01 06:08:59', '2026-10-01 06:08:59'),
(117, 58, 391, 30, 890, 10, 7, 1, '2026-10-03 01:58:59', '2026-10-03 01:58:59'),
(118, 58, 399, 60, 1130, 10, 9, 6, '2026-09-28 03:14:59', '2026-09-28 03:14:59'),
(119, 58, 399, 90, 1092, 13, 3, 2, '2026-09-28 03:14:59', '2026-09-28 03:14:59'),
(120, 58, 400, 60, 1044, 9, 3, 4, '2026-09-26 07:00:59', '2026-09-26 07:00:59'),
(121, 58, 400, 120, 1920, 20, 19, 6, '2026-09-26 07:00:59', '2026-09-26 07:00:59'),
(122, 58, 383, 30, 292, 4, 3, 5, '2026-09-26 02:27:59', '2026-09-26 02:27:59'),
(123, 58, 382, 60, 819, 9, 5, 2, '2026-09-27 02:22:59', '2026-09-27 02:22:59'),
(124, 58, 388, 60, 990, 15, 11, 1, '2026-09-28 04:50:59', '2026-09-28 04:50:59'),
(125, 7, 400, 90, 2760, 23, 15, 6, '2026-10-09 00:39:59', '2026-10-09 00:39:59'),
(126, 7, 395, 90, 1170, 15, 10, 4, '2026-10-10 12:30:59', '2026-10-10 12:30:59'),
(127, 7, 398, 90, 1908, 18, 3, 6, '2026-09-26 11:54:59', '2026-09-26 11:54:59'),
(128, 7, 391, 60, 912, 12, 2, 5, '2026-09-27 14:21:59', '2026-09-27 14:21:59'),
(129, 7, 391, 120, 4320, 40, 2, 6, '2026-09-27 14:21:59', '2026-09-27 14:21:59'),
(130, 7, 396, 90, 1320, 15, 9, 1, '2026-10-10 05:34:59', '2026-10-10 05:34:59'),
(131, 7, 383, 60, 1530, 15, 8, 4, '2026-10-03 14:57:59', '2026-10-03 14:57:59'),
(132, 7, 383, 90, 2392, 23, 4, 2, '2026-10-03 14:57:59', '2026-10-03 14:57:59'),
(133, 7, 375, 30, 426, 6, 2, 2, '2026-10-06 18:29:59', '2026-10-06 18:29:59'),
(134, 7, 404, 120, 4160, 40, 12, 4, '2026-10-04 03:31:59', '2026-10-04 03:31:59'),
(135, 7, 403, 90, 1157, 13, 5, 6, '2026-09-29 17:50:59', '2026-09-29 17:50:59'),
(136, 7, 403, 120, 1734, 17, 4, 6, '2026-09-29 17:50:59', '2026-09-29 17:50:59'),
(137, 7, 384, 60, 1440, 12, 10, 3, '2026-10-04 00:27:59', '2026-10-04 00:27:59'),
(138, 7, 384, 120, 2040, 24, 10, 5, '2026-10-04 00:27:59', '2026-10-04 00:27:59'),
(139, 7, 380, 60, 852, 12, 12, 2, '2026-10-10 02:17:59', '2026-10-10 02:17:59'),
(140, 7, 386, 120, 1955, 17, 10, 1, '2026-10-07 13:01:59', '2026-10-07 13:01:59'),
(141, 7, 388, 30, 310, 5, 5, 4, '2026-10-06 05:33:59', '2026-10-06 05:33:59'),
(142, 7, 388, 120, 2040, 24, 5, 3, '2026-10-06 05:33:59', '2026-10-06 05:33:59'),
(143, 7, 399, 120, 4400, 40, 31, 2, '2026-09-29 11:19:59', '2026-09-29 11:19:59');

-- --------------------------------------------------------

--
-- Table structure for table `sponsored_ads`
--

CREATE TABLE `sponsored_ads` (
  `id` bigint UNSIGNED NOT NULL,
  `advertiser` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `logo` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `body` text COLLATE utf8mb4_unicode_ci,
  `image` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `cta_label` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Learn more',
  `url` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT '1',
  `priority` smallint UNSIGNED NOT NULL DEFAULT '0',
  `starts_at` timestamp NULL DEFAULT NULL,
  `ends_at` timestamp NULL DEFAULT NULL,
  `impressions` bigint UNSIGNED NOT NULL DEFAULT '0',
  `clicks` bigint UNSIGNED NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `sponsored_ads`
--

INSERT INTO `sponsored_ads` (`id`, `advertiser`, `logo`, `title`, `body`, `image`, `cta_label`, `url`, `active`, `priority`, `starts_at`, `ends_at`, `impressions`, `clicks`, `created_at`, `updated_at`) VALUES
(1, 'Class Project', 'https://api.dicebear.com/9.x/initials/png?seed=class-project&size=96', 'Prepare for the national exam', 'Thousands of past-paper questions for Form 4. Practise anywhere, even offline.', 'https://picsum.photos/seed/ilays-ad0/900/500', 'Get the app', 'https://kulmiss.com', 1, 3, '2026-10-07 17:19:51', '2026-11-09 17:19:51', 3653, 292, '2026-10-10 17:19:51', '2026-10-10 17:19:59'),
(2, 'Class Lite', 'https://api.dicebear.com/9.x/initials/png?seed=class-lite&size=96', 'Light on data, big on practice', 'The same exam questions in a smaller app for older phones.', 'https://picsum.photos/seed/ilays-ad1/900/500', 'Try it free', 'https://kulmiss.com', 1, 2, '2026-10-07 17:19:51', '2026-11-09 17:19:51', 4277, 213, '2026-10-10 17:19:51', '2026-10-10 17:19:59'),
(3, 'Kulmiss', 'https://api.dicebear.com/9.x/initials/png?seed=kulmiss&size=96', 'Somali learning apps', 'Faith, general knowledge and school apps — all in Somali.', 'https://picsum.photos/seed/ilays-ad2/900/500', 'See all apps', 'https://kulmiss.com', 1, 1, '2026-10-07 17:19:51', '2026-11-09 17:19:51', 2459, 49, '2026-10-10 17:19:51', '2026-10-10 17:19:59');

-- --------------------------------------------------------

--
-- Table structure for table `study_sessions`
--

CREATE TABLE `study_sessions` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `study_set_id` bigint UNSIGNED DEFAULT NULL,
  `mode` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `set_owner_id` bigint UNSIGNED DEFAULT NULL,
  `cards_count` smallint UNSIGNED NOT NULL,
  `duration_seconds` int UNSIGNED NOT NULL DEFAULT '0',
  `local_date` date NOT NULL,
  `local_hour` tinyint UNSIGNED NOT NULL,
  `weekday` tinyint UNSIGNED NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `study_sessions`
--

INSERT INTO `study_sessions` (`id`, `user_id`, `study_set_id`, `mode`, `set_owner_id`, `cards_count`, `duration_seconds`, `local_date`, `local_hour`, `weekday`, `created_at`) VALUES
(1, 375, 39, 'flashcards', 398, 17, 243, '2026-10-10', 6, 6, '2026-10-10 03:00:00'),
(2, 375, 20, 'flashcards', 388, 17, 227, '2026-10-09', 8, 5, '2026-10-09 05:54:00'),
(3, 375, 20, 'test', 388, 6, 378, '2026-10-08', 23, 4, '2026-10-08 20:17:00'),
(4, 375, 3, 'true_false', 389, 9, 65, '2026-10-07', 23, 3, '2026-10-07 20:52:00'),
(5, 375, 29, 'memory', 388, 13, 872, '2026-10-06', 16, 2, '2026-10-06 13:35:00'),
(6, 375, 34, 'test', 393, 10, 789, '2026-10-05', 20, 1, '2026-10-05 17:17:00'),
(7, 375, 37, 'flashcards', 384, 9, 632, '2026-10-04', 14, 7, '2026-10-04 11:58:00'),
(8, 375, 29, 'flashcards', 388, 7, 330, '2026-10-03', 22, 6, '2026-10-03 19:13:00'),
(9, 375, 45, 'flashcards', 380, 23, 298, '2026-08-17', 17, 1, '2026-08-17 14:23:00'),
(10, 375, 29, 'test', 388, 12, 360, '2026-08-28', 6, 5, '2026-08-28 03:08:00'),
(11, 375, 17, 'flashcards', 397, 14, 239, '2026-09-09', 22, 3, '2026-09-09 19:06:00'),
(12, 375, 44, 'flashcards', 403, 15, 138, '2026-08-14', 22, 5, '2026-08-14 19:43:00'),
(13, 375, 49, 'memory', 378, 12, 407, '2026-10-04', 20, 7, '2026-10-04 17:38:00'),
(14, 375, 12, 'flashcards', 392, 24, 634, '2026-08-25', 21, 2, '2026-08-25 18:23:00'),
(15, 375, 46, 'match', 387, 9, 365, '2026-08-23', 17, 7, '2026-08-23 14:44:00'),
(16, 376, 3, 'flashcards', 389, 21, 166, '2026-10-10', 21, 6, '2026-10-10 18:51:00'),
(17, 376, 28, 'speed_round', 384, 16, 83, '2026-10-09', 20, 5, '2026-10-09 17:04:00'),
(18, 376, 46, 'true_false', 387, 12, 342, '2026-10-08', 17, 4, '2026-10-08 14:53:00'),
(19, 376, 54, 'true_false', 383, 23, 272, '2026-10-07', 20, 3, '2026-10-07 17:15:00'),
(20, 376, 26, 'memory', 400, 18, 216, '2026-10-06', 22, 2, '2026-10-06 19:53:00'),
(21, 376, 42, 'flashcards', 389, 14, 81, '2026-10-05', 22, 1, '2026-10-05 19:11:00'),
(22, 376, 38, 'match', 391, 20, 304, '2026-09-04', 14, 5, '2026-09-04 11:22:00'),
(23, 376, 56, 'memory', 397, 7, 859, '2026-09-03', 23, 4, '2026-09-03 20:38:00'),
(24, 376, 54, 'true_false', 383, 19, 306, '2026-09-12', 21, 6, '2026-09-12 18:01:00'),
(25, 376, 34, 'flashcards', 393, 24, 856, '2026-08-19', 21, 3, '2026-08-19 18:03:00'),
(26, 376, 42, 'flashcards', 389, 13, 287, '2026-09-06', 16, 7, '2026-09-06 13:12:00'),
(27, 376, 26, 'flashcards', 400, 19, 62, '2026-09-06', 20, 7, '2026-09-06 17:59:00'),
(28, 376, 47, 'memory', 394, 9, 149, '2026-08-13', 16, 4, '2026-08-13 13:28:00'),
(29, 376, 9, 'memory', 401, 25, 654, '2026-08-26', 20, 3, '2026-08-26 17:22:00'),
(30, 377, 20, 'match', 388, 7, 627, '2026-10-08', 23, 4, '2026-10-08 20:20:00'),
(31, 377, 57, 'flashcards', 314, 12, 556, '2026-10-07', 17, 3, '2026-10-07 14:06:00'),
(32, 377, 33, 'memory', 386, 6, 858, '2026-10-06', 14, 2, '2026-10-06 11:10:00'),
(33, 377, 20, 'flashcards', 388, 22, 491, '2026-10-05', 22, 1, '2026-10-05 19:02:00'),
(34, 377, 26, 'match', 400, 9, 513, '2026-10-04', 22, 7, '2026-10-04 19:48:00'),
(35, 377, 21, 'flashcards', 395, 5, 373, '2026-10-03', 17, 6, '2026-10-03 14:30:00'),
(36, 377, 20, 'flashcards', 388, 5, 704, '2026-10-02', 14, 5, '2026-10-02 11:42:00'),
(37, 377, 2, 'memory', 382, 15, 684, '2026-10-01', 17, 4, '2026-10-01 14:16:00'),
(38, 377, 33, 'flashcards', 386, 8, 666, '2026-09-30', 16, 3, '2026-09-30 13:00:00'),
(39, 377, 17, 'speed_round', 397, 11, 759, '2026-09-29', 14, 2, '2026-09-29 11:16:00'),
(40, 377, 33, 'test', 386, 9, 318, '2026-09-28', 16, 1, '2026-09-28 13:13:00'),
(41, 377, 15, 'match', 383, 18, 86, '2026-09-27', 16, 7, '2026-09-27 13:56:00'),
(42, 377, 58, 'test', 314, 8, 732, '2026-08-31', 14, 1, '2026-08-31 11:57:00'),
(43, 377, 47, 'flashcards', 394, 9, 716, '2026-08-18', 17, 2, '2026-08-18 14:36:00'),
(44, 377, 29, 'test', 388, 5, 100, '2026-08-20', 16, 4, '2026-08-20 13:53:00'),
(45, 377, 12, 'memory', 392, 10, 269, '2026-09-22', 22, 2, '2026-09-22 19:33:00'),
(46, 377, 51, 'memory', 392, 5, 320, '2026-09-17', 20, 4, '2026-09-17 17:53:00'),
(47, 377, 27, 'flashcards', 377, 11, 353, '2026-09-26', 8, 6, '2026-09-26 05:04:00'),
(48, 377, 12, 'true_false', 392, 25, 457, '2026-10-02', 6, 5, '2026-10-02 03:00:00'),
(49, 377, 36, 'speed_round', 377, 22, 395, '2026-09-20', 22, 7, '2026-09-20 19:52:00'),
(50, 377, 6, 'flashcards', 380, 17, 487, '2026-08-18', 22, 2, '2026-08-18 19:53:00'),
(51, 377, 6, 'flashcards', 380, 5, 550, '2026-09-26', 22, 6, '2026-09-26 19:09:00'),
(52, 377, 61, 'test', 314, 8, 217, '2026-09-20', 22, 7, '2026-09-20 19:09:00'),
(53, 377, 55, 'match', 390, 14, 625, '2026-08-31', 17, 1, '2026-08-31 14:39:00'),
(54, 378, 4, 'flashcards', 396, 4, 678, '2026-10-07', 8, 3, '2026-10-07 05:21:00'),
(55, 378, 9, 'flashcards', 401, 20, 425, '2026-10-06', 17, 2, '2026-10-06 14:51:00'),
(56, 378, 33, 'match', 386, 16, 189, '2026-10-05', 14, 1, '2026-10-05 11:49:00'),
(57, 378, 31, 'memory', 402, 10, 431, '2026-10-04', 6, 7, '2026-10-04 03:36:00'),
(58, 378, 4, 'flashcards', 396, 10, 569, '2026-10-03', 16, 6, '2026-10-03 13:34:00'),
(59, 378, 57, 'true_false', 314, 18, 485, '2026-10-02', 20, 5, '2026-10-02 17:55:00'),
(60, 378, 40, 'speed_round', 375, 15, 342, '2026-10-01', 14, 4, '2026-10-01 11:47:00'),
(61, 378, 9, 'speed_round', 401, 10, 502, '2026-09-30', 6, 3, '2026-09-30 03:19:00'),
(62, 378, 51, 'true_false', 392, 25, 242, '2026-09-29', 17, 2, '2026-09-29 14:00:00'),
(63, 378, 59, 'flashcards', 314, 24, 841, '2026-09-28', 20, 1, '2026-09-28 17:27:00'),
(64, 378, 48, 'true_false', 401, 17, 617, '2026-09-27', 6, 7, '2026-09-27 03:59:00'),
(65, 378, 9, 'speed_round', 401, 23, 743, '2026-08-11', 20, 2, '2026-08-11 17:48:00'),
(66, 378, 24, 'test', 386, 20, 832, '2026-08-28', 17, 5, '2026-08-28 14:10:00'),
(67, 378, 51, 'flashcards', 392, 15, 881, '2026-08-16', 19, 7, '2026-08-16 16:14:00'),
(68, 378, 1, 'memory', 375, 13, 449, '2026-09-27', 16, 7, '2026-09-27 13:22:00'),
(69, 378, 34, 'speed_round', 393, 18, 300, '2026-08-19', 17, 3, '2026-08-19 14:58:00'),
(70, 378, 34, 'flashcards', 393, 12, 850, '2026-09-02', 14, 3, '2026-09-02 11:13:00'),
(71, 378, 60, 'flashcards', 314, 13, 283, '2026-09-10', 8, 4, '2026-09-10 05:04:00'),
(72, 378, 45, 'flashcards', 380, 5, 602, '2026-08-11', 17, 2, '2026-08-11 14:28:00'),
(73, 378, 21, 'memory', 395, 25, 99, '2026-09-13', 16, 7, '2026-09-13 13:03:00'),
(74, 378, 1, 'flashcards', 375, 25, 518, '2026-09-30', 19, 3, '2026-09-30 16:56:00'),
(75, 378, 16, 'test', 390, 20, 548, '2026-10-02', 19, 5, '2026-10-02 16:10:00'),
(76, 378, 28, 'match', 384, 11, 876, '2026-09-01', 14, 2, '2026-09-01 11:21:00'),
(77, 378, 53, 'flashcards', 376, 8, 891, '2026-09-12', 17, 6, '2026-09-12 14:42:00'),
(78, 378, 9, 'match', 401, 7, 106, '2026-08-21', 21, 5, '2026-08-21 18:11:00'),
(79, 379, 11, 'true_false', 385, 15, 364, '2026-10-06', 20, 2, '2026-10-06 17:14:00'),
(80, 379, 43, 'test', 396, 21, 316, '2026-10-05', 17, 1, '2026-10-05 14:39:00'),
(81, 379, 25, 'flashcards', 393, 5, 247, '2026-10-04', 17, 7, '2026-10-04 14:27:00'),
(82, 379, 57, 'memory', 314, 25, 617, '2026-10-03', 19, 6, '2026-10-03 16:26:00'),
(83, 379, 11, 'speed_round', 385, 8, 835, '2026-10-02', 16, 5, '2026-10-02 13:32:00'),
(84, 379, 40, 'speed_round', 375, 15, 67, '2026-10-01', 23, 4, '2026-10-01 20:27:00'),
(85, 379, 44, 'true_false', 403, 22, 550, '2026-09-30', 8, 3, '2026-09-30 05:32:00'),
(86, 379, 21, 'memory', 395, 19, 644, '2026-09-29', 20, 2, '2026-09-29 17:09:00'),
(87, 379, 16, 'match', 390, 22, 334, '2026-09-28', 8, 1, '2026-09-28 05:41:00'),
(88, 379, 4, 'true_false', 396, 16, 719, '2026-09-27', 21, 7, '2026-09-27 18:35:00'),
(89, 379, 49, 'memory', 378, 14, 306, '2026-09-26', 22, 6, '2026-09-26 19:35:00'),
(90, 379, 58, 'flashcards', 314, 16, 863, '2026-09-25', 22, 5, '2026-09-25 19:03:00'),
(91, 379, 42, 'memory', 389, 22, 362, '2026-09-13', 21, 7, '2026-09-13 18:00:00'),
(92, 379, 26, 'match', 400, 11, 686, '2026-09-15', 20, 2, '2026-09-15 17:46:00'),
(93, 379, 56, 'test', 397, 13, 242, '2026-08-13', 20, 4, '2026-08-13 17:28:00'),
(94, 380, 27, 'match', 377, 16, 240, '2026-10-07', 6, 3, '2026-10-07 03:34:00'),
(95, 380, 7, 'flashcards', 387, 12, 540, '2026-10-06', 14, 2, '2026-10-06 11:50:00'),
(96, 380, 12, 'flashcards', 392, 16, 488, '2026-10-05', 23, 1, '2026-10-05 20:04:00'),
(97, 380, 53, 'speed_round', 376, 12, 631, '2026-10-04', 6, 7, '2026-10-04 03:47:00'),
(98, 380, 34, 'true_false', 393, 11, 534, '2026-10-03', 22, 6, '2026-10-03 19:05:00'),
(99, 380, 28, 'speed_round', 384, 11, 882, '2026-10-02', 19, 5, '2026-10-02 16:03:00'),
(100, 380, 4, 'flashcards', 396, 6, 684, '2026-10-01', 21, 4, '2026-10-01 18:43:00'),
(101, 380, 44, 'flashcards', 403, 22, 264, '2026-09-30', 19, 3, '2026-09-30 16:39:00'),
(102, 380, 40, 'flashcards', 375, 14, 186, '2026-09-29', 17, 2, '2026-09-29 14:24:00'),
(103, 380, 26, 'match', 400, 17, 643, '2026-09-28', 14, 1, '2026-09-28 11:46:00'),
(104, 380, 45, 'test', 380, 22, 316, '2026-09-27', 20, 7, '2026-09-27 17:52:00'),
(105, 380, 2, 'true_false', 382, 15, 588, '2026-08-29', 23, 6, '2026-08-29 20:50:00'),
(106, 380, 13, 'speed_round', 399, 16, 755, '2026-09-10', 20, 4, '2026-09-10 17:41:00'),
(107, 380, 20, 'flashcards', 388, 22, 299, '2026-09-30', 23, 3, '2026-09-30 20:40:00'),
(108, 380, 34, 'memory', 393, 11, 736, '2026-09-29', 17, 2, '2026-09-29 14:32:00'),
(109, 380, 45, 'memory', 380, 4, 599, '2026-08-25', 23, 2, '2026-08-25 20:30:00'),
(110, 380, 53, 'memory', 376, 11, 179, '2026-08-22', 16, 6, '2026-08-22 13:13:00'),
(111, 381, 6, 'flashcards', 380, 16, 494, '2026-10-10', 19, 6, '2026-10-10 16:09:00'),
(112, 381, 58, 'true_false', 314, 12, 421, '2026-10-09', 8, 5, '2026-10-09 05:16:00'),
(113, 381, 11, 'test', 385, 6, 644, '2026-10-08', 22, 4, '2026-10-08 19:24:00'),
(114, 381, 59, 'flashcards', 314, 13, 698, '2026-10-07', 16, 3, '2026-10-07 13:31:00'),
(115, 381, 3, 'flashcards', 389, 4, 132, '2026-10-06', 17, 2, '2026-10-06 14:47:00'),
(116, 381, 12, 'speed_round', 392, 6, 798, '2026-10-05', 19, 1, '2026-10-05 16:05:00'),
(117, 381, 55, 'flashcards', 390, 15, 266, '2026-10-04', 17, 7, '2026-10-04 14:19:00'),
(118, 381, 24, 'memory', 386, 12, 125, '2026-10-03', 22, 6, '2026-10-03 19:56:00'),
(119, 381, 46, 'flashcards', 387, 21, 673, '2026-10-02', 20, 5, '2026-10-02 17:48:00'),
(120, 381, 16, 'flashcards', 390, 17, 518, '2026-09-09', 17, 3, '2026-09-09 14:04:00'),
(121, 381, 12, 'match', 392, 7, 817, '2026-08-14', 21, 5, '2026-08-14 18:23:00'),
(122, 381, 42, 'true_false', 389, 9, 833, '2026-10-02', 16, 5, '2026-10-02 13:23:00'),
(123, 381, 35, 'speed_round', 400, 15, 485, '2026-09-20', 19, 7, '2026-09-20 16:42:00'),
(124, 381, 31, 'speed_round', 402, 20, 882, '2026-09-10', 21, 4, '2026-09-10 18:20:00'),
(125, 381, 6, 'flashcards', 380, 12, 378, '2026-08-13', 23, 4, '2026-08-13 20:14:00'),
(126, 382, 6, 'test', 380, 21, 211, '2026-10-06', 19, 2, '2026-10-06 16:07:00'),
(127, 382, 11, 'speed_round', 385, 7, 385, '2026-10-05', 20, 1, '2026-10-05 17:06:00'),
(128, 382, 12, 'test', 392, 22, 858, '2026-10-04', 14, 7, '2026-10-04 11:41:00'),
(129, 382, 38, 'speed_round', 391, 20, 145, '2026-10-03', 17, 6, '2026-10-03 14:43:00'),
(130, 382, 34, 'flashcards', 393, 11, 312, '2026-10-02', 16, 5, '2026-10-02 13:01:00'),
(131, 382, 53, 'match', 376, 22, 658, '2026-08-13', 19, 4, '2026-08-13 16:04:00'),
(132, 382, 6, 'flashcards', 380, 16, 434, '2026-08-23', 23, 7, '2026-08-23 20:52:00'),
(133, 382, 9, 'true_false', 401, 24, 194, '2026-09-20', 23, 7, '2026-09-20 20:06:00'),
(134, 383, 61, 'memory', 314, 24, 403, '2026-10-05', 6, 1, '2026-10-05 03:50:00'),
(135, 383, 22, 'memory', 402, 22, 376, '2026-10-04', 8, 7, '2026-10-04 05:50:00'),
(136, 383, 22, 'speed_round', 402, 9, 681, '2026-10-03', 20, 6, '2026-10-03 17:09:00'),
(137, 383, 18, 'test', 404, 6, 863, '2026-10-02', 8, 5, '2026-10-02 05:57:00'),
(138, 383, 11, 'speed_round', 385, 5, 95, '2026-10-01', 22, 4, '2026-10-01 19:17:00'),
(139, 383, 37, 'flashcards', 384, 12, 346, '2026-09-30', 16, 3, '2026-09-30 13:45:00'),
(140, 383, 7, 'speed_round', 387, 15, 466, '2026-09-29', 16, 2, '2026-09-29 13:15:00'),
(141, 383, 11, 'memory', 385, 19, 510, '2026-09-28', 23, 1, '2026-09-28 20:04:00'),
(142, 383, 28, 'memory', 384, 6, 875, '2026-09-27', 22, 7, '2026-09-27 19:19:00'),
(143, 383, 3, 'speed_round', 389, 9, 532, '2026-09-26', 14, 6, '2026-09-26 11:56:00'),
(144, 383, 18, 'speed_round', 404, 23, 840, '2026-09-25', 19, 5, '2026-09-25 16:16:00'),
(145, 383, 25, 'flashcards', 393, 25, 109, '2026-09-08', 14, 2, '2026-09-08 11:16:00'),
(146, 383, 49, 'match', 378, 24, 179, '2026-09-29', 19, 2, '2026-09-29 16:43:00'),
(147, 383, 58, 'flashcards', 314, 12, 885, '2026-09-16', 8, 3, '2026-09-16 05:21:00'),
(148, 383, 51, 'flashcards', 392, 14, 795, '2026-09-23', 22, 3, '2026-09-23 19:38:00'),
(149, 383, 26, 'flashcards', 400, 12, 436, '2026-08-31', 20, 1, '2026-08-31 17:15:00'),
(150, 383, 45, 'speed_round', 380, 10, 275, '2026-08-23', 6, 7, '2026-08-23 03:36:00'),
(151, 383, 58, 'memory', 314, 5, 810, '2026-08-15', 19, 6, '2026-08-15 16:11:00'),
(152, 383, 35, 'speed_round', 400, 8, 124, '2026-09-04', 23, 5, '2026-09-04 20:00:00'),
(153, 383, 57, 'flashcards', 314, 15, 272, '2026-09-15', 22, 2, '2026-09-15 19:02:00'),
(154, 383, 48, 'memory', 401, 12, 405, '2026-09-16', 21, 3, '2026-09-16 18:54:00'),
(155, 383, 45, 'memory', 380, 18, 356, '2026-10-04', 6, 7, '2026-10-04 03:54:00'),
(156, 383, 40, 'flashcards', 375, 9, 609, '2026-09-14', 17, 1, '2026-09-14 14:58:00'),
(157, 383, 12, 'flashcards', 392, 24, 405, '2026-09-24', 16, 4, '2026-09-24 13:59:00'),
(158, 383, 21, 'speed_round', 395, 15, 187, '2026-10-01', 19, 4, '2026-10-01 16:12:00'),
(159, 383, 59, 'match', 314, 19, 487, '2026-09-01', 22, 2, '2026-09-01 19:20:00'),
(160, 383, 1, 'memory', 375, 7, 634, '2026-09-11', 21, 5, '2026-09-11 18:51:00'),
(161, 383, 15, 'flashcards', 383, 7, 168, '2026-08-15', 16, 6, '2026-08-15 13:23:00'),
(162, 384, 24, 'speed_round', 386, 21, 368, '2026-10-05', 6, 1, '2026-10-05 03:05:00'),
(163, 384, 37, 'test', 384, 6, 518, '2026-10-04', 21, 7, '2026-10-04 18:31:00'),
(164, 384, 9, 'speed_round', 401, 9, 679, '2026-10-03', 6, 6, '2026-10-03 03:06:00'),
(165, 384, 22, 'flashcards', 402, 21, 357, '2026-10-02', 16, 5, '2026-10-02 13:47:00'),
(166, 384, 10, 'memory', 378, 11, 862, '2026-10-01', 17, 4, '2026-10-01 14:52:00'),
(167, 384, 45, 'test', 380, 25, 532, '2026-09-30', 23, 3, '2026-09-30 20:23:00'),
(168, 384, 11, 'match', 385, 7, 636, '2026-09-29', 22, 2, '2026-09-29 19:09:00'),
(169, 384, 1, 'true_false', 375, 12, 80, '2026-09-28', 8, 1, '2026-09-28 05:25:00'),
(170, 384, 46, 'match', 387, 15, 505, '2026-09-27', 20, 7, '2026-09-27 17:07:00'),
(171, 384, 40, 'memory', 375, 20, 416, '2026-09-26', 8, 6, '2026-09-26 05:06:00'),
(172, 384, 44, 'flashcards', 403, 12, 828, '2026-10-01', 14, 4, '2026-10-01 11:57:00'),
(173, 384, 61, 'flashcards', 314, 8, 593, '2026-09-03', 14, 4, '2026-09-03 11:51:00'),
(174, 384, 58, 'test', 314, 6, 321, '2026-08-23', 17, 7, '2026-08-23 14:16:00'),
(175, 384, 28, 'test', 384, 16, 439, '2026-08-29', 6, 6, '2026-08-29 03:30:00'),
(176, 384, 47, 'flashcards', 394, 11, 235, '2026-09-25', 8, 5, '2026-09-25 05:44:00'),
(177, 384, 11, 'flashcards', 385, 14, 351, '2026-08-30', 8, 7, '2026-08-30 05:58:00'),
(178, 384, 13, 'flashcards', 399, 16, 717, '2026-09-13', 17, 7, '2026-09-13 14:29:00'),
(179, 384, 51, 'test', 392, 4, 749, '2026-09-24', 22, 4, '2026-09-24 19:32:00'),
(180, 385, 49, 'speed_round', 378, 17, 840, '2026-10-07', 17, 3, '2026-10-07 14:54:00'),
(181, 385, 16, 'speed_round', 390, 6, 627, '2026-10-06', 20, 2, '2026-10-06 17:43:00'),
(182, 385, 44, 'flashcards', 403, 18, 313, '2026-10-05', 19, 1, '2026-10-05 16:34:00'),
(183, 385, 34, 'flashcards', 393, 10, 83, '2026-10-04', 22, 7, '2026-10-04 19:45:00'),
(184, 385, 11, 'test', 385, 16, 582, '2026-10-03', 16, 6, '2026-10-03 13:29:00'),
(185, 385, 13, 'flashcards', 399, 21, 836, '2026-10-02', 6, 5, '2026-10-02 03:21:00'),
(186, 385, 7, 'speed_round', 387, 10, 522, '2026-10-01', 21, 4, '2026-10-01 18:05:00'),
(187, 385, 24, 'match', 386, 14, 608, '2026-09-30', 22, 3, '2026-09-30 19:47:00'),
(188, 385, 46, 'true_false', 387, 22, 582, '2026-09-29', 22, 2, '2026-09-29 19:30:00'),
(189, 385, 55, 'memory', 390, 21, 627, '2026-09-28', 6, 1, '2026-09-28 03:23:00'),
(190, 385, 4, 'flashcards', 396, 23, 406, '2026-08-26', 21, 3, '2026-08-26 18:11:00'),
(191, 385, 36, 'true_false', 377, 23, 662, '2026-09-22', 8, 2, '2026-09-22 05:00:00'),
(192, 385, 1, 'memory', 375, 23, 134, '2026-09-09', 8, 3, '2026-09-09 05:57:00'),
(193, 385, 4, 'flashcards', 396, 6, 798, '2026-08-14', 8, 5, '2026-08-14 05:09:00'),
(194, 385, 53, 'true_false', 376, 12, 619, '2026-09-13', 8, 7, '2026-09-13 05:55:00'),
(195, 385, 45, 'test', 380, 15, 195, '2026-08-12', 23, 3, '2026-08-12 20:31:00'),
(196, 385, 37, 'flashcards', 384, 5, 800, '2026-08-12', 14, 3, '2026-08-12 11:20:00'),
(197, 385, 20, 'true_false', 388, 7, 446, '2026-09-23', 20, 3, '2026-09-23 17:20:00'),
(198, 385, 47, 'flashcards', 394, 21, 423, '2026-09-02', 20, 3, '2026-09-02 17:57:00'),
(199, 385, 36, 'speed_round', 377, 5, 502, '2026-09-19', 19, 6, '2026-09-19 16:31:00'),
(200, 385, 60, 'match', 314, 11, 274, '2026-09-13', 23, 7, '2026-09-13 20:47:00'),
(201, 385, 9, 'speed_round', 401, 17, 184, '2026-09-16', 20, 3, '2026-09-16 17:47:00'),
(202, 385, 3, 'true_false', 389, 22, 231, '2026-09-12', 19, 6, '2026-09-12 16:45:00'),
(203, 385, 22, 'flashcards', 402, 10, 626, '2026-08-29', 6, 6, '2026-08-29 03:23:00'),
(204, 385, 43, 'match', 396, 9, 482, '2026-08-31', 16, 1, '2026-08-31 13:59:00'),
(205, 385, 34, 'flashcards', 393, 22, 615, '2026-08-31', 20, 1, '2026-08-31 17:35:00'),
(206, 385, 9, 'flashcards', 401, 13, 414, '2026-08-28', 22, 5, '2026-08-28 19:08:00'),
(207, 385, 61, 'speed_round', 314, 12, 650, '2026-10-03', 23, 6, '2026-10-03 20:26:00'),
(208, 386, 15, 'memory', 383, 16, 559, '2026-10-07', 21, 3, '2026-10-07 18:18:00'),
(209, 386, 45, 'memory', 380, 13, 801, '2026-10-06', 6, 2, '2026-10-06 03:55:00'),
(210, 386, 18, 'flashcards', 404, 23, 119, '2026-10-05', 20, 1, '2026-10-05 17:38:00'),
(211, 386, 2, 'test', 382, 22, 185, '2026-10-04', 23, 7, '2026-10-04 20:23:00'),
(212, 386, 61, 'test', 314, 24, 221, '2026-10-03', 23, 6, '2026-10-03 20:08:00'),
(213, 386, 21, 'flashcards', 395, 5, 391, '2026-10-02', 20, 5, '2026-10-02 17:34:00'),
(214, 386, 45, 'true_false', 380, 21, 730, '2026-10-01', 21, 4, '2026-10-01 18:55:00'),
(215, 386, 36, 'memory', 377, 9, 713, '2026-09-30', 14, 3, '2026-09-30 11:56:00'),
(216, 386, 60, 'test', 314, 22, 373, '2026-09-29', 6, 2, '2026-09-29 03:45:00'),
(217, 386, 31, 'true_false', 402, 9, 879, '2026-09-28', 23, 1, '2026-09-28 20:06:00'),
(218, 386, 61, 'test', 314, 11, 131, '2026-09-27', 14, 7, '2026-09-27 11:29:00'),
(219, 386, 57, 'match', 314, 9, 500, '2026-09-26', 14, 6, '2026-09-26 11:59:00'),
(220, 386, 12, 'true_false', 392, 15, 664, '2026-09-17', 20, 4, '2026-09-17 17:17:00'),
(221, 386, 48, 'flashcards', 401, 24, 586, '2026-09-19', 23, 6, '2026-09-19 20:28:00'),
(222, 386, 45, 'flashcards', 380, 19, 689, '2026-08-28', 22, 5, '2026-08-28 19:59:00'),
(223, 386, 58, 'flashcards', 314, 20, 660, '2026-09-15', 20, 2, '2026-09-15 17:46:00'),
(224, 386, 56, 'test', 397, 13, 129, '2026-08-19', 14, 3, '2026-08-19 11:56:00'),
(225, 386, 49, 'true_false', 378, 25, 363, '2026-08-15', 20, 6, '2026-08-15 17:33:00'),
(226, 386, 46, 'speed_round', 387, 11, 702, '2026-09-10', 6, 4, '2026-09-10 03:47:00'),
(227, 386, 42, 'test', 389, 25, 691, '2026-08-29', 17, 6, '2026-08-29 14:55:00'),
(228, 386, 21, 'match', 395, 8, 727, '2026-09-06', 17, 7, '2026-09-06 14:50:00'),
(229, 386, 26, 'match', 400, 22, 99, '2026-10-04', 22, 7, '2026-10-04 19:26:00'),
(230, 386, 51, 'speed_round', 392, 6, 428, '2026-08-29', 14, 6, '2026-08-29 11:30:00'),
(231, 386, 4, 'flashcards', 396, 5, 347, '2026-09-06', 19, 7, '2026-09-06 16:18:00'),
(232, 386, 16, 'true_false', 390, 9, 546, '2026-09-09', 22, 3, '2026-09-09 19:28:00'),
(233, 386, 59, 'test', 314, 8, 852, '2026-09-05', 20, 6, '2026-09-05 17:00:00'),
(234, 386, 24, 'memory', 386, 9, 750, '2026-09-06', 23, 7, '2026-09-06 20:03:00'),
(235, 386, 39, 'flashcards', 398, 4, 364, '2026-09-26', 23, 6, '2026-09-26 20:00:00'),
(236, 386, 46, 'test', 387, 25, 507, '2026-08-24', 23, 1, '2026-08-24 20:37:00'),
(237, 386, 55, 'memory', 390, 6, 134, '2026-09-20', 19, 7, '2026-09-20 16:06:00'),
(238, 387, 24, 'memory', 386, 12, 684, '2026-10-07', 14, 3, '2026-10-07 11:35:00'),
(239, 387, 56, 'flashcards', 397, 4, 798, '2026-10-06', 23, 2, '2026-10-06 20:21:00'),
(240, 387, 24, 'match', 386, 17, 898, '2026-10-05', 17, 1, '2026-10-05 14:39:00'),
(241, 387, 9, 'flashcards', 401, 6, 250, '2026-10-04', 17, 7, '2026-10-04 14:05:00'),
(242, 387, 12, 'flashcards', 392, 10, 759, '2026-10-03', 14, 6, '2026-10-03 11:17:00'),
(243, 387, 17, 'match', 397, 9, 686, '2026-10-02', 14, 5, '2026-10-02 11:34:00'),
(244, 387, 6, 'speed_round', 380, 19, 321, '2026-08-17', 16, 1, '2026-08-17 13:53:00'),
(245, 387, 27, 'speed_round', 377, 7, 548, '2026-09-06', 14, 7, '2026-09-06 11:15:00'),
(246, 387, 28, 'speed_round', 384, 11, 376, '2026-10-01', 19, 4, '2026-10-01 16:10:00'),
(247, 387, 51, 'memory', 392, 24, 679, '2026-08-27', 14, 4, '2026-08-27 11:21:00'),
(248, 387, 17, 'match', 397, 9, 788, '2026-08-18', 19, 2, '2026-08-18 16:06:00'),
(249, 387, 12, 'flashcards', 392, 11, 629, '2026-09-16', 19, 3, '2026-09-16 16:58:00'),
(250, 387, 46, 'true_false', 387, 15, 857, '2026-09-26', 16, 6, '2026-09-26 13:30:00'),
(251, 387, 55, 'flashcards', 390, 17, 600, '2026-09-15', 19, 2, '2026-09-15 16:22:00'),
(252, 387, 20, 'flashcards', 388, 13, 367, '2026-09-01', 20, 2, '2026-09-01 17:02:00'),
(253, 387, 57, 'flashcards', 314, 25, 194, '2026-08-16', 17, 7, '2026-08-16 14:03:00'),
(254, 387, 13, 'test', 399, 8, 896, '2026-08-18', 6, 2, '2026-08-18 03:14:00'),
(255, 387, 47, 'flashcards', 394, 8, 118, '2026-09-15', 17, 2, '2026-09-15 14:55:00'),
(256, 387, 48, 'match', 401, 5, 318, '2026-09-18', 6, 5, '2026-09-18 03:11:00'),
(257, 387, 34, 'speed_round', 393, 9, 458, '2026-09-13', 6, 7, '2026-09-13 03:28:00'),
(258, 387, 6, 'memory', 380, 7, 410, '2026-09-22', 17, 2, '2026-09-22 14:26:00'),
(259, 387, 46, 'flashcards', 387, 22, 508, '2026-09-19', 23, 6, '2026-09-19 20:38:00'),
(260, 387, 43, 'match', 396, 18, 211, '2026-09-25', 20, 5, '2026-09-25 17:45:00'),
(261, 387, 11, 'flashcards', 385, 10, 266, '2026-08-16', 21, 7, '2026-08-16 18:11:00'),
(262, 387, 11, 'true_false', 385, 17, 685, '2026-08-26', 20, 3, '2026-08-26 17:23:00'),
(263, 388, 40, 'flashcards', 375, 15, 378, '2026-10-09', 6, 5, '2026-10-09 03:35:00'),
(264, 388, 42, 'memory', 389, 20, 663, '2026-09-20', 21, 7, '2026-09-20 18:39:00'),
(265, 388, 13, 'flashcards', 399, 13, 514, '2026-09-16', 20, 3, '2026-09-16 17:00:00'),
(266, 388, 11, 'test', 385, 20, 646, '2026-08-13', 8, 4, '2026-08-13 05:07:00'),
(267, 388, 3, 'flashcards', 389, 23, 786, '2026-09-06', 6, 7, '2026-09-06 03:17:00'),
(268, 388, 21, 'flashcards', 395, 9, 649, '2026-09-07', 20, 1, '2026-09-07 17:33:00'),
(269, 388, 20, 'test', 388, 5, 243, '2026-09-05', 8, 6, '2026-09-05 05:53:00'),
(270, 388, 53, 'speed_round', 376, 6, 453, '2026-08-19', 21, 3, '2026-08-19 18:29:00'),
(271, 388, 28, 'flashcards', 384, 16, 653, '2026-09-12', 23, 6, '2026-09-12 20:52:00'),
(272, 388, 36, 'flashcards', 377, 16, 813, '2026-09-10', 19, 4, '2026-09-10 16:46:00'),
(273, 388, 42, 'speed_round', 389, 11, 637, '2026-09-10', 20, 4, '2026-09-10 17:01:00'),
(274, 388, 18, 'memory', 404, 18, 73, '2026-08-16', 20, 7, '2026-08-16 17:27:00'),
(275, 388, 39, 'speed_round', 398, 11, 141, '2026-08-31', 17, 1, '2026-08-31 14:05:00'),
(276, 388, 31, 'true_false', 402, 10, 249, '2026-08-22', 21, 6, '2026-08-22 18:10:00'),
(277, 388, 24, 'speed_round', 386, 13, 194, '2026-08-26', 16, 3, '2026-08-26 13:42:00'),
(278, 388, 33, 'memory', 386, 13, 247, '2026-09-30', 16, 3, '2026-09-30 13:08:00'),
(279, 388, 49, 'flashcards', 378, 11, 162, '2026-08-19', 21, 3, '2026-08-19 18:41:00'),
(280, 388, 47, 'memory', 394, 11, 829, '2026-09-26', 6, 6, '2026-09-26 03:55:00'),
(281, 388, 31, 'true_false', 402, 14, 331, '2026-09-06', 21, 7, '2026-09-06 18:09:00'),
(282, 389, 4, 'flashcards', 396, 8, 180, '2026-10-07', 14, 3, '2026-10-07 11:42:00'),
(283, 389, 29, 'speed_round', 388, 20, 195, '2026-10-06', 8, 2, '2026-10-06 05:45:00'),
(284, 389, 18, 'match', 404, 12, 791, '2026-08-26', 6, 3, '2026-08-26 03:56:00'),
(285, 389, 38, 'true_false', 391, 22, 612, '2026-09-14', 23, 1, '2026-09-14 20:30:00'),
(286, 389, 55, 'speed_round', 390, 17, 381, '2026-08-25', 6, 2, '2026-08-25 03:21:00'),
(287, 389, 17, 'match', 397, 11, 445, '2026-09-10', 20, 4, '2026-09-10 17:51:00'),
(288, 389, 1, 'match', 375, 24, 356, '2026-08-19', 8, 3, '2026-08-19 05:51:00'),
(289, 389, 9, 'true_false', 401, 24, 498, '2026-09-08', 14, 2, '2026-09-08 11:53:00'),
(290, 389, 16, 'match', 390, 11, 754, '2026-09-02', 22, 3, '2026-09-02 19:13:00'),
(291, 389, 44, 'flashcards', 403, 16, 704, '2026-08-20', 19, 4, '2026-08-20 16:34:00'),
(292, 389, 21, 'speed_round', 395, 4, 824, '2026-09-03', 19, 4, '2026-09-03 16:47:00'),
(293, 389, 17, 'flashcards', 397, 15, 671, '2026-08-12', 19, 3, '2026-08-12 16:38:00'),
(294, 389, 53, 'flashcards', 376, 14, 417, '2026-09-07', 6, 1, '2026-09-07 03:56:00'),
(295, 389, 33, 'flashcards', 386, 14, 396, '2026-09-25', 22, 5, '2026-09-25 19:02:00'),
(296, 389, 61, 'test', 314, 25, 145, '2026-09-18', 19, 5, '2026-09-18 16:18:00'),
(297, 390, 60, 'true_false', 314, 15, 422, '2026-10-07', 23, 3, '2026-10-07 20:07:00'),
(298, 390, 27, 'flashcards', 377, 7, 857, '2026-10-06', 23, 2, '2026-10-06 20:26:00'),
(299, 390, 54, 'flashcards', 383, 5, 264, '2026-10-05', 21, 1, '2026-10-05 18:09:00'),
(300, 390, 53, 'speed_round', 376, 4, 625, '2026-10-04', 16, 7, '2026-10-04 13:19:00'),
(301, 390, 25, 'true_false', 393, 14, 299, '2026-10-03', 19, 6, '2026-10-03 16:27:00'),
(302, 390, 54, 'flashcards', 383, 17, 363, '2026-10-02', 14, 5, '2026-10-02 11:37:00'),
(303, 390, 20, 'match', 388, 17, 616, '2026-10-01', 8, 4, '2026-10-01 05:57:00'),
(304, 390, 1, 'match', 375, 15, 674, '2026-09-30', 8, 3, '2026-09-30 05:33:00'),
(305, 390, 16, 'speed_round', 390, 18, 732, '2026-09-29', 17, 2, '2026-09-29 14:33:00'),
(306, 390, 43, 'memory', 396, 15, 325, '2026-09-18', 8, 5, '2026-09-18 05:56:00'),
(307, 390, 11, 'match', 385, 13, 697, '2026-09-19', 22, 6, '2026-09-19 19:06:00'),
(308, 390, 51, 'memory', 392, 8, 551, '2026-09-02', 14, 3, '2026-09-02 11:29:00'),
(309, 390, 53, 'flashcards', 376, 19, 434, '2026-08-21', 23, 5, '2026-08-21 20:29:00'),
(310, 390, 57, 'test', 314, 21, 565, '2026-09-30', 16, 3, '2026-09-30 13:54:00'),
(311, 390, 7, 'flashcards', 387, 18, 341, '2026-09-28', 14, 1, '2026-09-28 11:02:00'),
(312, 390, 48, 'test', 401, 24, 585, '2026-09-11', 21, 5, '2026-09-11 18:59:00'),
(313, 390, 13, 'flashcards', 399, 25, 645, '2026-10-03', 17, 6, '2026-10-03 14:07:00'),
(314, 390, 42, 'flashcards', 389, 12, 505, '2026-08-18', 8, 2, '2026-08-18 05:10:00'),
(315, 390, 17, 'flashcards', 397, 15, 575, '2026-09-10', 19, 4, '2026-09-10 16:52:00'),
(316, 390, 12, 'test', 392, 8, 255, '2026-08-13', 8, 4, '2026-08-13 05:16:00'),
(317, 390, 21, 'flashcards', 395, 8, 362, '2026-08-15', 6, 6, '2026-08-15 03:11:00'),
(318, 391, 42, 'test', 389, 7, 834, '2026-10-07', 20, 3, '2026-10-07 17:58:00'),
(319, 391, 51, 'speed_round', 392, 18, 812, '2026-10-06', 21, 2, '2026-10-06 18:00:00'),
(320, 391, 36, 'speed_round', 377, 11, 368, '2026-10-05', 6, 1, '2026-10-05 03:17:00'),
(321, 391, 34, 'speed_round', 393, 12, 608, '2026-10-04', 22, 7, '2026-10-04 19:48:00'),
(322, 391, 21, 'true_false', 395, 4, 569, '2026-10-03', 6, 6, '2026-10-03 03:06:00'),
(323, 391, 36, 'match', 377, 6, 740, '2026-10-02', 16, 5, '2026-10-02 13:31:00'),
(324, 391, 46, 'memory', 387, 18, 854, '2026-10-01', 16, 4, '2026-10-01 13:06:00'),
(325, 391, 22, 'test', 402, 18, 216, '2026-09-30', 20, 3, '2026-09-30 17:32:00'),
(326, 391, 15, 'flashcards', 383, 19, 645, '2026-09-29', 21, 2, '2026-09-29 18:03:00'),
(327, 391, 55, 'true_false', 390, 8, 69, '2026-08-25', 19, 2, '2026-08-25 16:00:00'),
(328, 391, 13, 'test', 399, 19, 355, '2026-09-06', 19, 7, '2026-09-06 16:22:00'),
(329, 391, 36, 'flashcards', 377, 13, 181, '2026-08-28', 20, 5, '2026-08-28 17:36:00'),
(330, 391, 21, 'speed_round', 395, 11, 636, '2026-09-27', 6, 7, '2026-09-27 03:23:00'),
(331, 391, 15, 'memory', 383, 7, 791, '2026-09-11', 21, 5, '2026-09-11 18:04:00'),
(332, 392, 61, 'true_false', 314, 14, 132, '2026-10-07', 22, 3, '2026-10-07 19:25:00'),
(333, 392, 43, 'test', 396, 14, 439, '2026-10-06', 23, 2, '2026-10-06 20:42:00'),
(334, 392, 51, 'match', 392, 15, 353, '2026-10-05', 6, 1, '2026-10-05 03:30:00'),
(335, 392, 7, 'speed_round', 387, 18, 115, '2026-10-04', 17, 7, '2026-10-04 14:53:00'),
(336, 392, 27, 'memory', 377, 24, 216, '2026-10-03', 6, 6, '2026-10-03 03:00:00'),
(337, 392, 59, 'match', 314, 10, 877, '2026-10-02', 20, 5, '2026-10-02 17:05:00'),
(338, 392, 61, 'true_false', 314, 20, 546, '2026-10-01', 23, 4, '2026-10-01 20:19:00'),
(339, 392, 40, 'true_false', 375, 20, 799, '2026-09-30', 20, 3, '2026-09-30 17:25:00'),
(340, 392, 7, 'flashcards', 387, 24, 674, '2026-09-29', 23, 2, '2026-09-29 20:06:00'),
(341, 392, 55, 'test', 390, 21, 687, '2026-09-28', 19, 1, '2026-09-28 16:26:00'),
(342, 392, 35, 'speed_round', 400, 16, 298, '2026-09-27', 6, 7, '2026-09-27 03:01:00'),
(343, 392, 59, 'memory', 314, 18, 599, '2026-09-26', 8, 6, '2026-09-26 05:12:00'),
(344, 392, 53, 'true_false', 376, 8, 698, '2026-09-28', 23, 1, '2026-09-28 20:06:00'),
(345, 392, 3, 'true_false', 389, 24, 378, '2026-08-14', 14, 5, '2026-08-14 11:25:00'),
(346, 392, 29, 'flashcards', 388, 21, 636, '2026-08-18', 6, 2, '2026-08-18 03:22:00'),
(347, 392, 1, 'speed_round', 375, 7, 820, '2026-09-03', 19, 4, '2026-09-03 16:33:00'),
(348, 392, 16, 'memory', 390, 14, 723, '2026-08-22', 23, 6, '2026-08-22 20:22:00'),
(349, 392, 18, 'flashcards', 404, 24, 152, '2026-09-19', 21, 6, '2026-09-19 18:12:00'),
(350, 392, 34, 'true_false', 393, 22, 694, '2026-10-04', 16, 7, '2026-10-04 13:00:00'),
(351, 392, 11, 'flashcards', 385, 4, 760, '2026-09-13', 14, 7, '2026-09-13 11:55:00'),
(352, 392, 34, 'test', 393, 4, 136, '2026-09-02', 16, 3, '2026-09-02 13:04:00'),
(353, 392, 6, 'memory', 380, 10, 442, '2026-09-22', 8, 2, '2026-09-22 05:08:00'),
(354, 392, 57, 'true_false', 314, 20, 177, '2026-08-11', 8, 2, '2026-08-11 05:41:00'),
(355, 392, 56, 'test', 397, 25, 250, '2026-08-18', 8, 2, '2026-08-18 05:50:00'),
(356, 392, 18, 'true_false', 404, 23, 295, '2026-09-24', 19, 4, '2026-09-24 16:52:00'),
(357, 392, 26, 'speed_round', 400, 16, 66, '2026-09-28', 22, 1, '2026-09-28 19:05:00'),
(358, 392, 48, 'flashcards', 401, 4, 877, '2026-09-06', 22, 7, '2026-09-06 19:39:00'),
(359, 392, 4, 'memory', 396, 20, 196, '2026-09-09', 16, 3, '2026-09-09 13:05:00'),
(360, 392, 43, 'test', 396, 25, 522, '2026-09-27', 20, 7, '2026-09-27 17:32:00'),
(361, 392, 9, 'test', 401, 23, 91, '2026-09-22', 19, 2, '2026-09-22 16:31:00'),
(362, 393, 34, 'flashcards', 393, 25, 813, '2026-10-10', 20, 6, '2026-10-10 17:27:00'),
(363, 393, 60, 'flashcards', 314, 21, 445, '2026-10-09', 17, 5, '2026-10-09 14:28:00'),
(364, 393, 54, 'speed_round', 383, 6, 154, '2026-10-08', 19, 4, '2026-10-08 16:39:00'),
(365, 393, 9, 'true_false', 401, 12, 792, '2026-10-07', 19, 3, '2026-10-07 16:41:00'),
(366, 393, 47, 'flashcards', 394, 17, 843, '2026-10-06', 22, 2, '2026-10-06 19:46:00'),
(367, 393, 33, 'flashcards', 386, 19, 478, '2026-10-05', 23, 1, '2026-10-05 20:42:00'),
(368, 393, 1, 'flashcards', 375, 16, 687, '2026-10-04', 14, 7, '2026-10-04 11:27:00'),
(369, 393, 9, 'test', 401, 10, 153, '2026-10-03', 14, 6, '2026-10-03 11:22:00'),
(370, 393, 12, 'match', 392, 10, 894, '2026-10-02', 19, 5, '2026-10-02 16:57:00'),
(371, 393, 4, 'match', 396, 7, 378, '2026-09-23', 6, 3, '2026-09-23 03:49:00'),
(372, 393, 21, 'flashcards', 395, 22, 146, '2026-08-17', 20, 1, '2026-08-17 17:32:00'),
(373, 393, 49, 'flashcards', 378, 11, 878, '2026-08-21', 16, 5, '2026-08-21 13:24:00'),
(374, 393, 43, 'test', 396, 5, 440, '2026-10-01', 16, 4, '2026-10-01 13:49:00'),
(375, 393, 12, 'test', 392, 11, 349, '2026-09-29', 8, 2, '2026-09-29 05:43:00'),
(376, 393, 31, 'speed_round', 402, 24, 164, '2026-08-18', 20, 2, '2026-08-18 17:09:00'),
(377, 393, 43, 'flashcards', 396, 8, 541, '2026-08-17', 14, 1, '2026-08-17 11:10:00'),
(378, 393, 49, 'flashcards', 378, 7, 678, '2026-08-12', 20, 3, '2026-08-12 17:56:00'),
(379, 393, 51, 'memory', 392, 21, 845, '2026-09-14', 21, 1, '2026-09-14 18:08:00'),
(380, 393, 53, 'flashcards', 376, 17, 829, '2026-08-13', 23, 4, '2026-08-13 20:03:00'),
(381, 393, 13, 'memory', 399, 10, 888, '2026-08-22', 23, 6, '2026-08-22 20:29:00'),
(382, 393, 45, 'speed_round', 380, 6, 670, '2026-09-29', 14, 2, '2026-09-29 11:24:00'),
(383, 393, 6, 'speed_round', 380, 16, 321, '2026-08-27', 19, 4, '2026-08-27 16:51:00'),
(384, 393, 48, 'flashcards', 401, 24, 520, '2026-09-05', 19, 6, '2026-09-05 16:20:00'),
(385, 393, 15, 'flashcards', 383, 4, 158, '2026-09-22', 23, 2, '2026-09-22 20:07:00'),
(386, 393, 40, 'flashcards', 375, 15, 536, '2026-09-07', 8, 1, '2026-09-07 05:06:00'),
(387, 393, 15, 'test', 383, 20, 419, '2026-09-05', 14, 6, '2026-09-05 11:43:00'),
(388, 394, 60, 'flashcards', 314, 23, 106, '2026-10-10', 6, 6, '2026-10-10 03:37:00'),
(389, 394, 40, 'flashcards', 375, 15, 60, '2026-10-09', 21, 5, '2026-10-09 18:17:00'),
(390, 394, 59, 'memory', 314, 14, 284, '2026-10-08', 19, 4, '2026-10-08 16:53:00'),
(391, 394, 25, 'flashcards', 393, 23, 880, '2026-10-07', 22, 3, '2026-10-07 19:02:00'),
(392, 394, 59, 'true_false', 314, 16, 206, '2026-10-06', 17, 2, '2026-10-06 14:09:00'),
(393, 394, 43, 'true_false', 396, 15, 841, '2026-10-05', 20, 1, '2026-10-05 17:00:00'),
(394, 394, 36, 'match', 377, 23, 676, '2026-10-04', 6, 7, '2026-10-04 03:26:00'),
(395, 394, 1, 'match', 375, 24, 144, '2026-10-03', 17, 6, '2026-10-03 14:25:00'),
(396, 394, 7, 'test', 387, 14, 532, '2026-09-30', 21, 3, '2026-09-30 18:45:00'),
(397, 394, 40, 'flashcards', 375, 12, 263, '2026-09-17', 19, 4, '2026-09-17 16:21:00'),
(398, 394, 20, 'speed_round', 388, 16, 260, '2026-08-20', 14, 4, '2026-08-20 11:15:00'),
(399, 394, 44, 'memory', 403, 19, 248, '2026-08-21', 16, 5, '2026-08-21 13:18:00'),
(400, 394, 12, 'match', 392, 4, 234, '2026-09-21', 17, 1, '2026-09-21 14:59:00'),
(401, 394, 33, 'memory', 386, 7, 183, '2026-09-16', 20, 3, '2026-09-16 17:37:00'),
(402, 394, 10, 'flashcards', 378, 5, 675, '2026-09-14', 14, 1, '2026-09-14 11:23:00'),
(403, 394, 10, 'test', 378, 16, 526, '2026-09-13', 17, 7, '2026-09-13 14:47:00'),
(404, 394, 22, 'match', 402, 16, 240, '2026-08-23', 14, 7, '2026-08-23 11:18:00'),
(405, 394, 20, 'memory', 388, 24, 894, '2026-09-13', 16, 7, '2026-09-13 13:47:00'),
(406, 394, 57, 'match', 314, 10, 698, '2026-08-15', 17, 6, '2026-08-15 14:17:00'),
(407, 394, 7, 'memory', 387, 18, 765, '2026-09-10', 8, 4, '2026-09-10 05:37:00'),
(408, 394, 36, 'speed_round', 377, 24, 427, '2026-09-06', 22, 7, '2026-09-06 19:06:00'),
(409, 394, 16, 'match', 390, 21, 513, '2026-08-30', 21, 7, '2026-08-30 18:59:00'),
(410, 394, 13, 'speed_round', 399, 12, 381, '2026-09-19', 14, 6, '2026-09-19 11:25:00'),
(411, 394, 60, 'flashcards', 314, 11, 426, '2026-09-30', 23, 3, '2026-09-30 20:16:00'),
(412, 394, 53, 'flashcards', 376, 17, 837, '2026-09-25', 21, 5, '2026-09-25 18:55:00'),
(413, 394, 12, 'flashcards', 392, 9, 899, '2026-08-24', 19, 1, '2026-08-24 16:18:00'),
(414, 394, 54, 'flashcards', 383, 4, 745, '2026-08-31', 16, 1, '2026-08-31 13:03:00'),
(415, 394, 58, 'test', 314, 19, 534, '2026-08-29', 14, 6, '2026-08-29 11:52:00'),
(416, 395, 43, 'flashcards', 396, 20, 407, '2026-10-07', 23, 3, '2026-10-07 20:34:00'),
(417, 395, 45, 'flashcards', 380, 24, 545, '2026-10-06', 22, 2, '2026-10-06 19:32:00'),
(418, 395, 35, 'test', 400, 22, 204, '2026-10-05', 8, 1, '2026-10-05 05:26:00'),
(419, 395, 13, 'speed_round', 399, 6, 665, '2026-10-04', 21, 7, '2026-10-04 18:22:00'),
(420, 395, 51, 'flashcards', 392, 7, 82, '2026-10-03', 23, 6, '2026-10-03 20:07:00'),
(421, 395, 37, 'speed_round', 384, 7, 844, '2026-08-27', 14, 4, '2026-08-27 11:18:00'),
(422, 395, 12, 'true_false', 392, 25, 110, '2026-08-11', 6, 2, '2026-08-11 03:58:00'),
(423, 395, 31, 'flashcards', 402, 4, 213, '2026-09-26', 8, 6, '2026-09-26 05:27:00'),
(424, 395, 35, 'flashcards', 400, 19, 840, '2026-08-24', 22, 1, '2026-08-24 19:03:00'),
(425, 395, 54, 'test', 383, 10, 737, '2026-09-24', 22, 4, '2026-09-24 19:20:00'),
(426, 395, 16, 'flashcards', 390, 13, 448, '2026-09-23', 14, 3, '2026-09-23 11:20:00'),
(427, 395, 15, 'flashcards', 383, 12, 426, '2026-09-28', 8, 1, '2026-09-28 05:49:00'),
(428, 395, 27, 'speed_round', 377, 17, 468, '2026-09-02', 14, 3, '2026-09-02 11:37:00'),
(429, 395, 2, 'test', 382, 12, 321, '2026-08-23', 20, 7, '2026-08-23 17:44:00'),
(430, 395, 54, 'flashcards', 383, 16, 163, '2026-09-30', 19, 3, '2026-09-30 16:07:00'),
(431, 396, 16, 'flashcards', 390, 7, 747, '2026-10-08', 16, 4, '2026-10-08 13:23:00'),
(432, 396, 36, 'flashcards', 377, 17, 344, '2026-10-07', 14, 3, '2026-10-07 11:08:00'),
(433, 396, 44, 'speed_round', 403, 16, 631, '2026-10-06', 21, 2, '2026-10-06 18:23:00'),
(434, 396, 60, 'match', 314, 25, 869, '2026-10-05', 16, 1, '2026-10-05 13:51:00'),
(435, 396, 1, 'flashcards', 375, 9, 482, '2026-10-04', 8, 7, '2026-10-04 05:10:00'),
(436, 396, 25, 'flashcards', 393, 24, 733, '2026-10-03', 22, 6, '2026-10-03 19:01:00'),
(437, 396, 12, 'flashcards', 392, 24, 879, '2026-10-02', 19, 5, '2026-10-02 16:40:00'),
(438, 396, 44, 'flashcards', 403, 21, 642, '2026-10-01', 23, 4, '2026-10-01 20:46:00'),
(439, 396, 12, 'match', 392, 20, 371, '2026-08-15', 8, 6, '2026-08-15 05:45:00'),
(440, 396, 15, 'speed_round', 383, 9, 727, '2026-09-14', 17, 1, '2026-09-14 14:02:00'),
(441, 396, 61, 'true_false', 314, 13, 244, '2026-09-20', 8, 7, '2026-09-20 05:33:00'),
(442, 396, 35, 'memory', 400, 14, 601, '2026-09-21', 19, 1, '2026-09-21 16:39:00'),
(443, 396, 39, 'memory', 398, 19, 172, '2026-09-28', 20, 1, '2026-09-28 17:00:00'),
(444, 396, 10, 'flashcards', 378, 20, 348, '2026-08-15', 16, 6, '2026-08-15 13:00:00'),
(445, 396, 4, 'match', 396, 13, 899, '2026-09-04', 23, 5, '2026-09-04 20:38:00'),
(446, 396, 55, 'memory', 390, 7, 755, '2026-08-26', 14, 3, '2026-08-26 11:09:00'),
(447, 396, 15, 'flashcards', 383, 10, 586, '2026-08-14', 21, 5, '2026-08-14 18:30:00'),
(448, 397, 34, 'flashcards', 393, 20, 292, '2026-10-05', 23, 1, '2026-10-05 20:22:00'),
(449, 397, 22, 'match', 402, 11, 581, '2026-10-04', 8, 7, '2026-10-04 05:53:00'),
(450, 397, 59, 'flashcards', 314, 16, 575, '2026-10-03', 22, 6, '2026-10-03 19:00:00'),
(451, 397, 29, 'flashcards', 388, 4, 831, '2026-10-02', 6, 5, '2026-10-02 03:53:00'),
(452, 397, 1, 'true_false', 375, 12, 315, '2026-10-01', 14, 4, '2026-10-01 11:55:00'),
(453, 397, 31, 'test', 402, 4, 787, '2026-10-02', 22, 5, '2026-10-02 19:51:00'),
(454, 397, 2, 'flashcards', 382, 18, 628, '2026-09-09', 19, 3, '2026-09-09 16:21:00'),
(455, 397, 18, 'match', 404, 20, 533, '2026-08-30', 8, 7, '2026-08-30 05:13:00'),
(456, 397, 4, 'true_false', 396, 4, 439, '2026-09-07', 16, 1, '2026-09-07 13:41:00'),
(457, 397, 11, 'flashcards', 385, 10, 397, '2026-09-09', 14, 3, '2026-09-09 11:46:00'),
(458, 397, 60, 'test', 314, 22, 451, '2026-10-04', 14, 7, '2026-10-04 11:55:00'),
(459, 397, 39, 'flashcards', 398, 13, 773, '2026-09-29', 20, 2, '2026-09-29 17:44:00'),
(460, 397, 36, 'flashcards', 377, 13, 301, '2026-08-27', 6, 4, '2026-08-27 03:43:00'),
(461, 397, 11, 'match', 385, 24, 261, '2026-09-22', 22, 2, '2026-09-22 19:54:00'),
(462, 397, 60, 'flashcards', 314, 20, 754, '2026-08-21', 22, 5, '2026-08-21 19:49:00'),
(463, 397, 34, 'flashcards', 393, 18, 86, '2026-09-28', 17, 1, '2026-09-28 14:45:00'),
(464, 398, 9, 'flashcards', 401, 19, 343, '2026-10-07', 23, 3, '2026-10-07 20:20:00'),
(465, 398, 16, 'memory', 390, 13, 62, '2026-10-06', 19, 2, '2026-10-06 16:48:00'),
(466, 398, 58, 'flashcards', 314, 6, 733, '2026-10-05', 6, 1, '2026-10-05 03:41:00'),
(467, 398, 20, 'test', 388, 14, 212, '2026-10-04', 19, 7, '2026-10-04 16:37:00'),
(468, 398, 4, 'speed_round', 396, 19, 610, '2026-10-03', 17, 6, '2026-10-03 14:27:00'),
(469, 398, 38, 'flashcards', 391, 21, 260, '2026-08-23', 8, 7, '2026-08-23 05:54:00'),
(470, 398, 58, 'match', 314, 24, 339, '2026-08-31', 14, 1, '2026-08-31 11:41:00'),
(471, 398, 6, 'flashcards', 380, 8, 654, '2026-09-16', 17, 3, '2026-09-16 14:35:00'),
(472, 398, 27, 'test', 377, 4, 432, '2026-08-30', 14, 7, '2026-08-30 11:44:00'),
(473, 398, 31, 'speed_round', 402, 20, 507, '2026-10-02', 23, 5, '2026-10-02 20:54:00'),
(474, 398, 15, 'flashcards', 383, 4, 413, '2026-10-01', 6, 4, '2026-10-01 03:05:00'),
(475, 398, 1, 'test', 375, 7, 705, '2026-09-26', 21, 6, '2026-09-26 18:26:00'),
(476, 398, 53, 'true_false', 376, 24, 133, '2026-09-09', 19, 3, '2026-09-09 16:20:00'),
(477, 398, 3, 'flashcards', 389, 15, 369, '2026-09-15', 14, 2, '2026-09-15 11:40:00'),
(478, 399, 6, 'flashcards', 380, 10, 885, '2026-10-09', 8, 5, '2026-10-09 05:39:00'),
(479, 399, 25, 'true_false', 393, 23, 855, '2026-08-12', 6, 3, '2026-08-12 03:51:00'),
(480, 399, 29, 'speed_round', 388, 20, 505, '2026-09-14', 6, 1, '2026-09-14 03:24:00'),
(481, 399, 25, 'true_false', 393, 23, 705, '2026-08-12', 23, 3, '2026-08-12 20:59:00'),
(482, 399, 12, 'match', 392, 9, 647, '2026-09-17', 6, 4, '2026-09-17 03:44:00'),
(483, 399, 42, 'flashcards', 389, 23, 646, '2026-09-06', 14, 7, '2026-09-06 11:21:00'),
(484, 400, 6, 'test', 380, 4, 332, '2026-10-05', 19, 1, '2026-10-05 16:03:00'),
(485, 400, 27, 'flashcards', 377, 18, 795, '2026-10-04', 16, 7, '2026-10-04 13:45:00'),
(486, 400, 58, 'test', 314, 16, 333, '2026-10-03', 20, 6, '2026-10-03 17:47:00'),
(487, 400, 6, 'speed_round', 380, 9, 183, '2026-10-02', 16, 5, '2026-10-02 13:38:00'),
(488, 400, 33, 'memory', 386, 14, 362, '2026-10-01', 16, 4, '2026-10-01 13:11:00'),
(489, 400, 54, 'flashcards', 383, 19, 395, '2026-09-30', 21, 3, '2026-09-30 18:27:00'),
(490, 400, 53, 'match', 376, 12, 607, '2026-09-29', 17, 2, '2026-09-29 14:30:00'),
(491, 400, 27, 'true_false', 377, 5, 379, '2026-09-28', 6, 1, '2026-09-28 03:45:00'),
(492, 400, 29, 'true_false', 388, 11, 743, '2026-09-27', 8, 7, '2026-09-27 05:27:00'),
(493, 400, 18, 'flashcards', 404, 11, 619, '2026-09-26', 23, 6, '2026-09-26 20:24:00'),
(494, 400, 18, 'flashcards', 404, 13, 764, '2026-09-25', 21, 5, '2026-09-25 18:39:00'),
(495, 400, 4, 'match', 396, 15, 770, '2026-09-07', 8, 1, '2026-09-07 05:45:00'),
(496, 400, 44, 'memory', 403, 24, 325, '2026-08-29', 8, 6, '2026-08-29 05:40:00'),
(497, 400, 46, 'flashcards', 387, 8, 502, '2026-09-15', 20, 2, '2026-09-15 17:14:00'),
(498, 400, 34, 'test', 393, 21, 778, '2026-08-29', 23, 6, '2026-08-29 20:44:00'),
(499, 400, 22, 'memory', 402, 6, 754, '2026-09-19', 8, 6, '2026-09-19 05:48:00'),
(500, 400, 7, 'true_false', 387, 19, 770, '2026-09-10', 8, 4, '2026-09-10 05:34:00'),
(501, 400, 13, 'match', 399, 16, 710, '2026-08-11', 17, 2, '2026-08-11 14:40:00'),
(502, 400, 26, 'flashcards', 400, 18, 578, '2026-09-20', 17, 7, '2026-09-20 14:48:00'),
(503, 400, 20, 'flashcards', 388, 15, 343, '2026-08-13', 22, 4, '2026-08-13 19:44:00'),
(504, 400, 42, 'flashcards', 389, 20, 625, '2026-09-26', 20, 6, '2026-09-26 17:11:00'),
(505, 400, 58, 'memory', 314, 12, 542, '2026-09-11', 14, 5, '2026-09-11 11:17:00'),
(506, 400, 9, 'flashcards', 401, 7, 114, '2026-09-03', 16, 4, '2026-09-03 13:10:00'),
(507, 400, 47, 'flashcards', 394, 25, 733, '2026-10-03', 20, 6, '2026-10-03 17:20:00'),
(508, 400, 24, 'memory', 386, 16, 700, '2026-09-21', 17, 1, '2026-09-21 14:28:00'),
(509, 400, 61, 'flashcards', 314, 4, 187, '2026-09-22', 8, 2, '2026-09-22 05:27:00'),
(510, 400, 61, 'memory', 314, 11, 382, '2026-08-24', 23, 1, '2026-08-24 20:14:00'),
(511, 401, 58, 'memory', 314, 25, 838, '2026-10-09', 23, 5, '2026-10-09 20:53:00'),
(512, 401, 28, 'speed_round', 384, 22, 71, '2026-08-18', 8, 2, '2026-08-18 05:11:00'),
(513, 401, 12, 'test', 392, 12, 296, '2026-08-23', 20, 7, '2026-08-23 17:50:00'),
(514, 401, 49, 'test', 378, 8, 201, '2026-08-17', 8, 1, '2026-08-17 05:16:00'),
(515, 401, 26, 'true_false', 400, 25, 347, '2026-08-28', 16, 5, '2026-08-28 13:55:00'),
(516, 401, 22, 'speed_round', 402, 5, 850, '2026-08-12', 6, 3, '2026-08-12 03:18:00'),
(517, 401, 49, 'flashcards', 378, 21, 652, '2026-08-28', 6, 5, '2026-08-28 03:52:00'),
(518, 401, 11, 'flashcards', 385, 9, 623, '2026-08-30', 17, 7, '2026-08-30 14:22:00'),
(519, 401, 26, 'flashcards', 400, 7, 583, '2026-08-29', 8, 6, '2026-08-29 05:27:00'),
(520, 401, 27, 'flashcards', 377, 20, 383, '2026-08-24', 16, 1, '2026-08-24 13:48:00'),
(521, 401, 24, 'match', 386, 17, 409, '2026-09-26', 21, 6, '2026-09-26 18:30:00'),
(522, 401, 9, 'test', 401, 20, 575, '2026-09-17', 23, 4, '2026-09-17 20:00:00'),
(523, 401, 7, 'flashcards', 387, 11, 200, '2026-08-11', 17, 2, '2026-08-11 14:53:00'),
(524, 401, 1, 'flashcards', 375, 17, 510, '2026-09-16', 20, 3, '2026-09-16 17:37:00'),
(525, 401, 33, 'flashcards', 386, 13, 824, '2026-08-19', 20, 3, '2026-08-19 17:40:00'),
(526, 401, 12, 'flashcards', 392, 7, 435, '2026-09-12', 16, 6, '2026-09-12 13:51:00'),
(527, 401, 18, 'speed_round', 404, 23, 360, '2026-09-27', 17, 7, '2026-09-27 14:36:00'),
(528, 401, 37, 'flashcards', 384, 13, 65, '2026-09-26', 19, 6, '2026-09-26 16:52:00'),
(529, 402, 17, 'true_false', 397, 19, 69, '2026-10-06', 14, 2, '2026-10-06 11:08:00'),
(530, 402, 34, 'match', 393, 6, 896, '2026-10-05', 20, 1, '2026-10-05 17:32:00'),
(531, 402, 46, 'true_false', 387, 15, 772, '2026-10-04', 14, 7, '2026-10-04 11:44:00'),
(532, 402, 56, 'test', 397, 21, 788, '2026-10-03', 22, 6, '2026-10-03 19:16:00'),
(533, 402, 6, 'match', 380, 19, 638, '2026-09-02', 23, 3, '2026-09-02 20:59:00'),
(534, 402, 59, 'test', 314, 22, 160, '2026-08-21', 21, 5, '2026-08-21 18:54:00'),
(535, 402, 31, 'flashcards', 402, 15, 387, '2026-08-23', 19, 7, '2026-08-23 16:29:00'),
(536, 402, 6, 'flashcards', 380, 8, 640, '2026-09-11', 14, 5, '2026-09-11 11:59:00'),
(537, 402, 46, 'true_false', 387, 24, 371, '2026-09-24', 23, 4, '2026-09-24 20:36:00'),
(538, 402, 12, 'speed_round', 392, 5, 116, '2026-08-12', 8, 3, '2026-08-12 05:19:00'),
(539, 402, 28, 'match', 384, 15, 104, '2026-09-03', 23, 4, '2026-09-03 20:20:00'),
(540, 402, 56, 'flashcards', 397, 5, 78, '2026-08-26', 8, 3, '2026-08-26 05:58:00'),
(541, 402, 7, 'flashcards', 387, 14, 139, '2026-08-12', 19, 3, '2026-08-12 16:37:00'),
(542, 402, 7, 'test', 387, 14, 108, '2026-08-23', 19, 7, '2026-08-23 16:01:00'),
(543, 402, 24, 'flashcards', 386, 16, 74, '2026-10-02', 8, 5, '2026-10-02 05:01:00'),
(544, 402, 33, 'flashcards', 386, 20, 588, '2026-09-10', 8, 4, '2026-09-10 05:07:00'),
(545, 402, 16, 'flashcards', 390, 8, 615, '2026-09-24', 14, 4, '2026-09-24 11:03:00'),
(546, 403, 3, 'flashcards', 389, 11, 386, '2026-10-08', 22, 4, '2026-10-08 19:08:00'),
(547, 403, 44, 'test', 403, 24, 253, '2026-10-07', 17, 3, '2026-10-07 14:19:00'),
(548, 403, 47, 'speed_round', 394, 4, 346, '2026-10-06', 14, 2, '2026-10-06 11:46:00'),
(549, 403, 60, 'match', 314, 6, 83, '2026-10-05', 21, 1, '2026-10-05 18:02:00'),
(550, 403, 12, 'flashcards', 392, 9, 422, '2026-10-04', 6, 7, '2026-10-04 03:25:00'),
(551, 403, 24, 'flashcards', 386, 17, 469, '2026-09-20', 8, 7, '2026-09-20 05:30:00'),
(552, 403, 15, 'match', 383, 5, 707, '2026-09-05', 16, 6, '2026-09-05 13:28:00'),
(553, 403, 56, 'flashcards', 397, 12, 305, '2026-09-06', 21, 7, '2026-09-06 18:54:00'),
(554, 404, 46, 'match', 387, 9, 287, '2026-10-07', 17, 3, '2026-10-07 14:55:00'),
(555, 404, 25, 'match', 393, 17, 608, '2026-10-06', 6, 2, '2026-10-06 03:47:00'),
(556, 404, 61, 'speed_round', 314, 8, 872, '2026-10-05', 14, 1, '2026-10-05 11:10:00'),
(557, 404, 37, 'speed_round', 384, 18, 273, '2026-10-04', 14, 7, '2026-10-04 11:32:00'),
(558, 404, 12, 'flashcards', 392, 9, 727, '2026-10-03', 19, 6, '2026-10-03 16:13:00'),
(559, 404, 22, 'speed_round', 402, 7, 68, '2026-10-02', 17, 5, '2026-10-02 14:55:00'),
(560, 404, 24, 'memory', 386, 8, 139, '2026-10-01', 17, 4, '2026-10-01 14:27:00'),
(561, 404, 35, 'flashcards', 400, 21, 843, '2026-09-30', 8, 3, '2026-09-30 05:17:00'),
(562, 404, 7, 'flashcards', 387, 8, 663, '2026-09-29', 6, 2, '2026-09-29 03:49:00'),
(563, 404, 47, 'speed_round', 394, 8, 179, '2026-09-28', 23, 1, '2026-09-28 20:20:00'),
(564, 404, 39, 'speed_round', 398, 4, 442, '2026-09-27', 16, 7, '2026-09-27 13:51:00'),
(565, 404, 25, 'true_false', 393, 8, 702, '2026-09-28', 17, 1, '2026-09-28 14:26:00'),
(566, 404, 28, 'speed_round', 384, 5, 163, '2026-09-15', 17, 2, '2026-09-15 14:44:00'),
(567, 404, 12, 'speed_round', 392, 18, 130, '2026-08-28', 16, 5, '2026-08-28 13:40:00'),
(568, 404, 43, 'flashcards', 396, 4, 339, '2026-08-12', 19, 3, '2026-08-12 16:38:00'),
(569, 404, 61, 'true_false', 314, 20, 200, '2026-08-25', 19, 2, '2026-08-25 16:49:00'),
(570, 404, 12, 'flashcards', 392, 17, 162, '2026-09-06', 21, 7, '2026-09-06 18:51:00'),
(571, 404, 15, 'flashcards', 383, 21, 811, '2026-09-26', 23, 6, '2026-09-26 20:03:00'),
(572, 404, 43, 'true_false', 396, 24, 124, '2026-09-02', 22, 3, '2026-09-02 19:02:00'),
(573, 314, 11, 'flashcards', 385, 5, 315, '2026-10-10', 8, 6, '2026-10-10 05:47:00'),
(574, 314, 59, 'flashcards', 314, 20, 803, '2026-10-09', 17, 5, '2026-10-09 14:07:00'),
(575, 314, 57, 'flashcards', 314, 24, 217, '2026-10-08', 23, 4, '2026-10-08 20:12:00'),
(576, 314, 11, 'flashcards', 385, 4, 844, '2026-10-07', 23, 3, '2026-10-07 20:08:00'),
(577, 314, 3, 'flashcards', 389, 11, 352, '2026-10-06', 6, 2, '2026-10-06 03:11:00'),
(578, 314, 57, 'flashcards', 314, 18, 657, '2026-10-05', 22, 1, '2026-10-05 19:11:00'),
(579, 314, 3, 'flashcards', 389, 18, 64, '2026-10-04', 20, 7, '2026-10-04 17:29:00');

-- --------------------------------------------------------

--
-- Table structure for table `study_sets`
--

CREATE TABLE `study_sets` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `visible_to` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'everyone',
  `auto_hidden_at` timestamp NULL DEFAULT NULL,
  `editable_by` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'just_me',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `study_sets`
--

INSERT INTO `study_sets` (`id`, `user_id`, `title`, `description`, `visible_to`, `auto_hidden_at`, `editable_by`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 375, 'Cell Biology Basics', 'Parts of the cell and what they do.', 'everyone', NULL, 'just_me', '2026-09-25 17:31:09', '2026-09-29 02:31:09', NULL),
(2, 382, 'Periodic Table: First 20 — Revision', 'Element symbols every chemistry student needs.', 'everyone', NULL, 'just_me', '2026-09-20 04:03:09', '2026-09-20 09:03:09', NULL),
(3, 389, 'Physics Formulas (Form 3)', 'Must-know formulas for the national exam.', 'everyone', NULL, 'just_me', '2026-09-25 17:06:09', '2026-09-29 06:06:09', NULL),
(4, 396, 'Somali History Key Dates (Form 4)', 'Important events every student should know.', 'everyone', NULL, 'just_me', '2026-08-19 20:04:09', '2026-08-19 20:04:09', NULL),
(5, 403, 'English Vocabulary: Exam Prep', 'Words from the Form 4 reader.', 'people_with_link', NULL, 'just_me', '2026-10-09 14:07:09', '2026-10-09 21:07:09', NULL),
(6, 380, 'Climate & Weather — Quick Review', 'Terms for the geography climate chapter.', 'everyone', NULL, 'just_me', '2026-10-03 07:34:09', '2026-10-04 17:34:09', NULL),
(7, 387, 'Algebra Rules', 'Quick rules for simplifying expressions.', 'everyone', NULL, 'just_me', '2026-10-10 11:57:09', '2026-10-10 17:17:09', NULL),
(8, 394, 'Human Body Systems — Revision', 'Organs and what they do.', 'just_me', NULL, 'just_me', '2026-08-28 07:35:09', '2026-08-31 22:35:09', NULL),
(9, 401, 'Five Pillars of Islam (Form 3)', 'The pillars and their meaning.', 'everyone', NULL, 'just_me', '2026-09-28 02:51:09', '2026-09-30 23:51:09', NULL),
(10, 378, 'Acids & Bases (Form 4)', 'Chemistry revision.', 'everyone', NULL, 'just_me', '2026-10-04 19:25:09', '2026-10-06 07:25:09', NULL),
(11, 385, 'Business Studies Terms: Exam Prep', 'Key words for the commerce paper.', 'everyone', NULL, 'just_me', '2026-09-15 11:34:09', '2026-09-17 18:34:09', NULL),
(12, 392, 'Light & Optics — Quick Review', 'Reflection, refraction and lenses.', 'everyone', NULL, 'just_me', '2026-10-08 01:59:09', '2026-10-10 17:17:09', NULL),
(13, 399, 'Arabic Basics', 'Everyday words and greetings.', 'everyone', NULL, 'just_me', '2026-09-10 00:45:09', '2026-09-11 00:45:09', NULL),
(14, 376, 'Computer Studies Intro — Revision', 'Hardware and software basics.', 'people_with_link', NULL, 'just_me', '2026-09-07 05:40:09', '2026-09-08 00:40:09', NULL),
(15, 383, 'Photosynthesis (Form 3)', 'How plants make food.', 'everyone', NULL, 'just_me', '2026-09-29 02:27:09', '2026-10-01 10:27:09', NULL),
(16, 390, 'Forces & Motion (Form 4)', 'Newton’s laws and motion terms.', 'everyone', NULL, 'just_me', '2026-09-20 17:35:09', '2026-09-21 04:35:09', NULL),
(17, 397, 'Geometry Basics: Exam Prep', 'Shapes, angles and area.', 'everyone', NULL, 'just_me', '2026-08-15 21:52:09', '2026-08-16 20:52:09', NULL),
(18, 404, 'Africa Geography — Quick Review', 'Countries, capitals and features.', 'everyone', NULL, 'just_me', '2026-09-24 20:22:09', '2026-09-25 01:22:09', NULL),
(19, 381, 'Somali Grammar (Naxwe)', 'Basic grammar terms.', 'just_me', NULL, 'just_me', '2026-09-06 08:33:09', '2026-09-06 14:33:09', NULL),
(20, 388, 'Electricity — Revision', 'Circuits and components.', 'everyone', NULL, 'just_me', '2026-09-18 00:25:09', '2026-09-18 05:25:09', NULL),
(21, 395, 'Genetics (Form 3)', 'DNA, genes and inheritance.', 'everyone', NULL, 'just_me', '2026-09-30 21:53:09', '2026-10-03 19:53:09', NULL),
(22, 402, 'Statistics Basics (Form 4)', 'Averages and data.', 'everyone', NULL, 'just_me', '2026-10-09 10:20:09', '2026-10-10 17:17:09', NULL),
(23, 379, 'World War II: Exam Prep', 'Key facts for history.', 'people_with_link', NULL, 'just_me', '2026-08-22 10:21:09', '2026-08-22 11:21:09', NULL),
(24, 386, 'Chemical Bonding — Quick Review', 'Ionic, covalent and metallic.', 'everyone', NULL, 'just_me', '2026-09-28 07:19:09', '2026-09-30 14:19:09', NULL),
(25, 393, 'Ecology', 'Living things and their environment.', 'everyone', NULL, 'just_me', '2026-08-18 10:42:09', '2026-08-19 08:42:09', NULL),
(26, 400, 'Accounting Basics — Revision', 'Terms for the accounts paper.', 'everyone', NULL, 'just_me', '2026-08-24 22:14:09', '2026-08-25 01:14:09', NULL),
(27, 377, 'English Grammar (Form 3)', 'Parts of speech and tenses.', 'everyone', NULL, 'just_me', '2026-09-27 16:22:09', '2026-09-30 13:22:09', NULL),
(28, 384, 'Seerah Highlights (Form 4)', 'Key events in the life of the Prophet ﷺ.', 'everyone', NULL, 'just_me', '2026-09-03 18:07:09', '2026-09-06 12:07:09', NULL),
(29, 388, 'Cell Biology Basics (Form 4)', 'Parts of the cell and what they do.', 'everyone', NULL, 'just_me', '2026-09-05 23:20:09', '2026-09-09 15:20:09', NULL),
(30, 395, 'Periodic Table: First 20: Exam Prep', 'Element symbols every chemistry student needs.', 'just_me', NULL, 'just_me', '2026-08-23 18:00:09', '2026-08-26 02:00:09', NULL),
(31, 402, 'Physics Formulas — Quick Review', 'Must-know formulas for the national exam.', 'everyone', NULL, 'just_me', '2026-09-30 12:11:09', '2026-10-02 16:11:09', NULL),
(32, 379, 'Somali History Key Dates', 'Important events every student should know.', 'people_with_link', NULL, 'just_me', '2026-09-02 02:23:09', '2026-09-04 20:23:09', NULL),
(33, 386, 'English Vocabulary — Revision', 'Words from the Form 4 reader.', 'everyone', NULL, 'just_me', '2026-09-22 03:26:09', '2026-09-23 03:26:09', NULL),
(34, 393, 'Climate & Weather (Form 3)', 'Terms for the geography climate chapter.', 'everyone', NULL, 'just_me', '2026-09-28 15:06:09', '2026-09-30 19:06:09', NULL),
(35, 400, 'Algebra Rules (Form 4)', 'Quick rules for simplifying expressions.', 'everyone', NULL, 'just_me', '2026-09-08 19:24:09', '2026-09-11 02:24:09', NULL),
(36, 377, 'Human Body Systems: Exam Prep', 'Organs and what they do.', 'everyone', NULL, 'just_me', '2026-08-27 11:27:09', '2026-08-27 22:27:09', NULL),
(37, 384, 'Five Pillars of Islam — Quick Review', 'The pillars and their meaning.', 'everyone', NULL, 'just_me', '2026-09-22 08:58:09', '2026-09-23 23:58:09', NULL),
(38, 391, 'Acids & Bases', 'Chemistry revision.', 'everyone', NULL, 'just_me', '2026-09-16 04:49:09', '2026-09-17 21:49:09', NULL),
(39, 398, 'Business Studies Terms — Revision', 'Key words for the commerce paper.', 'everyone', NULL, 'just_me', '2026-08-25 23:33:09', '2026-08-29 21:33:09', NULL),
(40, 375, 'Light & Optics (Form 3)', 'Reflection, refraction and lenses.', 'everyone', NULL, 'just_me', '2026-10-09 03:22:09', '2026-10-10 12:22:09', NULL),
(41, 382, 'Arabic Basics (Form 4)', 'Everyday words and greetings.', 'people_with_link', NULL, 'just_me', '2026-10-02 00:05:09', '2026-10-05 03:05:09', NULL),
(42, 389, 'Computer Studies Intro: Exam Prep', 'Hardware and software basics.', 'everyone', NULL, 'just_me', '2026-09-20 00:03:09', '2026-09-23 12:03:09', NULL),
(43, 396, 'Photosynthesis — Quick Review', 'How plants make food.', 'everyone', NULL, 'just_me', '2026-08-14 02:24:09', '2026-08-14 11:24:09', NULL),
(44, 403, 'Forces & Motion', 'Newton’s laws and motion terms.', 'everyone', NULL, 'just_me', '2026-08-20 09:34:09', '2026-08-23 08:34:09', NULL),
(45, 380, 'Geometry Basics — Revision', 'Shapes, angles and area.', 'everyone', NULL, 'just_me', '2026-08-14 14:18:09', '2026-08-15 22:18:09', NULL),
(46, 387, 'Africa Geography (Form 3)', 'Countries, capitals and features.', 'everyone', NULL, 'just_me', '2026-08-15 14:35:09', '2026-08-15 23:35:09', NULL),
(47, 394, 'Somali Grammar (Naxwe) (Form 4)', 'Basic grammar terms.', 'everyone', NULL, 'just_me', '2026-08-11 00:35:09', '2026-08-13 01:35:09', NULL),
(48, 401, 'Electricity: Exam Prep', 'Circuits and components.', 'everyone', NULL, 'just_me', '2026-10-01 03:51:09', '2026-10-01 16:51:09', NULL),
(49, 378, 'Genetics — Quick Review', 'DNA, genes and inheritance.', 'everyone', NULL, 'just_me', '2026-08-27 00:05:09', '2026-08-27 00:05:09', NULL),
(50, 385, 'Statistics Basics', 'Averages and data.', 'people_with_link', NULL, 'just_me', '2026-09-19 20:21:09', '2026-09-20 17:21:09', NULL),
(51, 392, 'World War II — Revision', 'Key facts for history.', 'everyone', NULL, 'just_me', '2026-08-29 20:56:09', '2026-08-31 10:56:09', NULL),
(52, 399, 'Chemical Bonding (Form 3)', 'Ionic, covalent and metallic.', 'just_me', NULL, 'just_me', '2026-08-13 11:45:09', '2026-08-14 21:45:09', NULL),
(53, 376, 'Ecology (Form 4)', 'Living things and their environment.', 'everyone', NULL, 'just_me', '2026-08-23 04:37:09', '2026-08-23 21:37:09', NULL),
(54, 383, 'Accounting Basics: Exam Prep', 'Terms for the accounts paper.', 'everyone', NULL, 'just_me', '2026-09-25 20:20:09', '2026-09-29 10:20:09', NULL),
(55, 390, 'English Grammar — Quick Review', 'Parts of speech and tenses.', 'everyone', NULL, 'just_me', '2026-09-27 04:06:09', '2026-09-28 21:06:09', NULL),
(56, 397, 'Seerah Highlights', 'Key events in the life of the Prophet ﷺ.', 'everyone', NULL, 'just_me', '2026-10-10 01:52:09', '2026-10-10 17:17:09', NULL),
(57, 314, 'Cell Biology Basics', 'Parts of the cell and what they do.', 'everyone', NULL, 'just_me', '2026-09-16 22:08:09', '2026-09-19 01:08:09', NULL),
(58, 314, 'Periodic Table: First 20', 'Element symbols every chemistry student needs.', 'everyone', NULL, 'just_me', '2026-09-28 02:43:09', '2026-09-28 09:43:09', NULL),
(59, 314, 'Physics Formulas', 'Must-know formulas for the national exam.', 'everyone', NULL, 'just_me', '2026-09-15 03:59:09', '2026-09-17 05:59:09', NULL),
(60, 314, 'Somali History Key Dates', 'Important events every student should know.', 'everyone', NULL, 'just_me', '2026-09-16 13:29:09', '2026-09-19 11:29:09', NULL),
(61, 314, 'English Vocabulary', 'Words from the Form 4 reader.', 'everyone', NULL, 'just_me', '2026-09-02 02:25:09', '2026-09-03 19:25:09', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `study_set_bookmarks`
--

CREATE TABLE `study_set_bookmarks` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `study_set_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `study_set_bookmarks`
--

INSERT INTO `study_set_bookmarks` (`id`, `user_id`, `study_set_id`, `created_at`, `updated_at`) VALUES
(1, 376, 49, '2026-09-13 20:19:51', '2026-09-13 20:19:51'),
(2, 377, 46, '2026-09-25 00:19:51', '2026-09-25 00:19:51'),
(3, 377, 51, '2026-09-18 01:19:51', '2026-09-18 01:19:51'),
(4, 377, 28, '2026-09-25 12:19:51', '2026-09-25 12:19:51'),
(5, 377, 13, '2026-09-22 16:19:51', '2026-09-22 16:19:51'),
(6, 378, 35, '2026-10-03 06:19:51', '2026-10-03 06:19:51'),
(7, 378, 24, '2026-09-11 11:19:51', '2026-09-11 11:19:51'),
(8, 378, 31, '2026-09-18 18:19:51', '2026-09-18 18:19:51'),
(9, 378, 12, '2026-09-24 16:19:51', '2026-09-24 16:19:51'),
(10, 379, 36, '2026-10-07 15:19:51', '2026-10-07 15:19:51'),
(11, 379, 59, '2026-10-02 07:19:51', '2026-10-02 07:19:51'),
(12, 379, 60, '2026-09-12 23:19:51', '2026-09-12 23:19:51'),
(13, 381, 4, '2026-09-20 21:19:51', '2026-09-20 21:19:51'),
(14, 381, 11, '2026-10-06 21:19:51', '2026-10-06 21:19:51'),
(15, 381, 15, '2026-09-28 02:19:51', '2026-09-28 02:19:51'),
(16, 381, 31, '2026-09-30 13:19:51', '2026-09-30 13:19:51'),
(17, 382, 35, '2026-09-17 20:19:51', '2026-09-17 20:19:51'),
(18, 382, 58, '2026-09-25 21:19:51', '2026-09-25 21:19:51'),
(19, 383, 39, '2026-09-23 16:19:51', '2026-09-23 16:19:51'),
(20, 383, 2, '2026-10-04 06:19:51', '2026-10-04 06:19:51'),
(21, 383, 55, '2026-10-05 09:19:51', '2026-10-05 09:19:51'),
(22, 383, 10, '2026-09-13 17:19:51', '2026-09-13 17:19:51'),
(23, 384, 45, '2026-09-21 17:19:51', '2026-09-21 17:19:51'),
(24, 384, 29, '2026-09-10 19:19:51', '2026-09-10 19:19:51'),
(25, 384, 38, '2026-09-10 22:19:51', '2026-09-10 22:19:51'),
(26, 384, 16, '2026-09-09 22:19:51', '2026-09-09 22:19:51'),
(27, 385, 57, '2026-09-22 16:19:51', '2026-09-22 16:19:51'),
(28, 386, 61, '2026-09-30 21:19:51', '2026-09-30 21:19:51'),
(29, 387, 44, '2026-09-15 10:19:51', '2026-09-15 10:19:51'),
(30, 387, 49, '2026-10-07 07:19:51', '2026-10-07 07:19:51'),
(31, 387, 42, '2026-09-25 01:19:51', '2026-09-25 01:19:51'),
(32, 387, 10, '2026-09-23 18:19:51', '2026-09-23 18:19:51'),
(33, 388, 35, '2026-09-17 17:19:51', '2026-09-17 17:19:51'),
(34, 388, 22, '2026-09-16 00:19:51', '2026-09-16 00:19:51'),
(35, 389, 17, '2026-09-11 20:19:51', '2026-09-11 20:19:51'),
(36, 390, 3, '2026-09-27 11:19:51', '2026-09-27 11:19:51'),
(37, 390, 24, '2026-09-15 03:19:51', '2026-09-15 03:19:51'),
(38, 390, 21, '2026-10-10 11:19:51', '2026-10-10 11:19:51'),
(39, 390, 22, '2026-10-07 01:19:51', '2026-10-07 01:19:51'),
(40, 391, 61, '2026-09-12 17:19:51', '2026-09-12 17:19:51'),
(41, 391, 3, '2026-09-17 11:19:51', '2026-09-17 11:19:51'),
(42, 392, 25, '2026-10-08 06:19:51', '2026-10-08 06:19:51'),
(43, 392, 1, '2026-09-09 23:19:51', '2026-09-09 23:19:51'),
(44, 392, 27, '2026-09-14 19:19:51', '2026-09-14 19:19:51'),
(45, 392, 40, '2026-09-20 16:19:51', '2026-09-20 16:19:51'),
(46, 393, 45, '2026-09-15 23:19:51', '2026-09-15 23:19:51'),
(47, 393, 53, '2026-09-17 03:19:51', '2026-09-17 03:19:51'),
(48, 393, 13, '2026-09-28 16:19:51', '2026-09-28 16:19:51'),
(49, 393, 20, '2026-10-01 11:19:51', '2026-10-01 11:19:51'),
(50, 394, 39, '2026-10-01 19:19:51', '2026-10-01 19:19:51'),
(51, 395, 57, '2026-10-08 21:19:51', '2026-10-08 21:19:51'),
(52, 395, 2, '2026-09-24 23:19:51', '2026-09-24 23:19:51'),
(53, 395, 55, '2026-09-28 21:19:51', '2026-09-28 21:19:51'),
(54, 396, 26, '2026-09-17 16:19:51', '2026-09-17 16:19:51'),
(55, 396, 33, '2026-09-29 20:19:51', '2026-09-29 20:19:51'),
(56, 398, 28, '2026-09-30 13:19:51', '2026-09-30 13:19:51'),
(57, 398, 57, '2026-09-12 15:19:51', '2026-09-12 15:19:51'),
(58, 398, 31, '2026-09-25 18:19:51', '2026-09-25 18:19:51'),
(59, 399, 55, '2026-09-21 08:19:51', '2026-09-21 08:19:51'),
(60, 400, 25, '2026-09-18 07:19:51', '2026-09-18 07:19:51'),
(61, 401, 49, '2026-09-15 09:19:51', '2026-09-15 09:19:51'),
(62, 402, 39, '2026-10-01 15:19:51', '2026-10-01 15:19:51'),
(63, 402, 28, '2026-10-04 02:19:51', '2026-10-04 02:19:51'),
(64, 402, 59, '2026-09-19 20:19:51', '2026-09-19 20:19:51'),
(65, 403, 51, '2026-09-13 01:19:51', '2026-09-13 01:19:51'),
(66, 403, 35, '2026-09-29 04:19:51', '2026-09-29 04:19:51'),
(67, 403, 2, '2026-09-14 21:19:51', '2026-09-14 21:19:51'),
(68, 403, 6, '2026-09-21 16:19:51', '2026-09-21 16:19:51'),
(69, 404, 45, '2026-09-26 04:19:51', '2026-09-26 04:19:51'),
(70, 404, 11, '2026-10-06 06:19:51', '2026-10-06 06:19:51'),
(71, 314, 47, '2026-09-13 21:19:51', '2026-09-13 21:19:51'),
(72, 314, 17, '2026-09-19 08:19:51', '2026-09-19 08:19:51'),
(73, 314, 2, '2026-10-04 01:19:51', '2026-10-04 01:19:51'),
(74, 314, 9, '2026-09-23 18:19:51', '2026-09-23 18:19:51');

-- --------------------------------------------------------

--
-- Table structure for table `study_set_topic`
--

CREATE TABLE `study_set_topic` (
  `study_set_id` bigint UNSIGNED NOT NULL,
  `topic_id` bigint UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `study_set_topic`
--

INSERT INTO `study_set_topic` (`study_set_id`, `topic_id`) VALUES
(32, 1),
(35, 1),
(43, 1),
(49, 1),
(55, 1),
(57, 1),
(19, 2),
(40, 2),
(56, 2),
(60, 2),
(6, 3),
(27, 3),
(42, 3),
(25, 4),
(48, 4),
(54, 4),
(56, 4),
(61, 4),
(58, 5),
(1, 8),
(7, 8),
(8, 8),
(17, 8),
(18, 8),
(28, 8),
(30, 8),
(44, 8),
(4, 9),
(16, 9),
(29, 9),
(1, 10),
(10, 10),
(11, 10),
(12, 10),
(24, 10),
(39, 10),
(57, 10),
(3, 13),
(7, 13),
(9, 13),
(15, 13),
(19, 13),
(22, 13),
(26, 13),
(30, 13),
(34, 13),
(36, 13),
(45, 13),
(47, 13),
(53, 13),
(10, 14),
(31, 14),
(34, 14),
(37, 14),
(39, 14),
(52, 14),
(2, 15),
(11, 15),
(59, 15),
(31, 17),
(46, 17),
(2, 18),
(23, 18),
(38, 18),
(21, 21),
(25, 21),
(28, 21),
(33, 21),
(46, 21),
(48, 21),
(49, 21),
(13, 22),
(14, 22),
(40, 22),
(41, 22),
(51, 22),
(58, 22),
(60, 22),
(5, 23),
(20, 23),
(23, 23),
(50, 23),
(61, 23),
(21, 25),
(39, 25),
(47, 25),
(61, 26),
(3, 27),
(11, 27),
(40, 27),
(2, 28),
(35, 28),
(55, 28);

-- --------------------------------------------------------

--
-- Table structure for table `subscriptions`
--

CREATE TABLE `subscriptions` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `plan_id` bigint UNSIGNED NOT NULL,
  `payment_id` bigint UNSIGNED DEFAULT NULL,
  `is_trial` tinyint(1) NOT NULL DEFAULT '0',
  `starts_at` timestamp NOT NULL,
  `ends_at` timestamp NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `subscriptions`
--

INSERT INTO `subscriptions` (`id`, `user_id`, `plan_id`, `payment_id`, `is_trial`, `starts_at`, `ends_at`, `created_at`, `updated_at`) VALUES
(2, 388, 2, 7, 0, '2026-09-16 17:19:59', '2027-09-16 17:19:59', '2026-10-10 17:19:59', '2026-10-10 17:19:59'),
(3, 381, 1, 8, 0, '2026-10-09 17:19:59', '2026-11-08 17:19:59', '2026-10-10 17:19:59', '2026-10-10 17:19:59'),
(4, 379, 1, 9, 0, '2026-09-23 17:19:59', '2026-10-23 17:19:59', '2026-10-10 17:19:59', '2026-10-10 17:19:59'),
(5, 390, 2, 10, 0, '2026-09-26 17:19:59', '2027-09-26 17:19:59', '2026-10-10 17:19:59', '2026-10-10 17:19:59'),
(6, 402, 1, 11, 0, '2026-10-07 17:19:59', '2026-11-06 17:19:59', '2026-10-10 17:19:59', '2026-10-10 17:19:59'),
(7, 387, 1, 12, 0, '2026-09-24 17:19:59', '2026-10-24 17:19:59', '2026-10-10 17:19:59', '2026-10-10 17:19:59'),
(8, 393, 2, 13, 0, '2026-09-25 17:19:59', '2027-09-25 17:19:59', '2026-10-10 17:19:59', '2026-10-10 17:19:59'),
(9, 380, 1, 14, 0, '2026-08-26 17:19:59', '2026-09-25 17:19:59', '2026-10-10 17:19:59', '2026-10-10 17:19:59'),
(10, 389, 2, NULL, 1, '2026-10-05 17:19:59', '2026-10-12 17:19:59', '2026-10-10 17:19:59', '2026-10-10 17:19:59'),
(11, 404, 2, NULL, 1, '2026-10-10 17:19:59', '2026-10-17 17:19:59', '2026-10-10 17:19:59', '2026-10-10 17:19:59'),
(12, 400, 2, NULL, 1, '2026-10-10 17:19:59', '2026-10-17 17:19:59', '2026-10-10 17:19:59', '2026-10-10 17:19:59');

-- --------------------------------------------------------

--
-- Table structure for table `support_reports`
--

CREATE TABLE `support_reports` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `note` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `report` json DEFAULT NULL,
  `app_version` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `platform` varchar(16) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `model` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'open',
  `country` varchar(2) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `support_reports`
--

INSERT INTO `support_reports` (`id`, `user_id`, `note`, `report`, `app_version`, `platform`, `model`, `status`, `country`, `created_at`, `updated_at`) VALUES
(1, 314, 'Hi this issue has happened in the next', '{\"logs\": \"14:19:26.194 I [MAIN] Firebase initialized successfully\\n14:19:26.256 I [MAIN] .env loaded\\n14:19:26.493 I [MAIN] Hive initialized\\n14:19:26.494 I [CONFIG_SERVICE] ConfigService initializing...\\n14:19:26.508 I [CONFIG_SERVICE] Loaded 6 configs from cache\\n14:19:26.510 I [CONFIG_SERVICE] Fetching config list...\\n14:19:27.090 I [CONFIG_SERVICE] Fetched 6 configs from API\\n14:19:27.092 I [CONFIG_SERVICE] ConfigService ready\\n14:19:27.786 D [APP_INITIALIZER] Checking authentication session...\\n14:19:28.291 I [APP_INITIALIZER] Valid token and Firebase user found. Fetching user profile...\\n14:19:28.531 I [APP_INITIALIZER] User data fetched (premium: false, onboarded: true).\\n14:19:28.663 I [CollectionScreen] Collection screen opened\\n14:19:28.878 I [DiscoverScreen] Loading home\\n14:19:29.150 I [RecentSetsTab] Loading recent sets\\n14:19:29.263 I [DiscoverScreen] Home sections: jump 0, studying 10, popular 10, creators 10, quiz 27, ads 2, interests 0\\n14:19:29.293 I [DiscoverScreen] Games from 3 sets: match true, quiz true, flashcards true\\n14:19:29.627 I [ApiService] POST Request: http://10.157.6.190:8000/api/v1/devices/info\\n14:19:29.663 I [PushService] Push permission: authorized\\n14:19:29.773 I [ApiService] POST Request: http://10.157.6.190:8000/api/v1/devices\\n14:19:29.777 I [NotificationService] Unread notifications: 1\\n14:19:30.028 I [DiscoverScreen] Feed loaded: 20 items, more: true\\n14:19:30.660 I [DeviceInfo] Device info sent: samsung SM-A165F, app 1.21.0 (121), 50 meta entries\\n14:19:30.664 I [PushService] Push token registered\\n14:19:30.675 I [RecentSetsTab] Loaded 0 recent sets\\n14:22:37.742 I [Achievements] Achievements: 1/100\", \"state\": {\"battery\": {\"level\": 100, \"state\": \"full\", \"save_mode\": false}, \"storage\": {\"free_mb\": 94720, \"total_mb\": 107596}, \"log_lines\": 25, \"captured_at\": \"2026-10-06T14:22:48.335277\", \"connectivity\": true}, \"device\": {\"meta\": {\"app\": {\"name\": \"ilays_flutter\", \"theme\": \"system\", \"package\": \"com.kulmis.ilays\", \"installer\": \"com.android.shell\", \"build_mode\": \"debug\", \"cache_entries\": 25, \"push_permission\": \"authorized\", \"push_enabled_in_app\": true}, \"device\": {\"abis\": [\"arm64-v8a\", \"armeabi-v7a\", \"armeabi\"], \"board\": \"a16\", \"brand\": \"samsung\", \"device\": \"a16\", \"abis_64\": [\"arm64-v8a\"], \"low_ram\": false, \"os_base\": \"samsung/a16nsxx/a16:16/BP4A.251205.006/A165FXXU9DZE7:user/release-keys\", \"product\": \"a16nsxx\", \"build_id\": \"BP4A.251205.006\", \"hardware\": \"mt6789\", \"bootloader\": \"A165FXXSBDZH6\", \"build_tags\": \"release-keys\", \"build_type\": \"user\", \"fingerprint\": \"samsung/a16nsxx/a16:16/BP4A.251205.006/A165FXXSBDZH6:user/release-keys\", \"os_codename\": \"REL\", \"preview_sdk\": 0, \"build_display\": \"BP4A.251205.006.A165FXXSBDZH6\", \"os_incremental\": \"A165FXXSBDZH6\", \"security_patch\": \"2026-08-05\"}, \"region\": {\"locales\": [\"en-GB\"], \"uses_24h\": true, \"local_time\": \"2026-10-06T14:22:48.183153\", \"system_locale\": \"en_GB\"}, \"display\": {\"safe_top\": 100, \"brightness\": \"dark\", \"text_scale\": 1, \"pixel_ratio\": 2.81, \"safe_bottom\": 135, \"refresh_rate\": 90, \"physical_width\": 1080, \"physical_height\": 2340}, \"runtime\": {\"dart\": \"3.13.2\", \"os_full\": \"BP4A.251205.006.A165FXXSBDZH6\", \"cpu_cores\": 8, \"memory_mb\": 628, \"memory_peak_mb\": 641}, \"accessibility\": {\"bold_text\": false, \"high_contrast\": false, \"invert_colors\": false, \"reduce_motion\": false, \"screen_reader\": false, \"disable_animations\": false}}, \"model\": \"SM-A165F\", \"locale\": \"en-GB\", \"screen\": \"384x832\", \"sdk_int\": 36, \"platform\": \"android\", \"timezone\": \"EAT\", \"device_uid\": \"0d719723e63bcc0e6d1cd4671a5c7ad0\", \"os_version\": \"16\", \"utc_offset\": 180, \"app_version\": \"1.21.0\", \"is_physical\": true, \"build_number\": \"121\", \"manufacturer\": \"samsung\"}}', '1.21.0', 'android', 'SM-A165F', 'resolved', NULL, '2026-10-06 08:23:10', '2026-10-06 08:25:52'),
(2, 377, 'The app closes when I open Match on a big set.', '{\"logs\": [\"[Home] Feed loaded: 20 items\", \"[Match] Started set 16\"], \"state\": {\"online\": true, \"captured_at\": \"2026-09-30T13:19:59+00:00\"}, \"device\": {\"model\": \"TECNO KI5k\", \"android\": \"13\"}}', '2.40.0', 'android', 'TECNO KI5k', 'open', 'SO', '2026-09-30 10:19:59', '2026-09-30 10:19:59'),
(3, 381, 'Pictures in posts take very long to load on my data.', '{\"logs\": [\"[Home] Feed loaded: 20 items\", \"[Match] Started set 8\"], \"state\": {\"online\": true, \"captured_at\": \"2026-10-07T10:19:59+00:00\"}, \"device\": {\"model\": \"TECNO KI5k\", \"android\": \"13\"}}', '2.40.0', 'android', 'TECNO KI5k', 'open', 'SO', '2026-10-07 07:19:59', '2026-10-07 07:19:59'),
(4, 385, 'I paid for Plus but it still showed free for a few minutes.', '{\"logs\": [\"[Home] Feed loaded: 20 items\", \"[Match] Started set 16\"], \"state\": {\"online\": true, \"captured_at\": \"2026-10-06T16:19:59+00:00\"}, \"device\": {\"model\": \"TECNO KI5k\", \"android\": \"13\"}}', '2.40.0', 'android', 'TECNO KI5k', 'resolved', 'SO', '2026-10-06 13:19:59', '2026-10-07 12:19:59'),
(5, 389, 'Can you add a dark mode for the flashcards screen? 🙏', '{\"logs\": [\"[Home] Feed loaded: 20 items\", \"[Match] Started set 3\"], \"state\": {\"online\": true, \"captured_at\": \"2026-10-03T15:19:59+00:00\"}, \"device\": {\"model\": \"TECNO KI5k\", \"android\": \"13\"}}', '2.40.0', 'android', 'TECNO KI5k', 'resolved', 'SO', '2026-10-03 12:19:59', '2026-10-04 16:19:59'),
(6, 393, 'Notifications stopped coming after I updated the app.', '{\"logs\": [\"[Home] Feed loaded: 20 items\", \"[Match] Started set 7\"], \"state\": {\"online\": true, \"captured_at\": \"2026-10-02T03:19:59+00:00\"}, \"device\": {\"model\": \"TECNO KI5k\", \"android\": \"13\"}}', '2.40.0', 'android', 'TECNO KI5k', 'open', 'SO', '2026-10-02 00:19:59', '2026-10-02 00:19:59');

-- --------------------------------------------------------

--
-- Table structure for table `topics`
--

CREATE TABLE `topics` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_featured` tinyint(1) NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `topics`
--

INSERT INTO `topics` (`id`, `name`, `slug`, `is_featured`, `is_active`, `created_by`, `created_at`, `updated_at`) VALUES
(1, 'Biology', 'biology', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(2, 'Chemistry', 'chemistry', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(3, 'Physics', 'physics', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(4, 'Maths', 'maths', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(5, 'English', 'english', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(6, 'Somali', 'somali', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(7, 'Arabic', 'arabic', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(8, 'Islamic Studies', 'islamic-studies', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(9, 'History', 'history', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(10, 'Geography', 'geography', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(11, 'Business', 'business', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(12, 'Computer Studies', 'computer-studies', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(13, 'Exam Tips', 'exam-tips', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(14, 'Past Papers', 'past-papers', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(15, 'National Exam', 'national-exam', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(16, 'Study Tips', 'study-tips', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(17, 'Study Group', 'study-group', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(18, 'Motivation', 'motivation', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(19, 'Question', 'question', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(20, 'Notes', 'notes', 1, 1, NULL, '2026-09-29 07:53:26', '2026-09-29 07:53:26'),
(21, 'Form 4', 'form-4', 0, 1, NULL, '2026-09-29 08:32:08', '2026-09-29 08:32:08'),
(22, 'Form 3', 'form-3', 0, 1, NULL, '2026-09-29 08:32:08', '2026-09-29 08:32:08'),
(23, 'Revision', 'revision', 0, 1, NULL, '2026-09-29 08:32:08', '2026-09-29 08:32:08'),
(24, 'Form 4 Maths', 'form-4-maths', 0, 1, 375, '2026-10-10 17:19:51', '2026-10-10 17:19:51'),
(25, 'Mock Exams', 'mock-exams', 0, 1, 380, '2026-10-10 17:19:51', '2026-10-10 17:19:51'),
(26, 'Science Club', 'science-club', 0, 1, 385, '2026-10-10 17:19:51', '2026-10-10 17:19:51'),
(27, 'Quran Revision', 'quran-revision', 0, 1, 390, '2026-10-10 17:19:51', '2026-10-10 17:19:51'),
(28, 'Study Hacks', 'study-hacks', 0, 1, 395, '2026-10-10 17:19:51', '2026-10-10 17:19:51');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` bigint UNSIGNED NOT NULL,
  `uid` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `photo` text COLLATE utf8mb4_unicode_ci,
  `description` text COLLATE utf8mb4_unicode_ci,
  `status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `two_factor_secret` text COLLATE utf8mb4_unicode_ci,
  `two_factor_recovery_codes` text COLLATE utf8mb4_unicode_ci,
  `two_factor_confirmed_at` timestamp NULL DEFAULT NULL,
  `is_admin` tinyint(1) NOT NULL DEFAULT '0',
  `remember_token` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `premium_until` timestamp NULL DEFAULT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `name_changed_at` timestamp NULL DEFAULT NULL,
  `level` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `goal` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `onboarded_at` timestamp NULL DEFAULT NULL,
  `last_active_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `uid`, `name`, `email`, `photo`, `description`, `status`, `email_verified_at`, `password`, `two_factor_secret`, `two_factor_recovery_codes`, `two_factor_confirmed_at`, `is_admin`, `remember_token`, `created_at`, `updated_at`, `premium_until`, `phone`, `name_changed_at`, `level`, `goal`, `onboarded_at`, `last_active_at`) VALUES
(1, NULL, 'Admin', 'admin@admin.com', NULL, NULL, 'active', NULL, '$2y$12$sJhzESGrSS2Puh.AszZJd.BrWzAgZnjYNne/JXVXkYAcl7jqfkygq', NULL, NULL, NULL, 1, NULL, '2026-09-24 06:42:36', '2026-10-10 01:57:56', NULL, NULL, NULL, NULL, NULL, '2026-09-24 06:42:36', NULL),
(243, 'VtkIHO1CMEVYp9d0bsuG3yrgYos2', 'Hashim Abdikadir', 'maxamedcabdiqaadir1998@gmail.com', 'https://lh3.googleusercontent.com/a/ACg8ocIdX9l48vrlJrkohm7XE758AEVjqMG6CcpakKFg-45dvG5VQFTX=s96-c', NULL, 'active', NULL, NULL, NULL, NULL, NULL, 0, NULL, '2026-09-29 09:04:14', '2026-10-07 07:02:11', NULL, NULL, NULL, NULL, NULL, '2026-09-29 09:04:14', '2026-10-07 07:02:11'),
(314, 'YD6qpkhUQOhTIO6YEOWncHuq58r2', 'Kulmis Apps', 'myapkmanager@gmail.com', 'https://lh3.googleusercontent.com/a/ACg8ocKIuZ8fnSQfo0aPjddjd6B3qfq0o7kURy884tOFJ_lrjbzwHpo=s96-c', NULL, 'active', NULL, NULL, NULL, NULL, NULL, 0, NULL, '2026-10-06 04:36:35', '2026-10-10 02:23:18', NULL, NULL, NULL, 'form4', 'learn', '2026-10-06 04:36:48', '2026-10-10 02:23:18'),
(375, 'dummy_1', 'Hodan Abdi', 'hodan-abdi@demo.ilays', 'https://api.dicebear.com/9.x/avataaars/png?seed=hodan-abdi&size=128', 'Form 4 student · Biology lover 🧬', '1', NULL, '$2y$12$BE.RtoKmNsfvv3iHBjHAWe47mqWfo/CkPIM5q4FRbrLFW4mmrSRnS', NULL, NULL, NULL, 0, NULL, '2026-08-12 17:17:02', '2026-10-10 17:17:09', NULL, '611000000', NULL, 'form2', 'teach', '2026-08-12 17:24:02', '2026-10-07 05:17:02'),
(376, 'dummy_2', 'Mahad Warsame', 'mahad-warsame@demo.ilays', 'https://api.dicebear.com/9.x/adventurer/png?seed=mahad-warsame&size=128', 'Future doctor in the making 🩺', '1', NULL, '$2y$12$fs6/vA3oxmkKgFPW9WWu9eyWJl6.046Kg3jw/tGv9CciXthJOl6cu', NULL, NULL, NULL, 0, NULL, '2026-07-07 17:17:02', '2026-10-10 17:17:09', NULL, NULL, NULL, 'form4', 'teach', '2026-07-07 17:23:02', '2026-10-09 23:17:02'),
(377, 'dummy_3', 'Ayaan Hassan', 'ayaan-hassan@demo.ilays', 'https://api.dicebear.com/9.x/big-smile/png?seed=ayaan-hassan&size=128', 'Maths is my thing ➗', '1', NULL, '$2y$12$I3XBb3mBuhpb8Seui8/KtOiIt8vb8t.B5jWD4PbRdEtJ1ipZDus3.', NULL, NULL, NULL, 0, NULL, '2026-08-08 17:17:02', '2026-10-10 17:17:09', NULL, NULL, NULL, 'form1', 'exam', '2026-08-08 17:21:02', '2026-10-06 17:17:02'),
(378, 'dummy_4', 'Liban Farah', 'liban-farah@demo.ilays', 'https://api.dicebear.com/9.x/lorelei/png?seed=liban-farah&size=128', 'Studying for the national exam 📚', '1', NULL, '$2y$12$CtIMN8WpInJagEAXsduY0uWCaPHL/T7LukMZCQ301wybz6tvVO2ni', NULL, NULL, NULL, 0, NULL, '2026-08-31 17:17:03', '2026-10-10 17:17:09', NULL, '611023757', '2026-09-19 17:17:03', 'form4', 'revise', '2026-08-31 17:18:03', '2026-10-08 21:17:03'),
(379, 'dummy_5', 'Sagal Omar', 'sagal-omar@demo.ilays', 'https://api.dicebear.com/9.x/notionists/png?seed=sagal-omar&size=128', 'Chemistry nerd ⚗️', '1', NULL, '$2y$12$0Wk5FKhcxXLtgnCbf6RsnOx2BqWZE7OHtf9dWXNTQMPGPkiqK2gXe', NULL, NULL, NULL, 0, NULL, '2026-07-18 17:17:03', '2026-10-10 17:19:59', '2026-10-23 17:19:59', NULL, NULL, 'form4', 'teach', '2026-07-18 17:23:03', '2026-10-09 07:17:03'),
(380, 'dummy_6', 'Abdirahman Ali', 'abdirahman-ali@demo.ilays', 'https://api.dicebear.com/9.x/avataaars/png?seed=abdirahman-ali&size=128', 'Learning a little every day ✨', '1', NULL, '$2y$12$Vr4OjKhYp59kn98tvYxtAe0Xt7bbGvn1EpOKdV//UDERbI2qGiBIO', NULL, NULL, NULL, 0, NULL, '2026-07-14 17:17:03', '2026-10-10 17:19:59', '2026-09-25 17:19:59', NULL, NULL, 'form4', 'teach', '2026-07-14 17:24:03', '2026-09-21 17:17:03'),
(381, 'dummy_7', 'Nasra Yusuf', 'nasra-yusuf@demo.ilays', 'https://api.dicebear.com/9.x/adventurer/png?seed=nasra-yusuf&size=128', 'Teacher at heart, student for life 🎓', '1', NULL, '$2y$12$1WhnOK476Alz.VJ60WkQS.7Y44NxLI1EN9nkljC/VEFHUhiNTyYum', NULL, NULL, NULL, 0, NULL, '2026-06-23 17:17:03', '2026-10-10 17:19:59', '2026-11-08 17:19:59', '611047514', NULL, 'form4', 'exam', '2026-06-23 17:18:03', '2026-10-10 03:17:03'),
(382, 'dummy_8', 'Guled Jama', 'guled-jama@demo.ilays', 'https://api.dicebear.com/9.x/big-smile/png?seed=guled-jama&size=128', NULL, '1', NULL, '$2y$12$76ktvKz480sCvHj0x.PKH.4X8eiZjXmSC8F.azk6jQwX.uvwzhSRW', NULL, NULL, NULL, 0, NULL, '2026-07-14 17:17:04', '2026-10-10 17:17:09', NULL, NULL, NULL, 'form4', 'learn', '2026-07-14 17:27:04', '2026-10-10 06:17:04'),
(383, 'dummy_9', 'Ifrah Mohamed', 'ifrah-mohamed@demo.ilays', 'https://api.dicebear.com/9.x/lorelei/png?seed=ifrah-mohamed&size=128', 'Form 4 student · Biology lover 🧬', '1', NULL, '$2y$12$62W/3FxcE0i/levHICpX5e8sjmTJVtcnq5zbm/icaH7UPQDV0Sxy2', NULL, NULL, NULL, 0, NULL, '2026-08-25 17:17:04', '2026-10-10 17:17:09', NULL, NULL, NULL, 'university', 'exam', '2026-08-25 17:25:04', '2026-10-10 16:17:04'),
(384, 'dummy_10', 'Khadar Nur', 'khadar-nur@demo.ilays', 'https://api.dicebear.com/9.x/notionists/png?seed=khadar-nur&size=128', 'Future doctor in the making 🩺', '1', NULL, '$2y$12$W.C8Phsj3D/nHNR9llg37ur0RHj0asLVLpMUYU1unt8IpP4t8JLHy', NULL, NULL, NULL, 0, NULL, '2026-07-27 17:17:04', '2026-10-10 17:17:09', NULL, '611071271', NULL, 'form4', 'exam', '2026-07-27 17:24:04', '2026-10-08 03:17:04'),
(385, 'dummy_11', 'Hamda Ismail', 'hamda-ismail@demo.ilays', 'https://api.dicebear.com/9.x/avataaars/png?seed=hamda-ismail&size=128', 'Maths is my thing ➗', '1', NULL, '$2y$12$R9h7NL.UmMEjjtoPEdlswubltok1vVRNFGqz0zllS6M9zy7h8fX8S', NULL, NULL, NULL, 0, NULL, '2026-06-23 17:17:04', '2026-10-10 17:17:09', NULL, NULL, NULL, 'form4', 'revise', '2026-06-23 17:27:04', '2026-10-06 21:17:04'),
(386, 'dummy_12', 'Bashir Aden', 'bashir-aden@demo.ilays', 'https://api.dicebear.com/9.x/adventurer/png?seed=bashir-aden&size=128', 'Studying for the national exam 📚', '1', NULL, '$2y$12$dyJiFYU.k4nWJJA.NnMx7O/wiaLQrT28lyQgs1r0KzqtEk4dU07Ue', NULL, NULL, NULL, 0, NULL, '2026-07-05 17:17:05', '2026-10-10 17:17:09', NULL, NULL, NULL, 'form1', 'revise', '2026-07-05 17:20:05', '2026-09-05 17:17:05'),
(387, 'dummy_13', 'Fadumo Hirsi', 'fadumo-hirsi@demo.ilays', 'https://api.dicebear.com/9.x/big-smile/png?seed=fadumo-hirsi&size=128', 'Chemistry nerd ⚗️', '1', NULL, '$2y$12$dryKaYO7pyyL03Lkrb8hVuG/jARxRi/sUTONHKMovQVv49apdlUhu', NULL, NULL, NULL, 0, NULL, '2026-07-31 17:17:05', '2026-10-10 17:19:59', '2026-10-24 17:19:59', '611095028', NULL, 'university', 'teach', '2026-07-31 17:21:05', '2026-10-10 07:17:05'),
(388, 'dummy_14', 'Mustafe Egal', 'mustafe-egal@demo.ilays', 'https://api.dicebear.com/9.x/lorelei/png?seed=mustafe-egal&size=128', 'Learning a little every day ✨', '1', NULL, '$2y$12$BNGsOYbrvA0.2Yl1V/NHBO1AblOD4RnVtl9uJTlPPQpLvriEdisQ2', NULL, NULL, NULL, 0, NULL, '2026-06-25 17:17:05', '2026-10-10 17:19:59', '2027-09-16 17:19:59', NULL, '2026-10-05 17:17:05', 'form3', 'revise', '2026-06-25 17:19:05', '2026-10-06 17:17:05'),
(389, 'dummy_15', 'Ilhan Dahir', 'ilhan-dahir@demo.ilays', 'https://api.dicebear.com/9.x/notionists/png?seed=ilhan-dahir&size=128', 'Teacher at heart, student for life 🎓', '1', NULL, '$2y$12$yFa5GfFWl67V337rYtm59uCEOnY7rDD8XzuPSMfnXmo2F0Ybedm7a', NULL, NULL, NULL, 0, NULL, '2026-08-25 17:17:05', '2026-10-10 17:19:59', '2026-10-12 17:19:59', NULL, NULL, 'form4', 'exam', '2026-08-25 17:24:05', '2026-10-07 18:17:05'),
(390, 'dummy_16', 'Zakariye Osman', 'zakariye-osman@demo.ilays', 'https://api.dicebear.com/9.x/avataaars/png?seed=zakariye-osman&size=128', NULL, '1', NULL, '$2y$12$7SpkXT1eIIV5TQ0Cxo98c.5djL22xZwBHa9k9a2LEx7Am/wqYd0Ke', NULL, NULL, NULL, 0, NULL, '2026-07-14 17:17:05', '2026-10-10 17:19:59', '2027-09-26 17:19:59', '611118785', NULL, 'university', 'exam', '2026-07-14 17:27:05', '2026-10-09 07:17:05'),
(391, 'dummy_17', 'Ubah Samatar', 'ubah-samatar@demo.ilays', 'https://api.dicebear.com/9.x/adventurer/png?seed=ubah-samatar&size=128', 'Form 4 student · Biology lover 🧬', '1', NULL, '$2y$12$MfoaZKZIALcT6qr/xWUzIOQZPtfcV8r2dKir65K6z32g1yrDKvH96', NULL, NULL, NULL, 0, NULL, '2026-07-26 17:17:06', '2026-10-10 17:17:09', NULL, NULL, NULL, 'other', 'revise', '2026-07-26 17:23:06', '2026-10-08 14:17:06'),
(392, 'dummy_18', 'Abdiwali Gedi', 'abdiwali-gedi@demo.ilays', 'https://api.dicebear.com/9.x/big-smile/png?seed=abdiwali-gedi&size=128', 'Future doctor in the making 🩺', '1', NULL, '$2y$12$vLrOeVOF.GHcm.oIZpus1.SYc5Q0t1tiOkFehUdrYtvyYurIDTtqW', NULL, NULL, NULL, 0, NULL, '2026-08-05 17:17:06', '2026-10-10 17:17:09', NULL, NULL, NULL, 'form1', 'revise', '2026-08-05 17:25:06', '2026-09-09 17:17:06'),
(393, 'dummy_19', 'Amina Kahin', 'amina-kahin@demo.ilays', 'https://api.dicebear.com/9.x/lorelei/png?seed=amina-kahin&size=128', 'Maths is my thing ➗', '1', NULL, '$2y$12$vXggTqaszDREtEAUtN5sf.GiUh1kZtx1kR1d9bfgjc8WpO7cFU4U2', NULL, NULL, NULL, 0, NULL, '2026-08-26 17:17:06', '2026-10-10 17:19:59', '2027-09-25 17:19:59', '611142542', NULL, 'other', 'exam', '2026-08-26 17:20:06', '2026-10-09 05:17:06'),
(394, 'dummy_20', 'Hamza Duale', 'hamza-duale@demo.ilays', 'https://api.dicebear.com/9.x/notionists/png?seed=hamza-duale&size=128', 'Studying for the national exam 📚', '1', NULL, '$2y$12$Xz/MXQNN8fHv.2QfTDsBte68rlhIr1viH/r.5YRZD2gUt16ufVZKu', NULL, NULL, NULL, 0, NULL, '2026-08-01 17:17:06', '2026-10-10 17:17:09', NULL, NULL, NULL, 'form4', 'revise', '2026-08-01 17:27:06', '2026-10-08 01:17:06'),
(395, 'dummy_21', 'Najma Barre', 'najma-barre@demo.ilays', 'https://api.dicebear.com/9.x/avataaars/png?seed=najma-barre&size=128', 'Chemistry nerd ⚗️', '1', NULL, '$2y$12$5ps86egYDeTNFtgmNn.8Y.CEuegzgut7aGcc6ItKMGQcPu.TOJPCq', NULL, NULL, NULL, 0, NULL, '2026-06-20 17:17:07', '2026-10-10 17:17:09', NULL, NULL, NULL, 'form1', 'revise', '2026-06-20 17:18:07', '2026-10-07 01:17:07'),
(396, 'dummy_22', 'Yahye Mire', 'yahye-mire@demo.ilays', 'https://api.dicebear.com/9.x/adventurer/png?seed=yahye-mire&size=128', 'Learning a little every day ✨', '1', NULL, '$2y$12$E9Iarhitpu7H3/v1CDKVk.q/6PATs6T5LbA9v6igeb/ZOus6XyvxG', NULL, NULL, NULL, 0, NULL, '2026-08-03 17:17:07', '2026-10-10 17:17:09', NULL, '611166299', NULL, 'form4', 'teach', '2026-08-03 17:20:07', '2026-10-08 00:17:07'),
(397, 'dummy_23', 'Hibo Qalib', 'hibo-qalib@demo.ilays', 'https://api.dicebear.com/9.x/big-smile/png?seed=hibo-qalib&size=128', 'Teacher at heart, student for life 🎓', '1', NULL, '$2y$12$eXKB1HGz59fs03tw1Y9umeVHERX6XDJ3vzk49xDimSCHwQF5Qzx2W', NULL, NULL, NULL, 0, NULL, '2026-06-15 17:17:07', '2026-10-10 17:17:09', NULL, NULL, NULL, 'other', 'exam', '2026-06-15 17:22:07', '2026-10-09 07:17:07'),
(398, 'dummy_24', 'Salman Awale', 'salman-awale@demo.ilays', 'https://api.dicebear.com/9.x/lorelei/png?seed=salman-awale&size=128', NULL, '1', NULL, '$2y$12$ZCIL9qrXpTVICUPrCQgWKutye7K.Ob06d7haOeIBeC1UPVzG2toxS', NULL, NULL, NULL, 0, NULL, '2026-07-17 17:17:07', '2026-10-10 17:17:09', NULL, NULL, '2026-10-03 17:17:07', 'form4', 'exam', '2026-07-17 17:18:07', '2026-10-02 17:17:07'),
(399, 'dummy_25', 'Deeqa Muse', 'deeqa-muse@demo.ilays', 'https://api.dicebear.com/9.x/notionists/png?seed=deeqa-muse&size=128', 'Form 4 student · Biology lover 🧬', '1', NULL, '$2y$12$yA7177Pclyjr7t8EL0jVpu7N9Sc4obiQooiMVzTzcIrG7ffzRJz3G', NULL, NULL, NULL, 0, NULL, '2026-06-27 17:17:08', '2026-10-10 17:17:09', NULL, '611190056', NULL, 'other', 'exam', '2026-06-27 17:26:08', '2026-10-09 00:17:08'),
(400, 'dummy_26', 'Ridwan Shire', 'ridwan-shire@demo.ilays', 'https://api.dicebear.com/9.x/avataaars/png?seed=ridwan-shire&size=128', 'Future doctor in the making 🩺', '1', NULL, '$2y$12$QAGEHb9hXIqEM1288EPOTeTcb6tD8CUvrKUxRBu6PF/jRWU3k6Xe.', NULL, NULL, NULL, 0, NULL, '2026-08-25 17:17:08', '2026-10-10 17:19:59', '2026-10-17 17:19:59', NULL, NULL, 'form2', 'exam', '2026-08-25 17:21:08', '2026-10-09 12:17:08'),
(401, 'dummy_27', 'Maryan Elmi', 'maryan-elmi@demo.ilays', 'https://api.dicebear.com/9.x/adventurer/png?seed=maryan-elmi&size=128', 'Maths is my thing ➗', '1', NULL, '$2y$12$EkUuPbLgKZpkj8RakUujPOyrUya9G7YLNBctvqVVdGsrq6bc47NF2', NULL, NULL, NULL, 0, NULL, '2026-07-04 17:17:08', '2026-10-10 17:17:09', NULL, NULL, NULL, 'other', 'exam', '2026-07-04 17:18:08', '2026-10-09 03:17:08'),
(402, 'dummy_28', 'Anwar Bile', 'anwar-bile@demo.ilays', 'https://api.dicebear.com/9.x/big-smile/png?seed=anwar-bile&size=128', 'Studying for the national exam 📚', '1', NULL, '$2y$12$SY.MuAvH/hix/Lg6Ic/US.k98CfakZTm51L4wt7ClzRqw5H.VQZZq', NULL, NULL, NULL, 0, NULL, '2026-07-25 17:17:08', '2026-10-10 17:19:59', '2026-11-06 17:19:59', '611213813', NULL, 'form2', 'teach', '2026-07-25 17:22:08', '2026-10-08 13:17:08'),
(403, 'dummy_29', 'Sahra Guled', 'sahra-guled@demo.ilays', 'https://api.dicebear.com/9.x/lorelei/png?seed=sahra-guled&size=128', 'Chemistry nerd ⚗️', '1', NULL, '$2y$12$sS62jwhIH39NBEGkWMMdp.3GtutrQxaB7d59HozVs9SPV9sImrNJy', NULL, NULL, NULL, 0, NULL, '2026-07-12 17:17:09', '2026-10-10 17:17:09', NULL, NULL, NULL, 'university', 'exam', '2026-07-12 17:20:09', '2026-10-07 01:17:09'),
(404, 'dummy_30', 'Faisal Hersi', 'faisal-hersi@demo.ilays', 'https://api.dicebear.com/9.x/notionists/png?seed=faisal-hersi&size=128', 'Learning a little every day ✨', '1', NULL, '$2y$12$N1qdVEIUsK02eqaC7WOVFOti/bQuIJ7q5KnLy4wnvBVu8tZvIaOaO', NULL, NULL, NULL, 0, NULL, '2026-08-05 17:17:09', '2026-10-10 17:19:59', '2026-10-17 17:19:59', NULL, NULL, 'form1', 'teach', '2026-08-05 17:24:09', '2026-09-13 17:17:09');

-- --------------------------------------------------------

--
-- Table structure for table `user_achievements`
--

CREATE TABLE `user_achievements` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `achievement_id` bigint UNSIGNED NOT NULL,
  `unlocked_at` timestamp NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `user_achievements`
--

INSERT INTO `user_achievements` (`id`, `user_id`, `achievement_id`, `unlocked_at`) VALUES
(1, 375, 1, '2026-10-05 03:19:56'),
(2, 375, 5, '2026-09-24 19:19:56'),
(3, 375, 9, '2026-10-09 17:19:56'),
(4, 375, 13, '2026-09-12 00:19:56'),
(5, 375, 17, '2026-09-20 00:19:56'),
(6, 375, 40, '2026-10-10 04:19:56'),
(7, 375, 44, '2026-10-05 18:19:56'),
(8, 375, 45, '2026-09-27 01:19:56'),
(9, 375, 20, '2026-10-01 04:19:56'),
(10, 375, 48, '2026-09-15 10:19:56'),
(11, 375, 49, '2026-09-04 22:19:56'),
(12, 375, 50, '2026-09-08 11:19:56'),
(13, 375, 56, '2026-09-13 03:19:56'),
(14, 375, 57, '2026-09-07 07:19:56'),
(15, 375, 62, '2026-09-20 01:19:56'),
(16, 375, 63, '2026-10-04 00:19:56'),
(17, 375, 64, '2026-09-03 18:19:56'),
(18, 375, 70, '2026-09-27 22:19:56'),
(19, 375, 71, '2026-09-28 07:19:56'),
(20, 375, 76, '2026-09-23 06:19:56'),
(21, 375, 77, '2026-09-14 11:19:56'),
(22, 375, 78, '2026-10-02 03:19:56'),
(23, 375, 81, '2026-09-01 04:19:56'),
(24, 375, 82, '2026-09-12 17:19:56'),
(25, 375, 83, '2026-10-07 21:19:56'),
(26, 375, 85, '2026-09-16 07:19:56'),
(27, 375, 86, '2026-09-06 01:19:56'),
(28, 375, 87, '2026-09-22 19:19:56'),
(29, 375, 91, '2026-10-03 19:19:56'),
(30, 375, 93, '2026-09-12 09:19:56'),
(31, 375, 95, '2026-09-27 11:19:56'),
(32, 375, 97, '2026-09-17 00:19:56'),
(33, 376, 1, '2026-09-29 14:19:56'),
(34, 376, 5, '2026-09-09 22:19:56'),
(35, 376, 9, '2026-10-06 18:19:56'),
(36, 376, 12, '2026-09-15 21:19:56'),
(37, 376, 31, '2026-09-09 07:19:56'),
(38, 376, 13, '2026-10-02 07:19:56'),
(39, 376, 17, '2026-09-02 07:19:56'),
(40, 376, 44, '2026-09-20 06:19:56'),
(41, 376, 45, '2026-10-08 15:19:56'),
(42, 376, 20, '2026-09-26 03:19:56'),
(43, 376, 48, '2026-10-07 12:19:56'),
(44, 376, 49, '2026-09-27 20:19:56'),
(45, 376, 50, '2026-09-21 18:19:56'),
(46, 376, 56, '2026-09-03 18:19:56'),
(47, 376, 57, '2026-09-10 06:19:56'),
(48, 376, 62, '2026-10-10 03:19:56'),
(49, 376, 63, '2026-10-09 05:19:56'),
(50, 376, 70, '2026-09-27 21:19:56'),
(51, 376, 71, '2026-09-27 01:19:56'),
(52, 376, 76, '2026-09-10 21:19:56'),
(53, 376, 77, '2026-09-17 01:19:56'),
(54, 376, 78, '2026-09-01 19:19:56'),
(55, 376, 81, '2026-09-21 00:19:56'),
(56, 376, 82, '2026-09-14 13:19:56'),
(57, 376, 83, '2026-09-22 03:19:56'),
(58, 376, 85, '2026-09-23 05:19:56'),
(59, 376, 86, '2026-09-08 00:19:56'),
(60, 376, 87, '2026-09-12 17:19:56'),
(61, 376, 91, '2026-09-03 15:19:56'),
(62, 376, 95, '2026-09-27 09:19:56'),
(63, 376, 97, '2026-10-09 04:19:56'),
(64, 377, 1, '2026-10-09 12:19:56'),
(65, 377, 5, '2026-09-30 22:19:56'),
(66, 377, 9, '2026-09-04 21:19:56'),
(67, 377, 13, '2026-09-26 10:19:56'),
(68, 377, 17, '2026-09-24 11:19:56'),
(69, 377, 40, '2026-09-14 22:19:56'),
(70, 377, 44, '2026-10-01 13:19:56'),
(71, 377, 45, '2026-09-13 01:19:56'),
(72, 377, 48, '2026-09-29 23:19:56'),
(73, 377, 49, '2026-09-10 21:19:56'),
(74, 377, 50, '2026-10-02 08:19:56'),
(75, 377, 56, '2026-09-23 16:19:56'),
(76, 377, 57, '2026-09-07 21:19:56'),
(77, 377, 62, '2026-10-08 05:19:56'),
(78, 377, 63, '2026-09-18 09:19:56'),
(79, 377, 64, '2026-09-12 14:19:56'),
(80, 377, 70, '2026-09-14 18:19:56'),
(81, 377, 71, '2026-09-25 19:19:56'),
(82, 377, 76, '2026-10-09 06:19:56'),
(83, 377, 77, '2026-09-22 01:19:56'),
(84, 377, 78, '2026-09-01 14:19:56'),
(85, 377, 81, '2026-10-06 14:19:56'),
(86, 377, 82, '2026-09-29 20:19:56'),
(87, 377, 83, '2026-09-25 11:19:56'),
(88, 377, 85, '2026-09-08 15:19:56'),
(89, 377, 86, '2026-09-26 13:19:56'),
(90, 377, 87, '2026-09-16 06:19:56'),
(91, 377, 91, '2026-09-03 16:19:56'),
(92, 377, 93, '2026-10-03 13:19:56'),
(93, 377, 95, '2026-10-10 03:19:56'),
(94, 377, 97, '2026-09-25 08:19:56'),
(95, 378, 1, '2026-10-03 07:19:56'),
(96, 378, 5, '2026-09-19 16:19:56'),
(97, 378, 9, '2026-09-24 10:19:56'),
(98, 378, 12, '2026-09-17 23:19:56'),
(99, 378, 31, '2026-09-01 23:19:56'),
(100, 378, 13, '2026-09-13 02:19:56'),
(101, 378, 35, '2026-09-02 06:19:56'),
(102, 378, 14, '2026-09-16 21:19:56'),
(103, 378, 17, '2026-10-09 14:19:56'),
(104, 378, 44, '2026-09-07 14:19:56'),
(105, 378, 45, '2026-09-28 18:19:56'),
(106, 378, 20, '2026-09-24 03:19:56'),
(107, 378, 48, '2026-10-02 14:19:56'),
(108, 378, 49, '2026-10-09 13:19:56'),
(109, 378, 50, '2026-10-01 01:19:56'),
(110, 378, 51, '2026-09-10 06:19:56'),
(111, 378, 56, '2026-09-13 21:19:56'),
(112, 378, 57, '2026-09-01 00:19:56'),
(113, 378, 62, '2026-09-07 22:19:56'),
(114, 378, 63, '2026-09-09 09:19:56'),
(115, 378, 64, '2026-09-16 15:19:56'),
(116, 378, 70, '2026-09-05 02:19:56'),
(117, 378, 71, '2026-09-04 17:19:56'),
(118, 378, 76, '2026-10-07 01:19:56'),
(119, 378, 77, '2026-09-20 02:19:56'),
(120, 378, 78, '2026-09-08 00:19:56'),
(121, 378, 81, '2026-09-11 03:19:56'),
(122, 378, 82, '2026-09-14 22:19:56'),
(123, 378, 83, '2026-09-16 23:19:56'),
(124, 378, 85, '2026-09-23 22:19:56'),
(125, 378, 86, '2026-10-01 01:19:56'),
(126, 378, 87, '2026-09-25 12:19:56'),
(127, 378, 93, '2026-09-27 05:19:56'),
(128, 378, 95, '2026-10-10 06:19:56'),
(129, 378, 97, '2026-08-31 10:19:56'),
(130, 379, 1, '2026-10-01 04:19:56'),
(131, 379, 9, '2026-10-02 16:19:56'),
(132, 379, 17, '2026-09-20 06:19:56'),
(133, 379, 44, '2026-09-23 03:19:56'),
(134, 379, 45, '2026-09-05 02:19:56'),
(135, 379, 48, '2026-09-09 08:19:56'),
(136, 379, 49, '2026-09-19 11:19:56'),
(137, 379, 50, '2026-09-08 14:19:56'),
(138, 379, 56, '2026-09-26 10:19:56'),
(139, 379, 57, '2026-10-10 05:19:56'),
(140, 379, 62, '2026-09-23 09:19:56'),
(141, 379, 63, '2026-09-19 15:19:56'),
(142, 379, 64, '2026-10-06 14:19:56'),
(143, 379, 70, '2026-09-08 19:19:56'),
(144, 379, 71, '2026-09-24 16:19:56'),
(145, 379, 76, '2026-10-06 15:19:56'),
(146, 379, 77, '2026-09-29 15:19:56'),
(147, 379, 78, '2026-09-29 01:19:56'),
(148, 379, 81, '2026-09-11 06:19:56'),
(149, 379, 82, '2026-09-15 00:19:56'),
(150, 379, 83, '2026-09-15 23:19:56'),
(151, 379, 91, '2026-09-30 09:19:56'),
(152, 379, 95, '2026-09-22 08:19:56'),
(153, 379, 97, '2026-10-07 18:19:56'),
(154, 380, 1, '2026-10-03 08:19:56'),
(155, 380, 5, '2026-10-03 09:19:56'),
(156, 380, 9, '2026-09-22 10:19:56'),
(157, 380, 12, '2026-09-04 08:19:56'),
(158, 380, 13, '2026-09-25 12:19:56'),
(159, 380, 35, '2026-10-08 19:19:56'),
(160, 380, 17, '2026-09-05 18:19:56'),
(161, 380, 40, '2026-10-08 21:19:56'),
(162, 380, 44, '2026-09-05 10:19:56'),
(163, 380, 45, '2026-09-12 09:19:56'),
(164, 380, 48, '2026-09-11 17:19:56'),
(165, 380, 49, '2026-09-22 04:19:56'),
(166, 380, 50, '2026-10-02 14:19:56'),
(167, 380, 56, '2026-09-13 10:19:56'),
(168, 380, 57, '2026-09-03 11:19:56'),
(169, 380, 62, '2026-09-11 08:19:56'),
(170, 380, 63, '2026-09-25 03:19:56'),
(171, 380, 64, '2026-10-07 11:19:56'),
(172, 380, 70, '2026-09-22 05:19:56'),
(173, 380, 71, '2026-09-01 10:19:56'),
(174, 380, 76, '2026-09-11 04:19:56'),
(175, 380, 77, '2026-10-05 10:19:56'),
(176, 380, 78, '2026-09-15 07:19:56'),
(177, 380, 81, '2026-10-09 10:19:56'),
(178, 380, 82, '2026-09-13 12:19:56'),
(179, 380, 83, '2026-10-07 02:19:56'),
(180, 380, 85, '2026-09-07 14:19:56'),
(181, 380, 86, '2026-09-17 20:19:56'),
(182, 380, 87, '2026-10-08 12:19:56'),
(183, 380, 91, '2026-09-26 18:19:56'),
(184, 380, 93, '2026-09-13 05:19:56'),
(185, 380, 95, '2026-09-18 17:19:56'),
(186, 380, 97, '2026-09-19 19:19:56'),
(187, 381, 1, '2026-09-02 02:19:56'),
(188, 381, 9, '2026-09-09 01:19:56'),
(189, 381, 12, '2026-08-30 21:19:56'),
(190, 381, 13, '2026-09-18 22:19:56'),
(191, 381, 35, '2026-09-12 07:19:56'),
(192, 381, 14, '2026-10-04 01:19:56'),
(193, 381, 36, '2026-10-10 03:19:56'),
(194, 381, 17, '2026-09-21 15:19:56'),
(195, 381, 44, '2026-09-21 14:19:56'),
(196, 381, 45, '2026-09-28 14:19:56'),
(197, 381, 48, '2026-09-29 06:19:56'),
(198, 381, 49, '2026-09-10 00:19:56'),
(199, 381, 50, '2026-09-16 17:19:56'),
(200, 381, 56, '2026-09-22 05:19:56'),
(201, 381, 57, '2026-09-06 17:19:56'),
(202, 381, 62, '2026-10-04 09:19:56'),
(203, 381, 63, '2026-09-26 05:19:56'),
(204, 381, 64, '2026-10-04 15:19:56'),
(205, 381, 70, '2026-08-31 03:19:56'),
(206, 381, 71, '2026-10-09 00:19:56'),
(207, 381, 76, '2026-09-10 15:19:56'),
(208, 381, 77, '2026-09-08 05:19:56'),
(209, 381, 78, '2026-09-03 00:19:56'),
(210, 381, 81, '2026-09-05 08:19:56'),
(211, 381, 82, '2026-09-01 20:19:56'),
(212, 381, 83, '2026-09-29 10:19:56'),
(213, 381, 91, '2026-09-07 07:19:56'),
(214, 381, 95, '2026-09-05 10:19:56'),
(215, 381, 97, '2026-09-12 03:19:56'),
(216, 381, 98, '2026-10-01 10:19:56'),
(217, 382, 1, '2026-09-07 15:19:56'),
(218, 382, 5, '2026-10-06 05:19:56'),
(219, 382, 9, '2026-09-25 04:19:56'),
(220, 382, 12, '2026-09-10 23:19:56'),
(221, 382, 13, '2026-09-22 00:19:56'),
(222, 382, 35, '2026-09-07 20:19:56'),
(223, 382, 17, '2026-09-06 03:19:56'),
(224, 382, 44, '2026-10-04 00:19:56'),
(225, 382, 45, '2026-09-28 15:19:56'),
(226, 382, 48, '2026-09-15 13:19:56'),
(227, 382, 49, '2026-09-29 21:19:56'),
(228, 382, 56, '2026-09-09 04:19:56'),
(229, 382, 57, '2026-09-08 12:19:56'),
(230, 382, 62, '2026-10-05 01:19:56'),
(231, 382, 63, '2026-09-27 12:19:56'),
(232, 382, 70, '2026-09-10 20:19:56'),
(233, 382, 76, '2026-09-24 18:19:56'),
(234, 382, 77, '2026-09-10 16:19:56'),
(235, 382, 81, '2026-09-11 15:19:56'),
(236, 382, 82, '2026-09-02 17:19:56'),
(237, 382, 85, '2026-10-06 10:19:56'),
(238, 382, 86, '2026-09-23 10:19:56'),
(239, 382, 91, '2026-10-08 10:19:56'),
(240, 382, 95, '2026-10-10 15:19:56'),
(241, 382, 97, '2026-10-04 21:19:56'),
(242, 383, 1, '2026-09-06 17:19:57'),
(243, 383, 9, '2026-09-22 09:19:57'),
(244, 383, 13, '2026-10-05 03:19:57'),
(245, 383, 35, '2026-09-29 11:19:57'),
(246, 383, 17, '2026-09-30 22:19:57'),
(247, 383, 40, '2026-09-12 16:19:57'),
(248, 383, 44, '2026-10-09 17:19:57'),
(249, 383, 45, '2026-09-29 17:19:57'),
(250, 383, 20, '2026-09-14 16:19:57'),
(251, 383, 48, '2026-09-26 16:19:57'),
(252, 383, 49, '2026-09-03 21:19:57'),
(253, 383, 50, '2026-09-13 19:19:57'),
(254, 383, 51, '2026-09-27 06:19:57'),
(255, 383, 56, '2026-09-07 04:19:57'),
(256, 383, 57, '2026-10-05 23:19:57'),
(257, 383, 62, '2026-09-26 16:19:57'),
(258, 383, 63, '2026-10-03 03:19:57'),
(259, 383, 64, '2026-09-14 17:19:57'),
(260, 383, 70, '2026-10-09 19:19:57'),
(261, 383, 71, '2026-10-01 17:19:57'),
(262, 383, 76, '2026-09-13 16:19:57'),
(263, 383, 77, '2026-10-10 06:19:57'),
(264, 383, 78, '2026-09-13 03:19:57'),
(265, 383, 81, '2026-09-30 09:19:57'),
(266, 383, 82, '2026-09-13 14:19:57'),
(267, 383, 83, '2026-09-14 20:19:57'),
(268, 383, 85, '2026-09-25 08:19:57'),
(269, 383, 86, '2026-10-01 07:19:57'),
(270, 383, 87, '2026-09-21 10:19:57'),
(271, 383, 91, '2026-09-28 22:19:57'),
(272, 383, 93, '2026-09-04 01:19:57'),
(273, 383, 95, '2026-09-23 05:19:57'),
(274, 383, 97, '2026-09-11 12:19:57'),
(275, 384, 1, '2026-09-09 12:19:57'),
(276, 384, 9, '2026-09-27 20:19:57'),
(277, 384, 12, '2026-09-05 16:19:57'),
(278, 384, 13, '2026-09-17 11:19:57'),
(279, 384, 35, '2026-09-30 07:19:57'),
(280, 384, 14, '2026-10-08 12:19:57'),
(281, 384, 17, '2026-09-25 04:19:57'),
(282, 384, 44, '2026-09-19 11:19:57'),
(283, 384, 45, '2026-09-12 04:19:57'),
(284, 384, 48, '2026-09-04 13:19:57'),
(285, 384, 49, '2026-10-01 00:19:57'),
(286, 384, 50, '2026-09-26 12:19:57'),
(287, 384, 56, '2026-09-25 21:19:57'),
(288, 384, 57, '2026-09-09 05:19:57'),
(289, 384, 62, '2026-09-26 03:19:57'),
(290, 384, 63, '2026-09-02 05:19:57'),
(291, 384, 64, '2026-09-30 17:19:57'),
(292, 384, 70, '2026-09-14 03:19:57'),
(293, 384, 71, '2026-09-19 19:19:57'),
(294, 384, 76, '2026-10-07 13:19:57'),
(295, 384, 77, '2026-10-07 16:19:57'),
(296, 384, 78, '2026-10-03 10:19:57'),
(297, 384, 81, '2026-10-02 11:19:57'),
(298, 384, 82, '2026-09-19 18:19:57'),
(299, 384, 83, '2026-10-06 16:19:57'),
(300, 384, 85, '2026-10-05 07:19:57'),
(301, 384, 86, '2026-09-28 00:19:57'),
(302, 384, 87, '2026-10-08 13:19:57'),
(303, 384, 91, '2026-09-27 15:19:57'),
(304, 384, 93, '2026-09-13 19:19:57'),
(305, 384, 95, '2026-09-17 19:19:57'),
(306, 384, 97, '2026-09-14 13:19:57'),
(307, 385, 1, '2026-09-29 01:19:57'),
(308, 385, 5, '2026-09-29 08:19:57'),
(309, 385, 9, '2026-09-28 08:19:57'),
(310, 385, 13, '2026-09-28 18:19:57'),
(311, 385, 35, '2026-09-08 09:19:57'),
(312, 385, 14, '2026-09-08 19:19:57'),
(313, 385, 17, '2026-09-21 18:19:57'),
(314, 385, 40, '2026-09-19 03:19:57'),
(315, 385, 44, '2026-10-10 05:19:57'),
(316, 385, 45, '2026-10-01 16:19:57'),
(317, 385, 20, '2026-09-02 18:19:57'),
(318, 385, 48, '2026-09-04 15:19:57'),
(319, 385, 49, '2026-09-28 22:19:57'),
(320, 385, 50, '2026-09-21 21:19:57'),
(321, 385, 51, '2026-09-25 03:19:57'),
(322, 385, 56, '2026-09-05 21:19:57'),
(323, 385, 57, '2026-09-29 15:19:57'),
(324, 385, 62, '2026-09-27 14:19:57'),
(325, 385, 63, '2026-09-11 23:19:57'),
(326, 385, 64, '2026-10-06 21:19:57'),
(327, 385, 70, '2026-09-11 02:19:57'),
(328, 385, 71, '2026-08-30 18:19:57'),
(329, 385, 76, '2026-09-27 14:19:57'),
(330, 385, 77, '2026-10-02 07:19:57'),
(331, 385, 78, '2026-09-27 08:19:57'),
(332, 385, 81, '2026-09-11 11:19:57'),
(333, 385, 82, '2026-09-05 11:19:57'),
(334, 385, 83, '2026-09-13 05:19:57'),
(335, 385, 85, '2026-10-06 05:19:57'),
(336, 385, 86, '2026-09-11 12:19:57'),
(337, 385, 87, '2026-10-02 19:19:57'),
(338, 385, 91, '2026-10-09 10:19:57'),
(339, 385, 93, '2026-10-06 07:19:57'),
(340, 385, 95, '2026-08-31 20:19:57'),
(341, 385, 97, '2026-09-08 06:19:57'),
(342, 385, 98, '2026-09-30 09:19:57'),
(343, 386, 1, '2026-09-12 01:19:57'),
(344, 386, 5, '2026-09-10 10:19:57'),
(345, 386, 9, '2026-09-28 22:19:57'),
(346, 386, 12, '2026-09-24 00:19:57'),
(347, 386, 31, '2026-09-10 08:19:57'),
(348, 386, 13, '2026-09-25 10:19:57'),
(349, 386, 35, '2026-09-04 12:19:57'),
(350, 386, 14, '2026-09-29 19:19:57'),
(351, 386, 17, '2026-09-15 13:19:57'),
(352, 386, 44, '2026-10-08 04:19:57'),
(353, 386, 48, '2026-09-27 12:19:57'),
(354, 386, 49, '2026-10-10 05:19:57'),
(355, 386, 50, '2026-09-03 22:19:57'),
(356, 386, 51, '2026-09-19 05:19:57'),
(357, 386, 56, '2026-09-14 06:19:57'),
(358, 386, 57, '2026-09-25 18:19:57'),
(359, 386, 62, '2026-10-01 19:19:57'),
(360, 386, 63, '2026-09-07 06:19:57'),
(361, 386, 64, '2026-09-24 05:19:57'),
(362, 386, 70, '2026-09-27 10:19:57'),
(363, 386, 71, '2026-09-07 08:19:57'),
(364, 386, 76, '2026-09-22 15:19:57'),
(365, 386, 77, '2026-10-03 11:19:57'),
(366, 386, 78, '2026-09-25 08:19:57'),
(367, 386, 79, '2026-09-19 20:19:57'),
(368, 386, 81, '2026-09-15 17:19:57'),
(369, 386, 82, '2026-10-01 09:19:57'),
(370, 386, 83, '2026-09-23 03:19:57'),
(371, 386, 85, '2026-09-10 05:19:57'),
(372, 386, 86, '2026-09-07 10:19:57'),
(373, 386, 87, '2026-09-12 00:19:57'),
(374, 386, 91, '2026-09-24 17:19:57'),
(375, 386, 93, '2026-09-03 21:19:57'),
(376, 386, 95, '2026-10-06 17:19:57'),
(377, 386, 97, '2026-09-13 20:19:57'),
(378, 387, 1, '2026-09-09 16:19:57'),
(379, 387, 5, '2026-08-31 22:19:57'),
(380, 387, 9, '2026-09-29 16:19:57'),
(381, 387, 13, '2026-09-21 10:19:57'),
(382, 387, 17, '2026-09-29 16:19:57'),
(383, 387, 40, '2026-09-03 08:19:57'),
(384, 387, 44, '2026-09-11 12:19:57'),
(385, 387, 45, '2026-09-04 19:19:57'),
(386, 387, 48, '2026-10-05 19:19:57'),
(387, 387, 49, '2026-09-09 10:19:57'),
(388, 387, 50, '2026-09-04 22:19:57'),
(389, 387, 51, '2026-09-11 03:19:57'),
(390, 387, 56, '2026-09-01 17:19:57'),
(391, 387, 57, '2026-09-01 03:19:57'),
(392, 387, 62, '2026-09-12 21:19:57'),
(393, 387, 63, '2026-09-18 04:19:57'),
(394, 387, 64, '2026-08-31 21:19:57'),
(395, 387, 70, '2026-09-08 08:19:57'),
(396, 387, 71, '2026-10-06 22:19:57'),
(397, 387, 76, '2026-09-19 01:19:57'),
(398, 387, 77, '2026-09-23 16:19:57'),
(399, 387, 78, '2026-09-28 11:19:57'),
(400, 387, 81, '2026-09-27 14:19:57'),
(401, 387, 82, '2026-09-18 16:19:57'),
(402, 387, 83, '2026-09-19 11:19:57'),
(403, 387, 85, '2026-09-17 19:19:57'),
(404, 387, 86, '2026-09-10 02:19:57'),
(405, 387, 87, '2026-09-16 06:19:57'),
(406, 387, 91, '2026-10-03 02:19:57'),
(407, 387, 93, '2026-10-01 18:19:57'),
(408, 387, 95, '2026-09-10 07:19:57'),
(409, 387, 97, '2026-09-09 19:19:57'),
(410, 388, 1, '2026-10-02 08:19:57'),
(411, 388, 5, '2026-10-04 18:19:57'),
(412, 388, 9, '2026-09-19 07:19:57'),
(413, 388, 12, '2026-09-11 11:19:57'),
(414, 388, 13, '2026-09-06 14:19:57'),
(415, 388, 17, '2026-10-04 16:19:57'),
(416, 388, 44, '2026-09-30 05:19:57'),
(417, 388, 45, '2026-10-03 20:19:57'),
(418, 388, 48, '2026-09-09 00:19:57'),
(419, 388, 49, '2026-09-27 00:19:57'),
(420, 388, 50, '2026-09-10 03:19:57'),
(421, 388, 56, '2026-10-09 03:19:57'),
(422, 388, 57, '2026-09-08 08:19:57'),
(423, 388, 62, '2026-09-01 04:19:57'),
(424, 388, 63, '2026-09-03 12:19:57'),
(425, 388, 70, '2026-09-02 14:19:57'),
(426, 388, 71, '2026-09-07 18:19:57'),
(427, 388, 76, '2026-09-02 22:19:57'),
(428, 388, 77, '2026-09-12 10:19:57'),
(429, 388, 78, '2026-10-07 09:19:57'),
(430, 388, 81, '2026-10-09 21:19:57'),
(431, 388, 82, '2026-09-17 07:19:57'),
(432, 388, 83, '2026-09-27 00:19:57'),
(433, 388, 85, '2026-09-13 01:19:57'),
(434, 388, 86, '2026-10-06 22:19:57'),
(435, 388, 87, '2026-09-11 02:19:57'),
(436, 388, 91, '2026-09-11 12:19:57'),
(437, 388, 93, '2026-09-14 22:19:57'),
(438, 388, 95, '2026-09-16 07:19:57'),
(439, 388, 97, '2026-09-18 05:19:57'),
(440, 388, 98, '2026-09-09 23:19:57'),
(441, 389, 1, '2026-09-20 18:19:57'),
(442, 389, 5, '2026-09-21 00:19:57'),
(443, 389, 9, '2026-10-10 12:19:57'),
(444, 389, 12, '2026-09-23 01:19:57'),
(445, 389, 13, '2026-10-04 13:19:57'),
(446, 389, 35, '2026-09-27 12:19:57'),
(447, 389, 17, '2026-10-06 07:19:57'),
(448, 389, 44, '2026-09-06 14:19:57'),
(449, 389, 45, '2026-09-27 15:19:57'),
(450, 389, 48, '2026-09-12 02:19:57'),
(451, 389, 49, '2026-09-13 15:19:57'),
(452, 389, 50, '2026-09-30 22:19:57'),
(453, 389, 56, '2026-09-15 17:19:57'),
(454, 389, 57, '2026-09-21 04:19:57'),
(455, 389, 62, '2026-10-10 07:19:57'),
(456, 389, 70, '2026-09-04 03:19:57'),
(457, 389, 71, '2026-10-02 10:19:57'),
(458, 389, 76, '2026-10-09 02:19:57'),
(459, 389, 77, '2026-10-06 04:19:57'),
(460, 389, 78, '2026-10-07 17:19:57'),
(461, 389, 81, '2026-09-15 11:19:57'),
(462, 389, 82, '2026-09-05 22:19:57'),
(463, 389, 83, '2026-09-10 19:19:57'),
(464, 389, 85, '2026-09-17 02:19:57'),
(465, 389, 86, '2026-09-24 14:19:57'),
(466, 389, 87, '2026-09-16 18:19:57'),
(467, 389, 91, '2026-09-11 11:19:57'),
(468, 389, 93, '2026-09-02 15:19:57'),
(469, 389, 95, '2026-09-10 14:19:57'),
(470, 389, 97, '2026-09-30 03:19:57'),
(471, 390, 1, '2026-10-10 06:19:57'),
(472, 390, 5, '2026-09-01 00:19:57'),
(473, 390, 9, '2026-09-12 08:19:57'),
(474, 390, 12, '2026-09-20 00:19:57'),
(475, 390, 31, '2026-09-23 14:19:57'),
(476, 390, 13, '2026-09-13 14:19:57'),
(477, 390, 35, '2026-09-04 06:19:57'),
(478, 390, 17, '2026-09-15 13:19:57'),
(479, 390, 44, '2026-08-31 18:19:57'),
(480, 390, 45, '2026-09-16 17:19:57'),
(481, 390, 48, '2026-10-05 16:19:57'),
(482, 390, 49, '2026-09-29 20:19:57'),
(483, 390, 50, '2026-10-09 15:19:57'),
(484, 390, 56, '2026-09-04 07:19:57'),
(485, 390, 57, '2026-09-23 05:19:57'),
(486, 390, 62, '2026-09-11 15:19:57'),
(487, 390, 63, '2026-10-03 17:19:57'),
(488, 390, 64, '2026-09-24 19:19:57'),
(489, 390, 70, '2026-09-29 10:19:57'),
(490, 390, 71, '2026-09-24 23:19:57'),
(491, 390, 76, '2026-10-06 19:19:57'),
(492, 390, 77, '2026-09-26 18:19:57'),
(493, 390, 78, '2026-09-28 14:19:57'),
(494, 390, 81, '2026-08-31 23:19:57'),
(495, 390, 82, '2026-10-01 01:19:57'),
(496, 390, 83, '2026-09-21 14:19:57'),
(497, 390, 85, '2026-09-02 08:19:57'),
(498, 390, 86, '2026-09-19 00:19:57'),
(499, 390, 87, '2026-09-13 21:19:57'),
(500, 390, 91, '2026-09-20 20:19:57'),
(501, 390, 93, '2026-09-07 04:19:57'),
(502, 390, 95, '2026-09-07 16:19:57'),
(503, 390, 97, '2026-09-21 04:19:57'),
(504, 391, 1, '2026-10-05 06:19:57'),
(505, 391, 9, '2026-10-04 13:19:57'),
(506, 391, 17, '2026-09-05 18:19:57'),
(507, 391, 44, '2026-09-25 11:19:57'),
(508, 391, 48, '2026-09-27 05:19:57'),
(509, 391, 49, '2026-08-30 21:19:57'),
(510, 391, 50, '2026-09-04 13:19:57'),
(511, 391, 56, '2026-09-09 01:19:57'),
(512, 391, 57, '2026-09-15 12:19:57'),
(513, 391, 62, '2026-09-23 10:19:57'),
(514, 391, 63, '2026-09-19 21:19:57'),
(515, 391, 64, '2026-09-01 13:19:57'),
(516, 391, 70, '2026-09-20 08:19:57'),
(517, 391, 71, '2026-10-07 17:19:57'),
(518, 391, 76, '2026-09-15 10:19:57'),
(519, 391, 77, '2026-09-15 02:19:57'),
(520, 391, 78, '2026-09-30 09:19:57'),
(521, 391, 81, '2026-10-08 12:19:57'),
(522, 391, 82, '2026-09-24 17:19:57'),
(523, 391, 83, '2026-09-26 15:19:57'),
(524, 391, 85, '2026-10-06 04:19:57'),
(525, 391, 93, '2026-09-19 00:19:57'),
(526, 391, 95, '2026-10-09 14:19:57'),
(527, 391, 97, '2026-09-24 22:19:57'),
(528, 392, 1, '2026-09-21 10:19:57'),
(529, 392, 5, '2026-09-29 23:19:57'),
(530, 392, 9, '2026-09-19 04:19:57'),
(531, 392, 12, '2026-10-05 20:19:57'),
(532, 392, 13, '2026-09-03 08:19:57'),
(533, 392, 17, '2026-09-10 11:19:57'),
(534, 392, 44, '2026-09-29 16:19:57'),
(535, 392, 45, '2026-09-13 13:19:57'),
(536, 392, 20, '2026-10-02 22:19:57'),
(537, 392, 48, '2026-09-11 07:19:57'),
(538, 392, 49, '2026-09-26 10:19:57'),
(539, 392, 50, '2026-10-08 07:19:57'),
(540, 392, 51, '2026-09-08 19:19:57'),
(541, 392, 56, '2026-09-14 08:19:57'),
(542, 392, 57, '2026-09-24 11:19:57'),
(543, 392, 58, '2026-09-18 08:19:57'),
(544, 392, 62, '2026-09-05 06:19:57'),
(545, 392, 63, '2026-09-30 07:19:57'),
(546, 392, 64, '2026-09-29 06:19:57'),
(547, 392, 70, '2026-09-30 08:19:57'),
(548, 392, 71, '2026-09-05 18:19:57'),
(549, 392, 76, '2026-10-03 17:19:57'),
(550, 392, 77, '2026-09-15 02:19:57'),
(551, 392, 78, '2026-09-21 06:19:57'),
(552, 392, 81, '2026-09-09 04:19:57'),
(553, 392, 82, '2026-10-05 22:19:57'),
(554, 392, 83, '2026-09-29 21:19:57'),
(555, 392, 85, '2026-09-20 17:19:57'),
(556, 392, 86, '2026-10-10 16:19:57'),
(557, 392, 87, '2026-09-15 09:19:57'),
(558, 392, 91, '2026-09-19 02:19:57'),
(559, 392, 93, '2026-09-14 08:19:57'),
(560, 392, 95, '2026-08-31 07:19:57'),
(561, 392, 97, '2026-10-04 09:19:57'),
(562, 393, 1, '2026-09-05 11:19:57'),
(563, 393, 5, '2026-10-07 13:19:57'),
(564, 393, 9, '2026-09-12 21:19:57'),
(565, 393, 13, '2026-08-31 15:19:57'),
(566, 393, 17, '2026-09-17 23:19:57'),
(567, 393, 44, '2026-09-06 13:19:57'),
(568, 393, 45, '2026-09-20 02:19:57'),
(569, 393, 20, '2026-09-28 01:19:57'),
(570, 393, 48, '2026-09-07 09:19:57'),
(571, 393, 49, '2026-09-07 10:19:57'),
(572, 393, 50, '2026-09-10 14:19:57'),
(573, 393, 51, '2026-09-01 11:19:57'),
(574, 393, 56, '2026-09-26 01:19:57'),
(575, 393, 57, '2026-09-23 06:19:57'),
(576, 393, 62, '2026-10-01 08:19:57'),
(577, 393, 63, '2026-10-08 10:19:57'),
(578, 393, 64, '2026-09-19 06:19:57'),
(579, 393, 70, '2026-10-08 18:19:57'),
(580, 393, 71, '2026-10-04 08:19:57'),
(581, 393, 76, '2026-09-03 11:19:57'),
(582, 393, 77, '2026-09-02 04:19:57'),
(583, 393, 78, '2026-10-01 12:19:57'),
(584, 393, 81, '2026-09-12 09:19:57'),
(585, 393, 82, '2026-09-17 01:19:57'),
(586, 393, 83, '2026-09-03 06:19:57'),
(587, 393, 85, '2026-09-01 09:19:57'),
(588, 393, 86, '2026-09-05 21:19:57'),
(589, 393, 87, '2026-09-17 02:19:57'),
(590, 393, 91, '2026-09-11 14:19:57'),
(591, 393, 93, '2026-09-23 22:19:57'),
(592, 393, 95, '2026-10-08 13:19:57'),
(593, 393, 97, '2026-09-11 23:19:57'),
(594, 394, 1, '2026-09-19 05:19:57'),
(595, 394, 5, '2026-10-04 02:19:58'),
(596, 394, 9, '2026-09-09 09:19:58'),
(597, 394, 12, '2026-09-20 12:19:58'),
(598, 394, 13, '2026-09-07 01:19:58'),
(599, 394, 17, '2026-09-02 14:19:58'),
(600, 394, 44, '2026-09-29 10:19:58'),
(601, 394, 45, '2026-10-03 14:19:58'),
(602, 394, 20, '2026-09-20 22:19:58'),
(603, 394, 48, '2026-09-01 08:19:58'),
(604, 394, 49, '2026-09-09 15:19:58'),
(605, 394, 50, '2026-09-29 00:19:58'),
(606, 394, 51, '2026-09-24 13:19:58'),
(607, 394, 56, '2026-10-03 17:19:58'),
(608, 394, 57, '2026-09-12 19:19:58'),
(609, 394, 62, '2026-09-06 08:19:58'),
(610, 394, 63, '2026-09-05 17:19:58'),
(611, 394, 64, '2026-09-28 15:19:58'),
(612, 394, 70, '2026-09-12 05:19:58'),
(613, 394, 71, '2026-10-04 22:19:58'),
(614, 394, 76, '2026-09-11 13:19:58'),
(615, 394, 77, '2026-09-04 18:19:58'),
(616, 394, 78, '2026-09-04 18:19:58'),
(617, 394, 81, '2026-10-06 15:19:58'),
(618, 394, 82, '2026-10-10 17:19:58'),
(619, 394, 83, '2026-09-27 17:19:58'),
(620, 394, 85, '2026-09-23 02:19:58'),
(621, 394, 86, '2026-09-27 01:19:58'),
(622, 394, 87, '2026-10-03 08:19:58'),
(623, 394, 91, '2026-09-09 13:19:58'),
(624, 394, 93, '2026-10-05 11:19:58'),
(625, 394, 95, '2026-10-06 03:19:58'),
(626, 394, 97, '2026-10-06 10:19:58'),
(627, 395, 1, '2026-09-11 23:19:58'),
(628, 395, 5, '2026-09-01 03:19:58'),
(629, 395, 9, '2026-09-20 18:19:58'),
(630, 395, 13, '2026-09-29 10:19:58'),
(631, 395, 17, '2026-10-04 04:19:58'),
(632, 395, 44, '2026-09-29 10:19:58'),
(633, 395, 45, '2026-10-02 03:19:58'),
(634, 395, 48, '2026-09-16 05:19:58'),
(635, 395, 49, '2026-10-08 21:19:58'),
(636, 395, 50, '2026-09-30 12:19:58'),
(637, 395, 56, '2026-09-28 15:19:58'),
(638, 395, 57, '2026-10-04 10:19:58'),
(639, 395, 62, '2026-10-07 21:19:58'),
(640, 395, 63, '2026-10-06 11:19:58'),
(641, 395, 70, '2026-09-14 18:19:58'),
(642, 395, 71, '2026-10-03 07:19:58'),
(643, 395, 76, '2026-09-08 06:19:58'),
(644, 395, 77, '2026-10-07 01:19:58'),
(645, 395, 78, '2026-09-25 20:19:58'),
(646, 395, 81, '2026-09-24 17:19:58'),
(647, 395, 82, '2026-09-14 23:19:58'),
(648, 395, 83, '2026-09-01 01:19:58'),
(649, 395, 85, '2026-10-06 12:19:58'),
(650, 395, 86, '2026-09-24 10:19:58'),
(651, 395, 87, '2026-10-08 12:19:58'),
(652, 395, 91, '2026-09-23 02:19:58'),
(653, 395, 93, '2026-09-11 13:19:58'),
(654, 395, 97, '2026-09-04 02:19:58'),
(655, 395, 98, '2026-09-16 14:19:58'),
(656, 396, 1, '2026-09-19 07:19:58'),
(657, 396, 5, '2026-09-21 14:19:58'),
(658, 396, 9, '2026-10-01 12:19:58'),
(659, 396, 12, '2026-09-21 02:19:58'),
(660, 396, 17, '2026-09-05 12:19:58'),
(661, 396, 44, '2026-09-28 09:19:58'),
(662, 396, 45, '2026-09-10 10:19:58'),
(663, 396, 48, '2026-09-15 14:19:58'),
(664, 396, 49, '2026-09-22 19:19:58'),
(665, 396, 50, '2026-10-02 17:19:58'),
(666, 396, 56, '2026-09-21 12:19:58'),
(667, 396, 57, '2026-10-01 16:19:58'),
(668, 396, 62, '2026-09-08 00:19:58'),
(669, 396, 63, '2026-09-17 15:19:58'),
(670, 396, 64, '2026-09-17 07:19:58'),
(671, 396, 70, '2026-10-09 20:19:58'),
(672, 396, 71, '2026-09-02 18:19:58'),
(673, 396, 76, '2026-10-06 08:19:58'),
(674, 396, 77, '2026-10-02 16:19:58'),
(675, 396, 78, '2026-10-03 13:19:58'),
(676, 396, 81, '2026-09-15 12:19:58'),
(677, 396, 82, '2026-09-13 14:19:58'),
(678, 396, 83, '2026-09-25 08:19:58'),
(679, 396, 85, '2026-09-08 20:19:58'),
(680, 396, 86, '2026-10-06 01:19:58'),
(681, 396, 87, '2026-09-20 22:19:58'),
(682, 396, 91, '2026-09-19 07:19:58'),
(683, 396, 95, '2026-09-23 08:19:58'),
(684, 396, 97, '2026-09-17 15:19:58'),
(685, 397, 1, '2026-09-07 10:19:58'),
(686, 397, 5, '2026-10-10 15:19:58'),
(687, 397, 9, '2026-09-24 21:19:58'),
(688, 397, 12, '2026-09-08 00:19:58'),
(689, 397, 13, '2026-09-26 16:19:58'),
(690, 397, 35, '2026-09-15 08:19:58'),
(691, 397, 14, '2026-09-20 01:19:58'),
(692, 397, 36, '2026-10-05 20:19:58'),
(693, 397, 17, '2026-09-20 17:19:58'),
(694, 397, 44, '2026-09-10 20:19:58'),
(695, 397, 45, '2026-09-18 22:19:58'),
(696, 397, 20, '2026-09-29 03:19:58'),
(697, 397, 48, '2026-09-26 19:19:58'),
(698, 397, 49, '2026-09-05 12:19:58'),
(699, 397, 50, '2026-09-30 23:19:58'),
(700, 397, 56, '2026-10-04 17:19:58'),
(701, 397, 57, '2026-10-04 03:19:58'),
(702, 397, 62, '2026-09-17 11:19:58'),
(703, 397, 63, '2026-10-06 02:19:58'),
(704, 397, 70, '2026-09-29 17:19:58'),
(705, 397, 71, '2026-09-19 15:19:58'),
(706, 397, 76, '2026-09-18 03:19:58'),
(707, 397, 77, '2026-09-22 20:19:58'),
(708, 397, 78, '2026-09-12 12:19:58'),
(709, 397, 81, '2026-09-01 05:19:58'),
(710, 397, 82, '2026-09-22 05:19:58'),
(711, 397, 83, '2026-10-02 06:19:58'),
(712, 397, 85, '2026-09-28 06:19:58'),
(713, 397, 86, '2026-09-27 02:19:58'),
(714, 397, 87, '2026-09-20 19:19:58'),
(715, 397, 91, '2026-10-09 06:19:58'),
(716, 397, 93, '2026-09-13 04:19:58'),
(717, 397, 95, '2026-09-11 08:19:58'),
(718, 397, 97, '2026-09-12 16:19:58'),
(719, 397, 98, '2026-10-04 07:19:58'),
(720, 398, 1, '2026-09-10 15:19:58'),
(721, 398, 9, '2026-09-16 19:19:58'),
(722, 398, 12, '2026-09-10 16:19:58'),
(723, 398, 13, '2026-09-11 00:19:58'),
(724, 398, 17, '2026-10-08 12:19:58'),
(725, 398, 44, '2026-10-01 05:19:58'),
(726, 398, 45, '2026-09-29 16:19:58'),
(727, 398, 48, '2026-09-16 19:19:58'),
(728, 398, 49, '2026-09-29 13:19:58'),
(729, 398, 50, '2026-09-26 15:19:58'),
(730, 398, 56, '2026-09-24 21:19:58'),
(731, 398, 57, '2026-09-25 20:19:58'),
(732, 398, 62, '2026-09-11 03:19:58'),
(733, 398, 63, '2026-09-04 15:19:58'),
(734, 398, 64, '2026-09-08 17:19:58'),
(735, 398, 70, '2026-09-03 12:19:58'),
(736, 398, 71, '2026-09-27 20:19:58'),
(737, 398, 76, '2026-10-01 17:19:58'),
(738, 398, 77, '2026-10-02 17:19:58'),
(739, 398, 78, '2026-09-25 23:19:58'),
(740, 398, 81, '2026-08-31 09:19:58'),
(741, 398, 82, '2026-09-16 08:19:58'),
(742, 398, 83, '2026-08-31 17:19:58'),
(743, 398, 85, '2026-09-22 22:19:58'),
(744, 398, 86, '2026-09-24 00:19:58'),
(745, 398, 91, '2026-09-25 16:19:58'),
(746, 398, 93, '2026-09-12 17:19:58'),
(747, 398, 95, '2026-09-18 04:19:58'),
(748, 398, 97, '2026-09-24 18:19:58'),
(749, 399, 1, '2026-10-02 03:19:58'),
(750, 399, 5, '2026-09-18 16:19:58'),
(751, 399, 9, '2026-09-13 08:19:58'),
(752, 399, 13, '2026-09-09 09:19:58'),
(753, 399, 35, '2026-09-28 03:19:58'),
(754, 399, 14, '2026-10-07 05:19:58'),
(755, 399, 17, '2026-09-17 00:19:58'),
(756, 399, 44, '2026-09-15 05:19:58'),
(757, 399, 45, '2026-09-30 07:19:58'),
(758, 399, 20, '2026-09-23 13:19:58'),
(759, 399, 48, '2026-09-09 02:19:58'),
(760, 399, 49, '2026-09-24 02:19:58'),
(761, 399, 56, '2026-09-15 05:19:58'),
(762, 399, 57, '2026-10-10 07:19:58'),
(763, 399, 70, '2026-09-07 05:19:58'),
(764, 399, 76, '2026-10-06 16:19:58'),
(765, 399, 77, '2026-09-17 16:19:58'),
(766, 399, 81, '2026-09-26 01:19:58'),
(767, 399, 82, '2026-10-03 12:19:58'),
(768, 399, 85, '2026-09-19 13:19:58'),
(769, 399, 86, '2026-09-05 15:19:58'),
(770, 399, 87, '2026-09-07 22:19:58'),
(771, 399, 91, '2026-09-30 03:19:58'),
(772, 399, 93, '2026-09-26 12:19:58'),
(773, 399, 95, '2026-09-25 22:19:58'),
(774, 399, 97, '2026-09-25 05:19:58'),
(775, 399, 98, '2026-09-16 15:19:58'),
(776, 400, 1, '2026-10-05 22:19:58'),
(777, 400, 9, '2026-10-08 11:19:58'),
(778, 400, 12, '2026-09-07 23:19:58'),
(779, 400, 13, '2026-09-22 19:19:58'),
(780, 400, 17, '2026-09-07 09:19:58'),
(781, 400, 40, '2026-10-03 18:19:58'),
(782, 400, 44, '2026-09-19 21:19:58'),
(783, 400, 45, '2026-09-04 08:19:58'),
(784, 400, 48, '2026-09-17 08:19:58'),
(785, 400, 49, '2026-08-31 20:19:58'),
(786, 400, 50, '2026-09-24 18:19:58'),
(787, 400, 51, '2026-09-16 12:19:58'),
(788, 400, 56, '2026-09-18 21:19:58'),
(789, 400, 57, '2026-09-05 09:19:58'),
(790, 400, 62, '2026-09-04 10:19:58'),
(791, 400, 63, '2026-09-03 23:19:58'),
(792, 400, 64, '2026-09-15 17:19:58'),
(793, 400, 70, '2026-09-15 17:19:58'),
(794, 400, 71, '2026-09-12 16:19:58'),
(795, 400, 76, '2026-08-31 11:19:58'),
(796, 400, 77, '2026-09-25 23:19:58'),
(797, 400, 78, '2026-10-02 10:19:58'),
(798, 400, 81, '2026-09-06 03:19:58'),
(799, 400, 82, '2026-09-16 20:19:58'),
(800, 400, 83, '2026-10-04 18:19:58'),
(801, 400, 85, '2026-09-03 04:19:58'),
(802, 400, 86, '2026-09-21 23:19:58'),
(803, 400, 87, '2026-10-08 07:19:58'),
(804, 400, 91, '2026-09-08 13:19:58'),
(805, 400, 93, '2026-09-10 22:19:58'),
(806, 400, 95, '2026-09-07 08:19:58'),
(807, 400, 97, '2026-10-09 23:19:58'),
(808, 401, 1, '2026-09-19 20:19:58'),
(809, 401, 9, '2026-09-18 18:19:58'),
(810, 401, 13, '2026-09-26 08:19:58'),
(811, 401, 17, '2026-09-21 06:19:58'),
(812, 401, 44, '2026-09-08 17:19:58'),
(813, 401, 45, '2026-09-15 07:19:58'),
(814, 401, 20, '2026-09-07 22:19:58'),
(815, 401, 48, '2026-09-02 10:19:58'),
(816, 401, 49, '2026-09-13 23:19:58'),
(817, 401, 50, '2026-09-04 14:19:58'),
(818, 401, 56, '2026-10-10 16:19:58'),
(819, 401, 57, '2026-09-16 13:19:58'),
(820, 401, 62, '2026-09-28 17:19:58'),
(821, 401, 63, '2026-09-16 08:19:58'),
(822, 401, 70, '2026-09-22 06:19:58'),
(823, 401, 71, '2026-09-29 19:19:58'),
(824, 401, 76, '2026-09-14 02:19:58'),
(825, 401, 77, '2026-09-15 22:19:58'),
(826, 401, 78, '2026-09-12 06:19:58'),
(827, 401, 81, '2026-10-03 15:19:58'),
(828, 401, 82, '2026-09-12 07:19:58'),
(829, 401, 83, '2026-09-20 07:19:58'),
(830, 401, 85, '2026-09-01 14:19:58'),
(831, 401, 86, '2026-09-11 11:19:58'),
(832, 401, 87, '2026-09-26 09:19:58'),
(833, 401, 91, '2026-10-09 09:19:58'),
(834, 401, 93, '2026-09-26 04:19:58'),
(835, 401, 95, '2026-09-19 10:19:58'),
(836, 401, 97, '2026-09-16 05:19:58'),
(837, 402, 1, '2026-09-20 03:19:58'),
(838, 402, 5, '2026-10-10 08:19:58'),
(839, 402, 9, '2026-09-02 02:19:58'),
(840, 402, 12, '2026-10-07 14:19:58'),
(841, 402, 13, '2026-09-28 09:19:58'),
(842, 402, 35, '2026-10-06 06:19:58'),
(843, 402, 17, '2026-09-28 11:19:58'),
(844, 402, 40, '2026-09-20 14:19:58'),
(845, 402, 44, '2026-09-09 22:19:58'),
(846, 402, 45, '2026-08-31 19:19:58'),
(847, 402, 48, '2026-09-12 08:19:58'),
(848, 402, 49, '2026-09-12 22:19:58'),
(849, 402, 50, '2026-10-08 18:19:58'),
(850, 402, 56, '2026-10-01 03:19:58'),
(851, 402, 57, '2026-09-13 09:19:58'),
(852, 402, 62, '2026-09-06 14:19:58'),
(853, 402, 63, '2026-09-12 15:19:58'),
(854, 402, 70, '2026-10-03 02:19:58'),
(855, 402, 71, '2026-09-13 01:19:58'),
(856, 402, 76, '2026-09-20 08:19:58'),
(857, 402, 77, '2026-09-22 13:19:58'),
(858, 402, 78, '2026-08-31 14:19:58'),
(859, 402, 81, '2026-09-20 15:19:58'),
(860, 402, 82, '2026-09-17 20:19:58'),
(861, 402, 83, '2026-09-11 08:19:58'),
(862, 402, 85, '2026-10-04 22:19:58'),
(863, 402, 86, '2026-09-01 14:19:58'),
(864, 402, 87, '2026-09-24 17:19:58'),
(865, 402, 91, '2026-09-25 17:19:58'),
(866, 402, 95, '2026-09-22 19:19:58'),
(867, 402, 97, '2026-09-09 06:19:58'),
(868, 403, 1, '2026-09-24 03:19:58'),
(869, 403, 5, '2026-10-04 19:19:58'),
(870, 403, 9, '2026-09-01 04:19:58'),
(871, 403, 17, '2026-09-26 09:19:58'),
(872, 403, 44, '2026-09-03 08:19:58'),
(873, 403, 45, '2026-09-12 05:19:58'),
(874, 403, 48, '2026-09-01 12:19:58'),
(875, 403, 49, '2026-09-15 05:19:58'),
(876, 403, 56, '2026-09-09 04:19:58'),
(877, 403, 62, '2026-09-11 22:19:58'),
(878, 403, 63, '2026-10-05 20:19:58'),
(879, 403, 70, '2026-10-01 02:19:58'),
(880, 403, 76, '2026-09-09 12:19:58'),
(881, 403, 77, '2026-09-06 20:19:58'),
(882, 403, 81, '2026-09-04 04:19:58'),
(883, 403, 82, '2026-10-09 11:19:58'),
(884, 403, 85, '2026-09-05 01:19:58'),
(885, 403, 86, '2026-09-14 16:19:58'),
(886, 403, 93, '2026-10-01 02:19:58'),
(887, 403, 97, '2026-10-05 21:19:58'),
(888, 404, 1, '2026-08-31 22:19:58'),
(889, 404, 9, '2026-09-18 23:19:58'),
(890, 404, 12, '2026-09-27 06:19:58'),
(891, 404, 13, '2026-09-10 12:19:58'),
(892, 404, 35, '2026-09-08 20:19:58'),
(893, 404, 14, '2026-09-27 08:19:58'),
(894, 404, 17, '2026-09-09 07:19:58'),
(895, 404, 44, '2026-09-30 06:19:58'),
(896, 404, 45, '2026-09-26 18:19:58'),
(897, 404, 48, '2026-09-02 06:19:58'),
(898, 404, 49, '2026-09-15 20:19:58'),
(899, 404, 50, '2026-09-20 13:19:58'),
(900, 404, 56, '2026-09-19 05:19:58'),
(901, 404, 57, '2026-09-28 01:19:58'),
(902, 404, 62, '2026-10-07 05:19:58'),
(903, 404, 63, '2026-09-27 17:19:58'),
(904, 404, 64, '2026-09-01 04:19:58'),
(905, 404, 70, '2026-09-24 17:19:58'),
(906, 404, 71, '2026-10-04 07:19:58'),
(907, 404, 76, '2026-09-05 14:19:58'),
(908, 404, 77, '2026-09-09 21:19:58'),
(909, 404, 78, '2026-09-08 01:19:58'),
(910, 404, 81, '2026-09-01 15:19:58'),
(911, 404, 82, '2026-10-04 09:19:58'),
(912, 404, 83, '2026-10-05 16:19:58'),
(913, 404, 85, '2026-10-03 20:19:58'),
(914, 404, 86, '2026-10-03 15:19:58'),
(915, 404, 91, '2026-09-30 16:19:58'),
(916, 404, 93, '2026-10-04 05:19:58'),
(917, 404, 95, '2026-09-09 22:19:58'),
(918, 404, 97, '2026-09-15 12:19:58'),
(919, 314, 1, '2026-10-06 07:19:58'),
(920, 314, 21, '2026-09-10 12:19:58'),
(921, 314, 2, '2026-09-11 18:19:58'),
(922, 314, 5, '2026-09-25 03:19:58'),
(923, 314, 24, '2026-09-17 10:19:58'),
(924, 314, 9, '2026-09-22 03:19:58'),
(925, 314, 13, '2026-10-06 14:19:58'),
(926, 314, 35, '2026-09-14 22:19:58'),
(927, 314, 14, '2026-09-12 03:19:58'),
(928, 314, 44, '2026-09-04 00:19:58'),
(929, 314, 45, '2026-10-05 17:19:58'),
(930, 314, 20, '2026-09-13 22:19:58'),
(931, 314, 46, '2026-09-23 05:19:58'),
(932, 314, 48, '2026-09-15 21:19:58'),
(933, 314, 49, '2026-09-02 12:19:58'),
(934, 314, 56, '2026-09-20 23:19:59'),
(935, 314, 57, '2026-09-25 03:19:59'),
(936, 314, 62, '2026-09-24 08:19:59'),
(937, 314, 63, '2026-10-01 02:19:59'),
(938, 314, 64, '2026-10-08 23:19:59'),
(939, 314, 70, '2026-09-24 03:19:59'),
(940, 314, 76, '2026-09-05 20:19:59'),
(941, 314, 81, '2026-10-08 18:19:59'),
(942, 314, 85, '2026-09-23 01:19:59'),
(943, 314, 86, '2026-10-08 15:19:59'),
(944, 314, 87, '2026-09-14 17:19:59'),
(945, 314, 91, '2026-10-09 12:19:59'),
(946, 314, 93, '2026-09-23 11:19:59'),
(947, 314, 95, '2026-09-27 09:19:59');

-- --------------------------------------------------------

--
-- Table structure for table `user_devices`
--

CREATE TABLE `user_devices` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `device_uid` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `platform` varchar(16) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `manufacturer` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `model` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `os_version` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sdk_int` smallint UNSIGNED DEFAULT NULL,
  `is_physical` tinyint(1) DEFAULT NULL,
  `screen` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `app_version` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `build_number` varchar(16) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `locale` varchar(16) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `timezone` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `utc_offset` smallint DEFAULT NULL,
  `country` varchar(2) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `meta` json DEFAULT NULL,
  `first_seen_at` timestamp NULL DEFAULT NULL,
  `last_seen_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `user_devices`
--

INSERT INTO `user_devices` (`id`, `user_id`, `device_uid`, `platform`, `manufacturer`, `model`, `os_version`, `sdk_int`, `is_physical`, `screen`, `app_version`, `build_number`, `locale`, `timezone`, `utc_offset`, `country`, `meta`, `first_seen_at`, `last_seen_at`, `created_at`, `updated_at`) VALUES
(1, 314, '0d719723e63bcc0e6d1cd4671a5c7ad0', 'android', 'samsung', 'SM-A165F', '16', 36, 1, '384x832', '1.21.0', '121', 'en-GB', 'EAT', 180, NULL, '{\"app\": {\"name\": \"ilays_flutter\", \"theme\": \"system\", \"package\": \"com.kulmis.ilays\", \"installer\": \"com.android.shell\", \"build_mode\": \"debug\", \"cache_entries\": 33, \"push_permission\": \"authorized\", \"push_enabled_in_app\": true}, \"device\": {\"abis\": [\"arm64-v8a\", \"armeabi-v7a\", \"armeabi\"], \"board\": \"a16\", \"brand\": \"samsung\", \"device\": \"a16\", \"abis_64\": [\"arm64-v8a\"], \"low_ram\": false, \"os_base\": \"samsung/a16nsxx/a16:16/BP4A.251205.006/A165FXXU9DZE7:user/release-keys\", \"product\": \"a16nsxx\", \"build_id\": \"BP4A.251205.006\", \"hardware\": \"mt6789\", \"bootloader\": \"A165FXXSBDZH6\", \"build_tags\": \"release-keys\", \"build_type\": \"user\", \"fingerprint\": \"samsung/a16nsxx/a16:16/BP4A.251205.006/A165FXXSBDZH6:user/release-keys\", \"os_codename\": \"REL\", \"preview_sdk\": 0, \"build_display\": \"BP4A.251205.006.A165FXXSBDZH6\", \"os_incremental\": \"A165FXXSBDZH6\", \"security_patch\": \"2026-08-05\"}, \"region\": {\"locales\": [\"en-GB\"], \"uses_24h\": true, \"local_time\": \"2026-10-07T08:53:27.301975\", \"system_locale\": \"en_GB\"}, \"display\": {\"safe_top\": 100, \"brightness\": \"dark\", \"text_scale\": 1, \"pixel_ratio\": 2.81, \"safe_bottom\": 135, \"refresh_rate\": 90, \"physical_width\": 1080, \"physical_height\": 2340}, \"runtime\": {\"dart\": \"3.13.2\", \"os_full\": \"BP4A.251205.006.A165FXXSBDZH6\", \"cpu_cores\": 8, \"memory_mb\": 555, \"memory_peak_mb\": 702}, \"accessibility\": {\"bold_text\": false, \"high_contrast\": false, \"invert_colors\": false, \"reduce_motion\": false, \"screen_reader\": false, \"disable_animations\": false}}', '2026-10-06 07:59:50', '2026-10-07 02:53:28', '2026-10-06 07:59:50', '2026-10-07 02:53:28'),
(2, 314, 'ddab86ae8221d4e55b9ff03e63361e38', 'android', 'samsung', 'SM-A165F', '16', 36, 1, '384x832', '1.21.0', '121', 'en-GB', 'EAT', 180, NULL, '{\"app\": {\"name\": \"ilays_flutter\", \"theme\": \"system\", \"package\": \"com.kulmis.ilays\", \"installer\": \"com.android.shell\", \"build_mode\": \"debug\", \"cache_entries\": 2, \"push_permission\": \"notDetermined\", \"push_enabled_in_app\": true}, \"device\": {\"abis\": [\"arm64-v8a\", \"armeabi-v7a\", \"armeabi\"], \"board\": \"a16\", \"brand\": \"samsung\", \"device\": \"a16\", \"abis_64\": [\"arm64-v8a\"], \"low_ram\": false, \"os_base\": \"samsung/a16nsxx/a16:16/BP4A.251205.006/A165FXXU9DZE7:user/release-keys\", \"product\": \"a16nsxx\", \"build_id\": \"BP4A.251205.006\", \"hardware\": \"mt6789\", \"bootloader\": \"A165FXXSBDZH6\", \"build_tags\": \"release-keys\", \"build_type\": \"user\", \"fingerprint\": \"samsung/a16nsxx/a16:16/BP4A.251205.006/A165FXXSBDZH6:user/release-keys\", \"os_codename\": \"REL\", \"preview_sdk\": 0, \"build_display\": \"BP4A.251205.006.A165FXXSBDZH6\", \"os_incremental\": \"A165FXXSBDZH6\", \"security_patch\": \"2026-08-05\"}, \"region\": {\"locales\": [\"en-GB\"], \"uses_24h\": true, \"local_time\": \"2026-10-07T09:39:50.806366\", \"system_locale\": \"en_GB\"}, \"display\": {\"safe_top\": 100, \"brightness\": \"dark\", \"text_scale\": 1, \"pixel_ratio\": 2.81, \"safe_bottom\": 135, \"refresh_rate\": 90, \"physical_width\": 1080, \"physical_height\": 2340}, \"runtime\": {\"dart\": \"3.13.2\", \"os_full\": \"BP4A.251205.006.A165FXXSBDZH6\", \"cpu_cores\": 8, \"memory_mb\": 307, \"memory_peak_mb\": 543}, \"accessibility\": {\"bold_text\": false, \"high_contrast\": false, \"invert_colors\": false, \"reduce_motion\": false, \"screen_reader\": false, \"disable_animations\": false}}', '2026-10-07 03:39:51', '2026-10-07 03:39:51', '2026-10-07 03:39:51', '2026-10-07 03:39:51'),
(3, 243, '9d3a594c7a4ddcd68137b653a4df73c5', 'android', 'samsung', 'SM-S948B', '17', 37, 1, '384x832', '1.21.0', '121', 'en-GB', 'EAT', 180, NULL, '{\"app\": {\"name\": \"ilays_flutter\", \"theme\": \"system\", \"package\": \"com.kulmis.ilays\", \"installer\": \"com.android.shell\", \"build_mode\": \"debug\", \"cache_entries\": 2, \"push_permission\": \"authorized\", \"push_enabled_in_app\": true}, \"device\": {\"abis\": [\"arm64-v8a\"], \"board\": \"canoe\", \"brand\": \"samsung\", \"device\": \"m3q\", \"abis_64\": [\"arm64-v8a\"], \"low_ram\": false, \"os_base\": \"samsung/m3qxxx/m3q:17/CP2A.260605.016/S948BXXU4BZI6_OXM4BZI6:user/release-keys\", \"product\": \"m3qxxx\", \"build_id\": \"CP2A.260605.016\", \"hardware\": \"qcom\", \"bootloader\": \"S948BXXS4BZIG\", \"build_tags\": \"release-keys\", \"build_type\": \"user\", \"fingerprint\": \"samsung/m3qxxx/m3q:17/CP2A.260605.016/S948BXXS4BZIG_OXM4BZIG:user/release-keys\", \"os_codename\": \"REL\", \"preview_sdk\": 0, \"build_display\": \"CP2A.260605.016.S948BXXS4BZIG\", \"os_incremental\": \"S948BXXS4BZIG\", \"security_patch\": \"2026-10-05\"}, \"region\": {\"locales\": [\"en-GB\", \"en-US\"], \"uses_24h\": false, \"local_time\": \"2026-10-07T13:02:10.895218\", \"system_locale\": \"en_GB\"}, \"display\": {\"safe_top\": 149, \"brightness\": \"dark\", \"text_scale\": 1.08, \"pixel_ratio\": 3.75, \"safe_bottom\": 56, \"refresh_rate\": 120, \"physical_width\": 1440, \"physical_height\": 3120}, \"runtime\": {\"dart\": \"3.13.2\", \"os_full\": \"CP2A.260605.016.S948BXXS4BZIG\", \"cpu_cores\": 8, \"memory_mb\": 429, \"memory_peak_mb\": 486}, \"accessibility\": {\"bold_text\": false, \"high_contrast\": false, \"invert_colors\": false, \"reduce_motion\": false, \"screen_reader\": false, \"disable_animations\": false}}', '2026-10-07 07:02:11', '2026-10-07 07:02:11', '2026-10-07 07:02:11', '2026-10-07 07:02:11'),
(4, 314, '7c0c7cd165117e523288b6e6f0a3fea2', 'android', 'samsung', 'SM-A165F', '16', 36, 1, '384x832', '1.72.0', '172', 'en-GB', 'EAT', 180, NULL, '{\"app\": {\"name\": \"QalinUp\", \"theme\": \"system\", \"package\": \"com.kulmis.ilays\", \"installer\": \"com.android.shell\", \"build_mode\": \"debug\", \"cache_entries\": 2, \"push_permission\": \"authorized\", \"push_enabled_in_app\": true}, \"device\": {\"abis\": [\"arm64-v8a\", \"armeabi-v7a\", \"armeabi\"], \"board\": \"a16\", \"brand\": \"samsung\", \"device\": \"a16\", \"abis_64\": [\"arm64-v8a\"], \"low_ram\": false, \"os_base\": \"samsung/a16nsxx/a16:16/BP4A.251205.006/A165FXXU9DZE7:user/release-keys\", \"product\": \"a16nsxx\", \"build_id\": \"BP4A.251205.006\", \"hardware\": \"mt6789\", \"bootloader\": \"A165FXXSBDZH6\", \"build_tags\": \"release-keys\", \"build_type\": \"user\", \"fingerprint\": \"samsung/a16nsxx/a16:16/BP4A.251205.006/A165FXXSBDZH6:user/release-keys\", \"os_codename\": \"REL\", \"preview_sdk\": 0, \"build_display\": \"BP4A.251205.006.A165FXXSBDZH6\", \"os_incremental\": \"A165FXXSBDZH6\", \"security_patch\": \"2026-08-05\"}, \"region\": {\"locales\": [\"en-GB\"], \"uses_24h\": true, \"local_time\": \"2026-10-10T07:58:39.284884\", \"system_locale\": \"en_GB\"}, \"display\": {\"safe_top\": 100, \"brightness\": \"dark\", \"text_scale\": 1, \"pixel_ratio\": 2.81, \"safe_bottom\": 135, \"refresh_rate\": 90, \"physical_width\": 1080, \"physical_height\": 2340}, \"runtime\": {\"dart\": \"3.13.2\", \"os_full\": \"BP4A.251205.006.A165FXXSBDZH6\", \"cpu_cores\": 8, \"memory_mb\": 515, \"memory_peak_mb\": 633}, \"accessibility\": {\"bold_text\": false, \"high_contrast\": false, \"invert_colors\": false, \"reduce_motion\": false, \"screen_reader\": false, \"disable_animations\": false}}', '2026-10-10 01:58:44', '2026-10-10 01:58:44', '2026-10-10 01:58:44', '2026-10-10 01:58:44'),
(5, 314, '675e5a0057824c2ea8f96baa09cd883d', 'android', 'samsung', 'SM-A165F', '16', 36, 1, '384x832', '1.72.0', '172', 'en-GB', 'EAT', 180, NULL, '{\"app\": {\"name\": \"QalinUp\", \"theme\": \"system\", \"package\": \"com.kulmis.ilays\", \"installer\": \"com.android.shell\", \"build_mode\": \"release\", \"cache_entries\": 9, \"push_permission\": \"authorized\", \"push_enabled_in_app\": true}, \"device\": {\"abis\": [\"arm64-v8a\", \"armeabi-v7a\", \"armeabi\"], \"board\": \"a16\", \"brand\": \"samsung\", \"device\": \"a16\", \"abis_64\": [\"arm64-v8a\"], \"low_ram\": false, \"os_base\": \"samsung/a16nsxx/a16:16/BP4A.251205.006/A165FXXU9DZE7:user/release-keys\", \"product\": \"a16nsxx\", \"build_id\": \"BP4A.251205.006\", \"hardware\": \"mt6789\", \"bootloader\": \"A165FXXSBDZH6\", \"build_tags\": \"release-keys\", \"build_type\": \"user\", \"fingerprint\": \"samsung/a16nsxx/a16:16/BP4A.251205.006/A165FXXSBDZH6:user/release-keys\", \"os_codename\": \"REL\", \"preview_sdk\": 0, \"build_display\": \"BP4A.251205.006.A165FXXSBDZH6\", \"os_incremental\": \"A165FXXSBDZH6\", \"security_patch\": \"2026-08-05\"}, \"region\": {\"locales\": [\"en-GB\"], \"uses_24h\": true, \"local_time\": \"2026-10-10T08:23:14.707833\", \"system_locale\": \"en_GB\"}, \"display\": {\"safe_top\": 100, \"brightness\": \"dark\", \"text_scale\": 1, \"pixel_ratio\": 2.81, \"safe_bottom\": 135, \"refresh_rate\": 90, \"physical_width\": 1080, \"physical_height\": 2340}, \"runtime\": {\"dart\": \"3.13.2\", \"os_full\": \"BP4A.251205.006.A165FXXSBDZH6\", \"cpu_cores\": 8, \"memory_mb\": 251, \"memory_peak_mb\": 253}, \"accessibility\": {\"bold_text\": false, \"high_contrast\": false, \"invert_colors\": false, \"reduce_motion\": false, \"screen_reader\": false, \"disable_animations\": false}}', '2026-10-10 02:23:07', '2026-10-10 02:23:18', '2026-10-10 02:23:07', '2026-10-10 02:23:18'),
(6, 375, 'demo-JnhxxUEjBpcUwcTW', 'android', 'samsung', 'SM-A145F', '14', 34, 1, '1080x2408', '2.39.0', '239', 'en_US', 'Africa/Mogadishu', 180, 'SO', '{\"push\": \"denied\"}', '2026-08-12 17:17:02', '2026-10-07 05:17:02', '2026-08-12 17:17:02', '2026-10-07 05:17:02'),
(7, 376, 'demo-PBAk7sSt2vFMMms1', 'android', 'TECNO', 'TECNO KI5k', '13', 33, 1, '720x1612', '2.40.0', '240', 'so_SO', 'Africa/Mogadishu', 180, 'SO', '{\"push\": \"granted\"}', '2026-07-07 17:17:02', '2026-10-09 23:17:02', '2026-07-07 17:17:02', '2026-10-09 23:17:02'),
(8, 377, 'demo-zrqiR1CYK5FT8qGM', 'android', 'Infinix', 'Infinix X6831', '13', 33, 1, '1080x2460', '2.40.0', '240', 'so_SO', 'Africa/Mogadishu', 180, 'SO', '{\"push\": \"granted\"}', '2026-08-08 17:17:02', '2026-10-06 17:17:02', '2026-08-08 17:17:02', '2026-10-06 17:17:02'),
(9, 378, 'demo-61OuPdLmkV3Q4tYc', 'android', 'itel', 'itel A665L', '12', 31, 1, '720x1612', '2.40.0', '240', 'en_US', 'Africa/Mogadishu', 180, 'SO', '{\"push\": \"granted\"}', '2026-08-31 17:17:03', '2026-10-08 21:17:03', '2026-08-31 17:17:03', '2026-10-08 21:17:03'),
(10, 379, 'demo-exJctI8jczQwda5r', 'android', 'Xiaomi', 'Redmi Note 12', '14', 34, 1, '1080x2400', '2.40.0', '240', 'so_SO', 'Africa/Mogadishu', 180, 'KE', '{\"push\": \"denied\"}', '2026-07-18 17:17:03', '2026-10-09 07:17:03', '2026-07-18 17:17:03', '2026-10-09 07:17:03'),
(11, 380, 'demo-DZmeGtctCd1rl8Xr', 'android', 'OPPO', 'CPH2591', '14', 34, 1, '720x1604', '2.39.0', '239', 'so_SO', 'Africa/Mogadishu', 180, 'ET', '{\"push\": \"granted\"}', '2026-07-14 17:17:03', '2026-09-21 17:17:03', '2026-07-14 17:17:03', '2026-09-21 17:17:03'),
(12, 381, 'demo-Ug7MMAcSY2sBxKmY', 'android', 'samsung', 'SM-A145F', '14', 34, 1, '1080x2408', '2.40.0', '240', 'en_US', 'Africa/Mogadishu', 180, 'DJ', '{\"push\": \"granted\"}', '2026-06-23 17:17:03', '2026-10-10 03:17:03', '2026-06-23 17:17:03', '2026-10-10 03:17:03'),
(13, 382, 'demo-ydIPk11gMisj3DXl', 'android', 'TECNO', 'TECNO KI5k', '13', 33, 1, '720x1612', '2.40.0', '240', 'so_SO', 'Africa/Mogadishu', 180, 'SO', '{\"push\": \"granted\"}', '2026-07-14 17:17:04', '2026-10-10 06:17:04', '2026-07-14 17:17:04', '2026-10-10 06:17:04'),
(14, 383, 'demo-7HDfQjqqJxCesiAE', 'android', 'Infinix', 'Infinix X6831', '13', 33, 1, '1080x2460', '2.40.0', '240', 'so_SO', 'Africa/Mogadishu', 180, 'SO', '{\"push\": \"denied\"}', '2026-08-25 17:17:04', '2026-10-10 16:17:04', '2026-08-25 17:17:04', '2026-10-10 16:17:04'),
(15, 384, 'demo-eM5t6gBKLOgMF5SH', 'android', 'itel', 'itel A665L', '12', 31, 1, '720x1612', '2.40.0', '240', 'en_US', 'Africa/Mogadishu', 180, 'SO', '{\"push\": \"granted\"}', '2026-07-27 17:17:04', '2026-10-08 03:17:04', '2026-07-27 17:17:04', '2026-10-08 03:17:04'),
(16, 385, 'demo-AUr1bCZap3FGY4go', 'android', 'Xiaomi', 'Redmi Note 12', '14', 34, 1, '1080x2400', '2.39.0', '239', 'so_SO', 'Africa/Mogadishu', 180, 'SO', '{\"push\": \"granted\"}', '2026-06-23 17:17:04', '2026-10-06 21:17:04', '2026-06-23 17:17:04', '2026-10-06 21:17:04'),
(17, 386, 'demo-iZy98XKCdpxUqOiw', 'android', 'OPPO', 'CPH2591', '14', 34, 1, '720x1604', '2.40.0', '240', 'so_SO', 'Africa/Mogadishu', 180, 'KE', '{\"push\": \"granted\"}', '2026-07-05 17:17:05', '2026-09-05 17:17:05', '2026-07-05 17:17:05', '2026-09-05 17:17:05'),
(18, 387, 'demo-xxc84XsvyRTzW9it', 'android', 'samsung', 'SM-A145F', '14', 34, 1, '1080x2408', '2.40.0', '240', 'en_US', 'Africa/Mogadishu', 180, 'ET', '{\"push\": \"denied\"}', '2026-07-31 17:17:05', '2026-10-10 07:17:05', '2026-07-31 17:17:05', '2026-10-10 07:17:05'),
(19, 388, 'demo-u9HZK67g2aqLWRZW', 'android', 'TECNO', 'TECNO KI5k', '13', 33, 1, '720x1612', '2.40.0', '240', 'so_SO', 'Africa/Mogadishu', 180, 'DJ', '{\"push\": \"granted\"}', '2026-06-25 17:17:05', '2026-10-06 17:17:05', '2026-06-25 17:17:05', '2026-10-06 17:17:05'),
(20, 389, 'demo-m7QlbiFcs1EK9PWK', 'android', 'Infinix', 'Infinix X6831', '13', 33, 1, '1080x2460', '2.40.0', '240', 'so_SO', 'Africa/Mogadishu', 180, 'SO', '{\"push\": \"granted\"}', '2026-08-25 17:17:05', '2026-10-07 18:17:05', '2026-08-25 17:17:05', '2026-10-07 18:17:05'),
(21, 390, 'demo-U4h7jyWmvpqhr5vf', 'android', 'itel', 'itel A665L', '12', 31, 1, '720x1612', '2.39.0', '239', 'en_US', 'Africa/Mogadishu', 180, 'SO', '{\"push\": \"granted\"}', '2026-07-14 17:17:05', '2026-10-09 07:17:05', '2026-07-14 17:17:05', '2026-10-09 07:17:05'),
(22, 391, 'demo-LepiWkzTb4APcE6W', 'android', 'Xiaomi', 'Redmi Note 12', '14', 34, 1, '1080x2400', '2.40.0', '240', 'so_SO', 'Africa/Mogadishu', 180, 'SO', '{\"push\": \"denied\"}', '2026-07-26 17:17:06', '2026-10-08 14:17:06', '2026-07-26 17:17:06', '2026-10-08 14:17:06'),
(23, 392, 'demo-8tcIjjfTt0eMHCEi', 'android', 'OPPO', 'CPH2591', '14', 34, 1, '720x1604', '2.40.0', '240', 'so_SO', 'Africa/Mogadishu', 180, 'SO', '{\"push\": \"granted\"}', '2026-08-05 17:17:06', '2026-09-09 17:17:06', '2026-08-05 17:17:06', '2026-09-09 17:17:06'),
(24, 393, 'demo-CzUJJjdwgHn8UZA1', 'android', 'samsung', 'SM-A145F', '14', 34, 1, '1080x2408', '2.40.0', '240', 'en_US', 'Africa/Mogadishu', 180, 'KE', '{\"push\": \"granted\"}', '2026-08-26 17:17:06', '2026-10-09 05:17:06', '2026-08-26 17:17:06', '2026-10-09 05:17:06'),
(25, 394, 'demo-FDQOuK5SU3rXBFUl', 'android', 'TECNO', 'TECNO KI5k', '13', 33, 1, '720x1612', '2.40.0', '240', 'so_SO', 'Africa/Mogadishu', 180, 'ET', '{\"push\": \"granted\"}', '2026-08-01 17:17:06', '2026-10-08 01:17:06', '2026-08-01 17:17:06', '2026-10-08 01:17:06'),
(26, 395, 'demo-C5lV6VZzVEACgoN7', 'android', 'Infinix', 'Infinix X6831', '13', 33, 1, '1080x2460', '2.39.0', '239', 'so_SO', 'Africa/Mogadishu', 180, 'DJ', '{\"push\": \"denied\"}', '2026-06-20 17:17:07', '2026-10-07 01:17:07', '2026-06-20 17:17:07', '2026-10-07 01:17:07'),
(27, 396, 'demo-1REat6zKIbYJte8u', 'android', 'itel', 'itel A665L', '12', 31, 1, '720x1612', '2.40.0', '240', 'en_US', 'Africa/Mogadishu', 180, 'SO', '{\"push\": \"granted\"}', '2026-08-03 17:17:07', '2026-10-08 00:17:07', '2026-08-03 17:17:07', '2026-10-08 00:17:07'),
(28, 397, 'demo-mGoGwvtMRLVi9FUd', 'android', 'Xiaomi', 'Redmi Note 12', '14', 34, 1, '1080x2400', '2.40.0', '240', 'so_SO', 'Africa/Mogadishu', 180, 'SO', '{\"push\": \"granted\"}', '2026-06-15 17:17:07', '2026-10-09 07:17:07', '2026-06-15 17:17:07', '2026-10-09 07:17:07'),
(29, 398, 'demo-AknAui0wA9Jop4O6', 'android', 'OPPO', 'CPH2591', '14', 34, 1, '720x1604', '2.40.0', '240', 'so_SO', 'Africa/Mogadishu', 180, 'SO', '{\"push\": \"granted\"}', '2026-07-17 17:17:07', '2026-10-02 17:17:07', '2026-07-17 17:17:07', '2026-10-02 17:17:07'),
(30, 399, 'demo-Or0kCoujHPlBCr1K', 'android', 'samsung', 'SM-A145F', '14', 34, 1, '1080x2408', '2.40.0', '240', 'en_US', 'Africa/Mogadishu', 180, 'SO', '{\"push\": \"denied\"}', '2026-06-27 17:17:08', '2026-10-09 00:17:08', '2026-06-27 17:17:08', '2026-10-09 00:17:08'),
(31, 400, 'demo-6QIFg28KTfAke3ay', 'android', 'TECNO', 'TECNO KI5k', '13', 33, 1, '720x1612', '2.39.0', '239', 'so_SO', 'Africa/Mogadishu', 180, 'KE', '{\"push\": \"granted\"}', '2026-08-25 17:17:08', '2026-10-09 12:17:08', '2026-08-25 17:17:08', '2026-10-09 12:17:08'),
(32, 401, 'demo-7ocZpHlu18VQpcRu', 'android', 'Infinix', 'Infinix X6831', '13', 33, 1, '1080x2460', '2.40.0', '240', 'so_SO', 'Africa/Mogadishu', 180, 'ET', '{\"push\": \"granted\"}', '2026-07-04 17:17:08', '2026-10-09 03:17:08', '2026-07-04 17:17:08', '2026-10-09 03:17:08'),
(33, 402, 'demo-NWate1JG5yiEZaZX', 'android', 'itel', 'itel A665L', '12', 31, 1, '720x1612', '2.40.0', '240', 'en_US', 'Africa/Mogadishu', 180, 'DJ', '{\"push\": \"granted\"}', '2026-07-25 17:17:08', '2026-10-08 13:17:08', '2026-07-25 17:17:08', '2026-10-08 13:17:08'),
(34, 403, 'demo-pOtQurIv7Tf6rxYW', 'android', 'Xiaomi', 'Redmi Note 12', '14', 34, 1, '1080x2400', '2.40.0', '240', 'so_SO', 'Africa/Mogadishu', 180, 'SO', '{\"push\": \"denied\"}', '2026-07-12 17:17:09', '2026-10-07 01:17:09', '2026-07-12 17:17:09', '2026-10-07 01:17:09'),
(35, 404, 'demo-lPveAxtjMRym2R80', 'android', 'OPPO', 'CPH2591', '14', 34, 1, '720x1604', '2.40.0', '240', 'so_SO', 'Africa/Mogadishu', 180, 'SO', '{\"push\": \"granted\"}', '2026-08-05 17:17:09', '2026-09-13 17:17:09', '2026-08-05 17:17:09', '2026-09-13 17:17:09');

-- --------------------------------------------------------

--
-- Table structure for table `user_notifications`
--

CREATE TABLE `user_notifications` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `actor_id` bigint UNSIGNED DEFAULT NULL,
  `type` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(120) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `body` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `data` json DEFAULT NULL,
  `post_id` bigint UNSIGNED DEFAULT NULL,
  `achievement_id` bigint UNSIGNED DEFAULT NULL,
  `read_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `user_notifications`
--

INSERT INTO `user_notifications` (`id`, `user_id`, `actor_id`, `type`, `title`, `body`, `data`, `post_id`, `achievement_id`, `read_at`, `created_at`, `updated_at`) VALUES
(1, 378, 401, 'post_like', NULL, NULL, NULL, 1, NULL, '2026-09-01 15:40:38', '2026-09-01 14:40:38', '2026-09-01 14:40:38'),
(2, 378, 398, 'post_like', NULL, NULL, NULL, 1, NULL, '2026-08-31 23:45:38', '2026-08-31 22:45:38', '2026-08-31 22:45:38'),
(3, 378, 376, 'post_like', NULL, NULL, NULL, 1, NULL, '2026-09-02 08:27:38', '2026-09-02 07:27:38', '2026-09-02 07:27:38'),
(4, 378, 375, 'post_like', NULL, NULL, NULL, 1, NULL, '2026-09-02 15:13:38', '2026-09-02 14:13:38', '2026-09-02 14:13:38'),
(5, 378, 383, 'post_like', NULL, NULL, NULL, 1, NULL, '2026-09-01 01:31:38', '2026-09-01 00:31:38', '2026-09-01 00:31:38'),
(6, 378, 391, 'post_like', NULL, NULL, NULL, 1, NULL, '2026-08-31 20:34:38', '2026-08-31 19:34:38', '2026-08-31 19:34:38'),
(7, 378, 392, 'post_like', NULL, NULL, NULL, 1, NULL, '2026-09-02 05:01:38', '2026-09-02 04:01:38', '2026-09-02 04:01:38'),
(8, 385, 404, 'post_like', NULL, NULL, NULL, 2, NULL, '2026-08-28 04:10:40', '2026-08-28 03:10:40', '2026-08-28 03:10:40'),
(9, 385, 388, 'post_like', NULL, NULL, NULL, 2, NULL, '2026-08-29 04:12:40', '2026-08-29 03:12:40', '2026-08-29 03:12:40'),
(10, 385, 381, 'post_like', NULL, NULL, NULL, 2, NULL, '2026-08-28 16:49:40', '2026-08-28 15:49:40', '2026-08-28 15:49:40'),
(11, 385, 402, 'post_like', NULL, NULL, NULL, 2, NULL, '2026-08-28 09:17:40', '2026-08-28 08:17:40', '2026-08-28 08:17:40'),
(12, 385, 389, 'post_like', NULL, NULL, NULL, 2, NULL, '2026-08-28 21:05:40', '2026-08-28 20:05:40', '2026-08-28 20:05:40'),
(13, 385, 390, 'post_like', NULL, NULL, NULL, 2, NULL, '2026-08-28 20:27:40', '2026-08-28 19:27:40', '2026-08-28 19:27:40'),
(14, 392, 377, 'post_like', NULL, NULL, NULL, 3, NULL, '2026-09-12 07:23:40', '2026-09-12 06:23:40', '2026-09-12 06:23:40'),
(15, 392, 400, 'post_like', NULL, NULL, NULL, 3, NULL, '2026-09-11 03:53:40', '2026-09-11 02:53:40', '2026-09-11 02:53:40'),
(16, 399, 393, 'post_like', NULL, NULL, NULL, 4, NULL, '2026-09-27 18:57:41', '2026-09-27 17:57:41', '2026-09-27 17:57:41'),
(17, 399, 375, 'post_like', NULL, NULL, NULL, 4, NULL, '2026-09-27 23:04:41', '2026-09-27 22:04:41', '2026-09-27 22:04:41'),
(18, 399, 402, 'post_like', NULL, NULL, NULL, 4, NULL, '2026-09-26 12:02:41', '2026-09-26 11:02:41', '2026-09-26 11:02:41'),
(19, 399, 397, 'post_like', NULL, NULL, NULL, 4, NULL, '2026-09-27 01:00:41', '2026-09-27 00:00:41', '2026-09-27 00:00:41'),
(20, 376, 390, 'post_like', NULL, NULL, NULL, 5, NULL, '2026-09-12 03:10:41', '2026-09-12 02:10:41', '2026-09-12 02:10:41'),
(21, 383, 388, 'post_like', NULL, NULL, NULL, 6, NULL, '2026-08-29 13:42:44', '2026-08-29 12:42:44', '2026-08-29 12:42:44'),
(22, 383, 382, 'post_like', NULL, NULL, NULL, 6, NULL, '2026-08-28 18:13:44', '2026-08-28 17:13:44', '2026-08-28 17:13:44'),
(23, 383, 385, 'post_like', NULL, NULL, NULL, 6, NULL, '2026-08-29 13:23:44', '2026-08-29 12:23:44', '2026-08-29 12:23:44'),
(24, 383, 381, 'post_like', NULL, NULL, NULL, 6, NULL, '2026-08-27 21:01:44', '2026-08-27 20:01:44', '2026-08-27 20:01:44'),
(25, 383, 395, 'post_like', NULL, NULL, NULL, 6, NULL, '2026-08-28 22:38:44', '2026-08-28 21:38:44', '2026-08-28 21:38:44'),
(26, 383, 401, 'post_like', NULL, NULL, NULL, 6, NULL, '2026-08-28 04:00:44', '2026-08-28 03:00:44', '2026-08-28 03:00:44'),
(27, 383, 403, 'post_like', NULL, NULL, NULL, 6, NULL, '2026-08-27 23:53:44', '2026-08-27 22:53:44', '2026-08-27 22:53:44'),
(28, 397, 387, 'post_like', NULL, NULL, NULL, 8, NULL, '2026-10-06 02:41:46', '2026-10-06 01:41:46', '2026-10-06 01:41:46'),
(29, 397, 383, 'post_like', NULL, NULL, NULL, 8, NULL, '2026-10-06 03:03:46', '2026-10-06 02:03:46', '2026-10-06 02:03:46'),
(30, 397, 389, 'post_like', NULL, NULL, NULL, 8, NULL, '2026-10-06 18:24:46', '2026-10-06 17:24:46', '2026-10-06 17:24:46'),
(31, 397, 403, 'post_like', NULL, NULL, NULL, 8, NULL, '2026-10-06 21:03:46', '2026-10-06 20:03:46', '2026-10-06 20:03:46'),
(32, 397, 399, 'post_like', NULL, NULL, NULL, 8, NULL, '2026-10-04 22:36:46', '2026-10-04 21:36:46', '2026-10-04 21:36:46'),
(33, 397, 400, 'post_like', NULL, NULL, NULL, 8, NULL, '2026-10-05 15:01:46', '2026-10-05 14:01:46', '2026-10-05 14:01:46'),
(34, 397, 392, 'post_like', NULL, NULL, NULL, 8, NULL, '2026-10-06 20:38:46', '2026-10-06 19:38:46', '2026-10-06 19:38:46'),
(35, 397, 386, 'post_like', NULL, NULL, NULL, 8, NULL, '2026-10-06 15:27:46', '2026-10-06 14:27:46', '2026-10-06 14:27:46'),
(36, 397, 395, 'post_like', NULL, NULL, NULL, 8, NULL, '2026-10-06 10:28:46', '2026-10-06 09:28:46', '2026-10-06 09:28:46'),
(37, 404, 379, 'post_like', NULL, NULL, NULL, 9, NULL, '2026-09-26 13:51:46', '2026-09-26 12:51:46', '2026-09-26 12:51:46'),
(38, 404, 402, 'post_like', NULL, NULL, NULL, 9, NULL, '2026-09-27 09:40:46', '2026-09-27 08:40:46', '2026-09-27 08:40:46'),
(39, 404, 378, 'post_like', NULL, NULL, NULL, 9, NULL, '2026-09-27 13:51:46', '2026-09-27 12:51:46', '2026-09-27 12:51:46'),
(40, 404, 388, 'post_like', NULL, NULL, NULL, 9, NULL, '2026-09-27 12:05:46', '2026-09-27 11:05:46', '2026-09-27 11:05:46'),
(41, 381, 385, 'post_like', NULL, NULL, NULL, 10, NULL, '2026-10-01 04:55:47', '2026-10-01 03:55:47', '2026-10-01 03:55:47'),
(42, 381, 396, 'post_like', NULL, NULL, NULL, 10, NULL, '2026-10-01 16:07:47', '2026-10-01 15:07:47', '2026-10-01 15:07:47'),
(43, 381, 395, 'post_like', NULL, NULL, NULL, 10, NULL, '2026-09-30 17:03:47', '2026-09-30 16:03:47', '2026-09-30 16:03:47'),
(44, 381, 382, 'post_like', NULL, NULL, NULL, 10, NULL, '2026-09-30 21:22:47', '2026-09-30 20:22:47', '2026-09-30 20:22:47'),
(45, 381, 393, 'post_like', NULL, NULL, NULL, 10, NULL, '2026-09-30 02:56:47', '2026-09-30 01:56:47', '2026-09-30 01:56:47'),
(46, 381, 379, 'post_like', NULL, NULL, NULL, 10, NULL, '2026-09-30 18:40:47', '2026-09-30 17:40:47', '2026-09-30 17:40:47'),
(47, 381, 404, 'post_like', NULL, NULL, NULL, 10, NULL, '2026-10-01 03:39:47', '2026-10-01 02:39:47', '2026-10-01 02:39:47'),
(48, 381, 387, 'post_like', NULL, NULL, NULL, 10, NULL, '2026-09-29 23:19:47', '2026-09-29 22:19:47', '2026-09-29 22:19:47'),
(49, 381, 380, 'post_like', NULL, NULL, NULL, 10, NULL, '2026-09-30 10:01:47', '2026-09-30 09:01:47', '2026-09-30 09:01:47'),
(50, 381, 376, 'post_like', NULL, NULL, NULL, 10, NULL, '2026-10-01 05:17:47', '2026-10-01 04:17:47', '2026-10-01 04:17:47'),
(51, 381, 383, 'post_like', NULL, NULL, NULL, 10, NULL, '2026-09-29 20:24:47', '2026-09-29 19:24:47', '2026-09-29 19:24:47'),
(52, 381, 390, 'post_like', NULL, NULL, NULL, 10, NULL, '2026-09-30 19:23:47', '2026-09-30 18:23:47', '2026-09-30 18:23:47'),
(53, 381, 397, 'post_like', NULL, NULL, NULL, 10, NULL, '2026-09-30 04:56:47', '2026-09-30 03:56:47', '2026-09-30 03:56:47'),
(54, 388, 379, 'post_like', NULL, NULL, NULL, 11, NULL, '2026-10-02 15:31:47', '2026-10-02 14:31:47', '2026-10-02 14:31:47'),
(55, 388, 397, 'post_like', NULL, NULL, NULL, 11, NULL, '2026-10-03 19:45:47', '2026-10-03 18:45:47', '2026-10-03 18:45:47'),
(56, 388, 382, 'post_like', NULL, NULL, NULL, 11, NULL, '2026-10-03 19:21:47', '2026-10-03 18:21:47', '2026-10-03 18:21:47'),
(57, 395, 390, 'post_like', NULL, NULL, NULL, 12, NULL, '2026-09-14 14:29:55', '2026-09-14 13:29:55', '2026-09-14 13:29:55'),
(58, 395, 388, 'post_like', NULL, NULL, NULL, 12, NULL, '2026-09-14 16:54:55', '2026-09-14 15:54:55', '2026-09-14 15:54:55'),
(59, 402, 391, 'post_like', NULL, NULL, NULL, 13, NULL, '2026-09-14 03:55:55', '2026-09-14 02:55:55', '2026-09-14 02:55:55'),
(60, 402, 376, 'post_like', NULL, NULL, NULL, 13, NULL, '2026-09-15 17:05:55', '2026-09-15 16:05:55', '2026-09-15 16:05:55'),
(61, 402, 382, 'post_like', NULL, NULL, NULL, 13, NULL, '2026-09-14 22:52:55', '2026-09-14 21:52:55', '2026-09-14 21:52:55'),
(62, 402, 387, 'post_like', NULL, NULL, NULL, 13, NULL, '2026-09-14 10:21:55', '2026-09-14 09:21:55', '2026-09-14 09:21:55'),
(63, 402, 383, 'post_like', NULL, NULL, NULL, 13, NULL, '2026-09-14 15:50:55', '2026-09-14 14:50:55', '2026-09-14 14:50:55'),
(64, 402, 401, 'post_like', NULL, NULL, NULL, 13, NULL, '2026-09-14 13:40:55', '2026-09-14 12:40:55', '2026-09-14 12:40:55'),
(65, 386, 384, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-04 09:29:13', '2026-10-04 08:29:13', '2026-10-04 08:29:13'),
(66, 386, 387, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-05 10:09:13', '2026-10-05 09:09:13', '2026-10-05 09:09:13'),
(67, 386, 401, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-04 14:40:13', '2026-10-04 13:40:13', '2026-10-04 13:40:13'),
(68, 386, 404, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-04 04:24:13', '2026-10-04 03:24:13', '2026-10-04 03:24:13'),
(69, 386, 396, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-04 20:19:13', '2026-10-04 19:19:13', '2026-10-04 19:19:13'),
(70, 386, 385, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-05 01:02:13', '2026-10-05 00:02:13', '2026-10-05 00:02:13'),
(71, 386, 403, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-04 15:17:13', '2026-10-04 14:17:13', '2026-10-04 14:17:13'),
(72, 386, 399, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-04 03:32:13', '2026-10-04 02:32:13', '2026-10-04 02:32:13'),
(73, 386, 394, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-04 21:00:13', '2026-10-04 20:00:13', '2026-10-04 20:00:13'),
(74, 386, 393, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-04 09:43:13', '2026-10-04 08:43:13', '2026-10-04 08:43:13'),
(75, 386, 389, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-04 08:05:13', '2026-10-04 07:05:13', '2026-10-04 07:05:13'),
(76, 386, 377, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-05 18:00:13', '2026-10-05 17:00:13', '2026-10-05 17:00:13'),
(77, 386, 375, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-04 02:30:13', '2026-10-04 01:30:13', '2026-10-04 01:30:13'),
(78, 386, 390, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-04 21:26:13', '2026-10-04 20:26:13', '2026-10-04 20:26:13'),
(79, 386, 378, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-04 04:42:13', '2026-10-04 03:42:13', '2026-10-04 03:42:13'),
(80, 386, 397, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-05 11:19:13', '2026-10-05 10:19:13', '2026-10-05 10:19:13'),
(81, 386, 398, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-05 08:17:13', '2026-10-05 07:17:13', '2026-10-05 07:17:13'),
(82, 386, 382, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-04 04:03:13', '2026-10-04 03:03:13', '2026-10-04 03:03:13'),
(83, 386, 388, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-04 18:06:13', '2026-10-04 17:06:13', '2026-10-04 17:06:13'),
(84, 386, 402, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-03 18:58:13', '2026-10-03 17:58:13', '2026-10-03 17:58:13'),
(85, 386, 392, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-03 20:50:13', '2026-10-03 19:50:13', '2026-10-03 19:50:13'),
(86, 386, 395, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-04 04:57:13', '2026-10-04 03:57:13', '2026-10-04 03:57:13'),
(87, 386, 379, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-05 12:48:13', '2026-10-05 11:48:13', '2026-10-05 11:48:13'),
(88, 386, 400, 'post_like', NULL, NULL, NULL, 15, NULL, '2026-10-04 15:26:13', '2026-10-04 14:26:13', '2026-10-04 14:26:13'),
(89, 393, 395, 'post_like', NULL, NULL, NULL, 16, NULL, NULL, '2026-10-10 03:26:17', '2026-10-10 03:26:17'),
(90, 393, 394, 'post_like', NULL, NULL, NULL, 16, NULL, NULL, '2026-10-10 11:47:17', '2026-10-10 11:47:17'),
(91, 400, 375, 'post_like', NULL, NULL, NULL, 17, NULL, '2026-09-04 14:15:17', '2026-09-04 13:15:17', '2026-09-04 13:15:17'),
(92, 400, 393, 'post_like', NULL, NULL, NULL, 17, NULL, '2026-09-05 09:49:17', '2026-09-05 08:49:17', '2026-09-05 08:49:17'),
(93, 377, 401, 'post_like', NULL, NULL, NULL, 18, NULL, '2026-10-04 21:41:19', '2026-10-04 20:41:19', '2026-10-04 20:41:19'),
(94, 377, 379, 'post_like', NULL, NULL, NULL, 18, NULL, '2026-10-05 10:53:19', '2026-10-05 09:53:19', '2026-10-05 09:53:19'),
(95, 384, 375, 'post_like', NULL, NULL, NULL, 19, NULL, '2026-09-15 09:56:19', '2026-09-15 08:56:19', '2026-09-15 08:56:19'),
(96, 384, 394, 'post_like', NULL, NULL, NULL, 19, NULL, '2026-09-16 06:32:19', '2026-09-16 05:32:19', '2026-09-16 05:32:19'),
(97, 384, 403, 'post_like', NULL, NULL, NULL, 19, NULL, '2026-09-16 08:53:19', '2026-09-16 07:53:19', '2026-09-16 07:53:19'),
(98, 384, 390, 'post_like', NULL, NULL, NULL, 19, NULL, '2026-09-16 05:41:19', '2026-09-16 04:41:19', '2026-09-16 04:41:19'),
(99, 384, 393, 'post_like', NULL, NULL, NULL, 19, NULL, '2026-09-16 00:56:19', '2026-09-15 23:56:19', '2026-09-15 23:56:19'),
(100, 384, 378, 'post_like', NULL, NULL, NULL, 19, NULL, '2026-09-15 02:48:19', '2026-09-15 01:48:19', '2026-09-15 01:48:19'),
(101, 384, 395, 'post_like', NULL, NULL, NULL, 19, NULL, '2026-09-14 18:34:19', '2026-09-14 17:34:19', '2026-09-14 17:34:19'),
(102, 384, 385, 'post_like', NULL, NULL, NULL, 19, NULL, '2026-09-15 02:47:19', '2026-09-15 01:47:19', '2026-09-15 01:47:19'),
(103, 384, 389, 'post_like', NULL, NULL, NULL, 19, NULL, '2026-09-15 19:37:19', '2026-09-15 18:37:19', '2026-09-15 18:37:19'),
(104, 384, 398, 'post_like', NULL, NULL, NULL, 19, NULL, '2026-09-16 08:10:19', '2026-09-16 07:10:19', '2026-09-16 07:10:19'),
(105, 384, 396, 'post_like', NULL, NULL, NULL, 19, NULL, '2026-09-16 05:30:19', '2026-09-16 04:30:19', '2026-09-16 04:30:19'),
(106, 398, 402, 'post_like', NULL, NULL, NULL, 21, NULL, '2026-09-21 22:30:23', '2026-09-21 21:30:23', '2026-09-21 21:30:23'),
(107, 398, 380, 'post_like', NULL, NULL, NULL, 21, NULL, '2026-09-20 21:14:23', '2026-09-20 20:14:23', '2026-09-20 20:14:23'),
(108, 398, 387, 'post_like', NULL, NULL, NULL, 21, NULL, '2026-09-21 03:15:23', '2026-09-21 02:15:23', '2026-09-21 02:15:23'),
(109, 398, 381, 'post_like', NULL, NULL, NULL, 21, NULL, '2026-09-21 09:30:23', '2026-09-21 08:30:23', '2026-09-21 08:30:23'),
(110, 375, 397, 'post_like', NULL, NULL, NULL, 22, NULL, '2026-09-20 03:46:27', '2026-09-20 02:46:27', '2026-09-20 02:46:27'),
(111, 375, 379, 'post_like', NULL, NULL, NULL, 22, NULL, '2026-09-19 03:02:27', '2026-09-19 02:02:27', '2026-09-19 02:02:27'),
(112, 382, 377, 'post_like', NULL, NULL, NULL, 23, NULL, '2026-09-07 21:58:27', '2026-09-07 20:58:27', '2026-09-07 20:58:27'),
(113, 382, 387, 'post_like', NULL, NULL, NULL, 23, NULL, '2026-09-08 15:10:27', '2026-09-08 14:10:27', '2026-09-08 14:10:27'),
(114, 382, 386, 'post_like', NULL, NULL, NULL, 23, NULL, '2026-09-06 22:19:27', '2026-09-06 21:19:27', '2026-09-06 21:19:27'),
(115, 382, 399, 'post_like', NULL, NULL, NULL, 23, NULL, '2026-09-07 08:38:27', '2026-09-07 07:38:27', '2026-09-07 07:38:27'),
(116, 382, 375, 'post_like', NULL, NULL, NULL, 23, NULL, '2026-09-08 14:13:27', '2026-09-08 13:13:27', '2026-09-08 13:13:27'),
(117, 382, 383, 'post_like', NULL, NULL, NULL, 23, NULL, '2026-09-08 05:15:27', '2026-09-08 04:15:27', '2026-09-08 04:15:27'),
(118, 382, 392, 'post_like', NULL, NULL, NULL, 23, NULL, '2026-09-08 05:40:27', '2026-09-08 04:40:27', '2026-09-08 04:40:27'),
(119, 389, 400, 'post_like', NULL, NULL, NULL, 24, NULL, '2026-09-19 11:26:28', '2026-09-19 10:26:28', '2026-09-19 10:26:28'),
(120, 389, 403, 'post_like', NULL, NULL, NULL, 24, NULL, '2026-09-19 15:26:28', '2026-09-19 14:26:28', '2026-09-19 14:26:28'),
(121, 389, 399, 'post_like', NULL, NULL, NULL, 24, NULL, '2026-09-19 01:28:28', '2026-09-19 00:28:28', '2026-09-19 00:28:28'),
(122, 380, 400, 'post_like', NULL, NULL, NULL, 27, NULL, '2026-09-05 11:49:32', '2026-09-05 10:49:32', '2026-09-05 10:49:32'),
(123, 380, 384, 'post_like', NULL, NULL, NULL, 27, NULL, '2026-09-04 22:28:32', '2026-09-04 21:28:32', '2026-09-04 21:28:32'),
(124, 380, 385, 'post_like', NULL, NULL, NULL, 27, NULL, '2026-09-04 05:19:32', '2026-09-04 04:19:32', '2026-09-04 04:19:32'),
(125, 380, 399, 'post_like', NULL, NULL, NULL, 27, NULL, '2026-09-04 19:31:32', '2026-09-04 18:31:32', '2026-09-04 18:31:32'),
(126, 380, 382, 'post_like', NULL, NULL, NULL, 27, NULL, '2026-09-05 14:08:32', '2026-09-05 13:08:32', '2026-09-05 13:08:32'),
(127, 387, 400, 'post_like', NULL, NULL, NULL, 28, NULL, '2026-10-06 02:11:36', '2026-10-06 01:11:36', '2026-10-06 01:11:36'),
(128, 387, 386, 'post_like', NULL, NULL, NULL, 28, NULL, '2026-10-05 08:56:36', '2026-10-05 07:56:36', '2026-10-05 07:56:36'),
(129, 387, 383, 'post_like', NULL, NULL, NULL, 28, NULL, '2026-10-05 06:46:36', '2026-10-05 05:46:36', '2026-10-05 05:46:36'),
(130, 387, 398, 'post_like', NULL, NULL, NULL, 28, NULL, '2026-10-06 07:32:36', '2026-10-06 06:32:36', '2026-10-06 06:32:36'),
(131, 394, 404, 'post_like', NULL, NULL, NULL, 29, NULL, '2026-09-21 21:10:36', '2026-09-21 20:10:36', '2026-09-21 20:10:36'),
(132, 394, 379, 'post_like', NULL, NULL, NULL, 29, NULL, '2026-09-21 20:52:36', '2026-09-21 19:52:36', '2026-09-21 19:52:36'),
(133, 401, 392, 'post_like', NULL, NULL, NULL, 30, NULL, '2026-09-25 09:03:38', '2026-09-25 08:03:38', '2026-09-25 08:03:38'),
(134, 378, 387, 'post_like', NULL, NULL, NULL, 31, NULL, '2026-10-08 03:02:38', '2026-10-08 02:02:38', '2026-10-08 02:02:38'),
(135, 378, 389, 'post_like', NULL, NULL, NULL, 31, NULL, '2026-10-08 06:42:38', '2026-10-08 05:42:38', '2026-10-08 05:42:38'),
(136, 378, 400, 'post_like', NULL, NULL, NULL, 31, NULL, '2026-10-08 03:16:38', '2026-10-08 02:16:38', '2026-10-08 02:16:38'),
(137, 378, 385, 'post_like', NULL, NULL, NULL, 31, NULL, '2026-10-07 23:38:38', '2026-10-07 22:38:38', '2026-10-07 22:38:38'),
(138, 378, 402, 'post_like', NULL, NULL, NULL, 31, NULL, NULL, '2026-10-08 21:41:38', '2026-10-08 21:41:38'),
(139, 378, 381, 'post_like', NULL, NULL, NULL, 31, NULL, NULL, '2026-10-08 20:11:38', '2026-10-08 20:11:38'),
(140, 378, 398, 'post_like', NULL, NULL, NULL, 31, NULL, '2026-10-07 01:18:38', '2026-10-07 00:18:38', '2026-10-07 00:18:38'),
(141, 385, 379, 'post_like', NULL, NULL, NULL, 32, NULL, '2026-10-01 00:39:41', '2026-09-30 23:39:41', '2026-09-30 23:39:41'),
(142, 385, 380, 'post_like', NULL, NULL, NULL, 32, NULL, '2026-10-02 07:41:41', '2026-10-02 06:41:41', '2026-10-02 06:41:41'),
(143, 385, 386, 'post_like', NULL, NULL, NULL, 32, NULL, '2026-10-01 09:40:41', '2026-10-01 08:40:41', '2026-10-01 08:40:41'),
(144, 385, 376, 'post_like', NULL, NULL, NULL, 32, NULL, '2026-10-01 16:14:41', '2026-10-01 15:14:41', '2026-10-01 15:14:41'),
(145, 385, 377, 'post_like', NULL, NULL, NULL, 32, NULL, '2026-10-02 05:24:41', '2026-10-02 04:24:41', '2026-10-02 04:24:41'),
(146, 385, 396, 'post_like', NULL, NULL, NULL, 32, NULL, '2026-10-02 03:44:41', '2026-10-02 02:44:41', '2026-10-02 02:44:41'),
(147, 399, 392, 'post_like', NULL, NULL, NULL, 34, NULL, '2026-09-17 11:34:44', '2026-09-17 10:34:44', '2026-09-17 10:34:44'),
(148, 399, 387, 'post_like', NULL, NULL, NULL, 34, NULL, '2026-09-18 01:52:44', '2026-09-18 00:52:44', '2026-09-18 00:52:44'),
(149, 399, 394, 'post_like', NULL, NULL, NULL, 34, NULL, '2026-09-18 18:47:44', '2026-09-18 17:47:44', '2026-09-18 17:47:44'),
(150, 399, 381, 'post_like', NULL, NULL, NULL, 34, NULL, '2026-09-19 05:35:44', '2026-09-19 04:35:44', '2026-09-19 04:35:44'),
(151, 399, 377, 'post_like', NULL, NULL, NULL, 34, NULL, '2026-09-18 07:22:44', '2026-09-18 06:22:44', '2026-09-18 06:22:44'),
(152, 399, 393, 'post_like', NULL, NULL, NULL, 34, NULL, '2026-09-17 23:26:44', '2026-09-17 22:26:44', '2026-09-17 22:26:44'),
(153, 399, 383, 'post_like', NULL, NULL, NULL, 34, NULL, '2026-09-17 11:44:44', '2026-09-17 10:44:44', '2026-09-17 10:44:44'),
(154, 399, 391, 'post_like', NULL, NULL, NULL, 34, NULL, '2026-09-17 19:09:44', '2026-09-17 18:09:44', '2026-09-17 18:09:44'),
(155, 376, 403, 'post_like', NULL, NULL, NULL, 35, NULL, '2026-09-20 21:06:44', '2026-09-20 20:06:44', '2026-09-20 20:06:44'),
(156, 376, 380, 'post_like', NULL, NULL, NULL, 35, NULL, '2026-09-19 20:19:44', '2026-09-19 19:19:44', '2026-09-19 19:19:44'),
(157, 376, 399, 'post_like', NULL, NULL, NULL, 35, NULL, '2026-09-20 07:05:44', '2026-09-20 06:05:44', '2026-09-20 06:05:44'),
(158, 383, 380, 'post_like', NULL, NULL, NULL, 36, NULL, '2026-09-10 01:49:47', '2026-09-10 00:49:47', '2026-09-10 00:49:47'),
(159, 383, 375, 'post_like', NULL, NULL, NULL, 36, NULL, '2026-09-10 07:51:47', '2026-09-10 06:51:47', '2026-09-10 06:51:47'),
(160, 390, 402, 'post_like', NULL, NULL, NULL, 37, NULL, '2026-09-14 17:25:47', '2026-09-14 16:25:47', '2026-09-14 16:25:47'),
(161, 390, 399, 'post_like', NULL, NULL, NULL, 37, NULL, '2026-09-13 14:15:47', '2026-09-13 13:15:47', '2026-09-13 13:15:47'),
(162, 390, 376, 'post_like', NULL, NULL, NULL, 37, NULL, '2026-09-14 05:58:47', '2026-09-14 04:58:47', '2026-09-14 04:58:47'),
(163, 390, 404, 'post_like', NULL, NULL, NULL, 37, NULL, '2026-09-13 17:38:47', '2026-09-13 16:38:47', '2026-09-13 16:38:47'),
(164, 390, 395, 'post_like', NULL, NULL, NULL, 37, NULL, '2026-09-14 20:49:47', '2026-09-14 19:49:47', '2026-09-14 19:49:47'),
(165, 397, 401, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-13 22:37:52', '2026-09-13 21:37:52', '2026-09-13 21:37:52'),
(166, 397, 391, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-14 00:21:52', '2026-09-13 23:21:52', '2026-09-13 23:21:52'),
(167, 397, 403, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-14 08:58:52', '2026-09-14 07:58:52', '2026-09-14 07:58:52'),
(168, 397, 402, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-13 08:58:52', '2026-09-13 07:58:52', '2026-09-13 07:58:52'),
(169, 397, 381, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-13 21:40:52', '2026-09-13 20:40:52', '2026-09-13 20:40:52'),
(170, 397, 380, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-15 00:48:52', '2026-09-14 23:48:52', '2026-09-14 23:48:52'),
(171, 397, 393, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-13 13:22:52', '2026-09-13 12:22:52', '2026-09-13 12:22:52'),
(172, 397, 375, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-13 13:27:52', '2026-09-13 12:27:52', '2026-09-13 12:27:52'),
(173, 397, 385, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-14 21:16:52', '2026-09-14 20:16:52', '2026-09-14 20:16:52'),
(174, 397, 404, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-14 15:12:52', '2026-09-14 14:12:52', '2026-09-14 14:12:52'),
(175, 397, 379, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-14 22:45:52', '2026-09-14 21:45:52', '2026-09-14 21:45:52'),
(176, 397, 387, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-14 15:59:52', '2026-09-14 14:59:52', '2026-09-14 14:59:52'),
(177, 397, 382, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-15 01:02:52', '2026-09-15 00:02:52', '2026-09-15 00:02:52'),
(178, 397, 390, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-15 01:54:52', '2026-09-15 00:54:52', '2026-09-15 00:54:52'),
(179, 397, 377, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-14 22:48:52', '2026-09-14 21:48:52', '2026-09-14 21:48:52'),
(180, 397, 376, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-13 17:06:52', '2026-09-13 16:06:52', '2026-09-13 16:06:52'),
(181, 397, 389, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-13 13:49:52', '2026-09-13 12:49:52', '2026-09-13 12:49:52'),
(182, 397, 394, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-13 21:10:52', '2026-09-13 20:10:52', '2026-09-13 20:10:52'),
(183, 397, 386, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-14 09:01:52', '2026-09-14 08:01:52', '2026-09-14 08:01:52'),
(184, 397, 388, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-13 22:12:52', '2026-09-13 21:12:52', '2026-09-13 21:12:52'),
(185, 397, 396, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-14 21:45:52', '2026-09-14 20:45:52', '2026-09-14 20:45:52'),
(186, 397, 399, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-14 16:24:52', '2026-09-14 15:24:52', '2026-09-14 15:24:52'),
(187, 397, 384, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-13 12:51:52', '2026-09-13 11:51:52', '2026-09-13 11:51:52'),
(188, 397, 378, 'post_like', NULL, NULL, NULL, 38, NULL, '2026-09-13 11:48:52', '2026-09-13 10:48:52', '2026-09-13 10:48:52'),
(189, 404, 389, 'post_like', NULL, NULL, NULL, 39, NULL, '2026-10-08 14:50:52', '2026-10-08 13:50:52', '2026-10-08 13:50:52'),
(190, 404, 392, 'post_like', NULL, NULL, NULL, 39, NULL, NULL, '2026-10-08 20:23:52', '2026-10-08 20:23:52'),
(191, 404, 402, 'post_like', NULL, NULL, NULL, 39, NULL, NULL, '2026-10-09 13:19:52', '2026-10-09 13:19:52'),
(192, 404, 397, 'post_like', NULL, NULL, NULL, 39, NULL, NULL, '2026-10-09 23:51:52', '2026-10-09 23:51:52'),
(193, 404, 394, 'post_like', NULL, NULL, NULL, 39, NULL, NULL, '2026-10-09 04:49:52', '2026-10-09 04:49:52'),
(194, 404, 386, 'post_like', NULL, NULL, NULL, 39, NULL, NULL, '2026-10-10 00:17:52', '2026-10-10 00:17:52'),
(195, 404, 384, 'post_like', NULL, NULL, NULL, 39, NULL, NULL, '2026-10-08 17:55:52', '2026-10-08 17:55:52'),
(196, 404, 380, 'post_like', NULL, NULL, NULL, 39, NULL, NULL, '2026-10-09 05:24:52', '2026-10-09 05:24:52'),
(197, 381, 394, 'post_like', NULL, NULL, NULL, 40, NULL, '2026-09-13 23:56:58', '2026-09-13 22:56:58', '2026-09-13 22:56:58'),
(198, 381, 396, 'post_like', NULL, NULL, NULL, 40, NULL, '2026-09-14 02:46:58', '2026-09-14 01:46:58', '2026-09-14 01:46:58'),
(199, 381, 385, 'post_like', NULL, NULL, NULL, 40, NULL, '2026-09-15 17:56:58', '2026-09-15 16:56:58', '2026-09-15 16:56:58'),
(200, 381, 388, 'post_like', NULL, NULL, NULL, 40, NULL, '2026-09-15 00:26:58', '2026-09-14 23:26:58', '2026-09-14 23:26:58'),
(201, 381, 378, 'post_like', NULL, NULL, NULL, 40, NULL, '2026-09-15 05:21:58', '2026-09-15 04:21:58', '2026-09-15 04:21:58'),
(202, 397, 377, 'post_like', NULL, NULL, NULL, 42, NULL, '2026-10-05 16:21:26', '2026-10-05 15:21:26', '2026-10-05 15:21:26'),
(203, 397, 391, 'post_like', NULL, NULL, NULL, 42, NULL, '2026-10-05 20:33:26', '2026-10-05 19:33:26', '2026-10-05 19:33:26'),
(204, 397, 376, 'post_like', NULL, NULL, NULL, 42, NULL, '2026-10-06 16:05:26', '2026-10-06 15:05:26', '2026-10-06 15:05:26'),
(205, 397, 383, 'post_like', NULL, NULL, NULL, 42, NULL, '2026-10-06 03:32:26', '2026-10-06 02:32:26', '2026-10-06 02:32:26'),
(206, 397, 389, 'post_like', NULL, NULL, NULL, 42, NULL, '2026-10-05 14:04:26', '2026-10-05 13:04:26', '2026-10-05 13:04:26'),
(207, 397, 380, 'post_like', NULL, NULL, NULL, 42, NULL, '2026-10-06 04:27:26', '2026-10-06 03:27:26', '2026-10-06 03:27:26'),
(208, 397, 404, 'post_like', NULL, NULL, NULL, 42, NULL, '2026-10-05 04:31:26', '2026-10-05 03:31:26', '2026-10-05 03:31:26'),
(209, 378, 377, 'post_like', NULL, NULL, NULL, 43, NULL, '2026-10-02 08:44:28', '2026-10-02 07:44:28', '2026-10-02 07:44:28'),
(210, 378, 391, 'post_like', NULL, NULL, NULL, 43, NULL, '2026-10-02 05:30:28', '2026-10-02 04:30:28', '2026-10-02 04:30:28'),
(211, 378, 383, 'post_like', NULL, NULL, NULL, 43, NULL, '2026-10-03 06:51:28', '2026-10-03 05:51:28', '2026-10-03 05:51:28'),
(212, 378, 400, 'post_like', NULL, NULL, NULL, 43, NULL, '2026-10-02 08:11:28', '2026-10-02 07:11:28', '2026-10-02 07:11:28'),
(213, 389, 384, 'post_like', NULL, NULL, NULL, 44, NULL, '2026-10-07 07:30:44', '2026-10-07 06:30:44', '2026-10-07 06:30:44'),
(214, 389, 377, 'post_like', NULL, NULL, NULL, 44, NULL, '2026-10-07 04:54:44', '2026-10-07 03:54:44', '2026-10-07 03:54:44'),
(215, 389, 404, 'post_like', NULL, NULL, NULL, 44, NULL, '2026-10-08 03:17:44', '2026-10-08 02:17:44', '2026-10-08 02:17:44'),
(216, 389, 387, 'post_like', NULL, NULL, NULL, 44, NULL, '2026-10-08 07:32:44', '2026-10-08 06:32:44', '2026-10-08 06:32:44'),
(217, 400, 385, 'post_like', NULL, NULL, NULL, 45, NULL, '2026-09-21 14:44:46', '2026-09-21 13:44:46', '2026-09-21 13:44:46'),
(218, 381, 375, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-16 06:12:51', '2026-09-16 05:12:51', '2026-09-16 05:12:51'),
(219, 381, 380, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-15 18:21:51', '2026-09-15 17:21:51', '2026-09-15 17:21:51'),
(220, 381, 386, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-14 20:39:51', '2026-09-14 19:39:51', '2026-09-14 19:39:51'),
(221, 381, 393, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-14 22:35:51', '2026-09-14 21:35:51', '2026-09-14 21:35:51'),
(222, 381, 385, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-15 08:15:51', '2026-09-15 07:15:51', '2026-09-15 07:15:51'),
(223, 381, 400, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-15 19:50:51', '2026-09-15 18:50:51', '2026-09-15 18:50:51'),
(224, 381, 394, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-15 08:10:51', '2026-09-15 07:10:51', '2026-09-15 07:10:51'),
(225, 381, 388, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-15 19:40:51', '2026-09-15 18:40:51', '2026-09-15 18:40:51'),
(226, 381, 387, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-14 21:43:51', '2026-09-14 20:43:51', '2026-09-14 20:43:51'),
(227, 381, 376, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-15 12:46:51', '2026-09-15 11:46:51', '2026-09-15 11:46:51'),
(228, 381, 401, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-15 23:34:51', '2026-09-15 22:34:51', '2026-09-15 22:34:51'),
(229, 381, 377, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-15 04:31:51', '2026-09-15 03:31:51', '2026-09-15 03:31:51'),
(230, 381, 391, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-15 16:32:51', '2026-09-15 15:32:51', '2026-09-15 15:32:51'),
(231, 381, 402, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-14 21:02:51', '2026-09-14 20:02:51', '2026-09-14 20:02:51'),
(232, 381, 397, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-14 23:32:51', '2026-09-14 22:32:51', '2026-09-14 22:32:51'),
(233, 381, 395, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-15 10:19:51', '2026-09-15 09:19:51', '2026-09-15 09:19:51'),
(234, 381, 389, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-15 16:55:51', '2026-09-15 15:55:51', '2026-09-15 15:55:51'),
(235, 381, 392, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-15 20:08:51', '2026-09-15 19:08:51', '2026-09-15 19:08:51'),
(236, 381, 384, 'post_like', NULL, NULL, NULL, 46, NULL, '2026-09-15 12:24:51', '2026-09-15 11:24:51', '2026-09-15 11:24:51'),
(237, 314, 393, 'post_like', NULL, NULL, NULL, 47, NULL, '2026-10-07 14:34:51', '2026-10-07 13:34:51', '2026-10-07 13:34:51'),
(238, 314, 375, 'post_like', NULL, NULL, NULL, 47, NULL, '2026-10-08 04:57:51', '2026-10-08 03:57:51', '2026-10-08 03:57:51'),
(239, 314, 399, 'post_like', NULL, NULL, NULL, 47, NULL, '2026-10-08 05:25:51', '2026-10-08 04:25:51', '2026-10-08 04:25:51'),
(240, 314, 392, 'post_like', NULL, NULL, NULL, 47, NULL, '2026-10-07 14:53:51', '2026-10-07 13:53:51', '2026-10-07 13:53:51'),
(241, 314, 377, 'post_like', NULL, NULL, NULL, 47, NULL, '2026-10-08 18:05:51', '2026-10-08 17:05:51', '2026-10-08 17:05:51'),
(242, 314, 402, 'post_like', NULL, NULL, NULL, 47, NULL, '2026-10-08 04:23:51', '2026-10-08 03:23:51', '2026-10-08 03:23:51'),
(243, 314, 391, 'post_like', NULL, NULL, NULL, 47, NULL, '2026-10-07 16:24:51', '2026-10-07 15:24:51', '2026-10-07 15:24:51'),
(244, 314, 388, 'post_like', NULL, NULL, NULL, 47, NULL, '2026-10-07 18:43:51', '2026-10-07 17:43:51', '2026-10-07 17:43:51'),
(245, 314, 398, 'post_like', NULL, NULL, NULL, 47, NULL, '2026-10-08 00:02:51', '2026-10-07 23:02:51', '2026-10-07 23:02:51'),
(246, 314, 402, 'post_like', NULL, NULL, NULL, 48, NULL, NULL, '2026-10-09 04:22:51', '2026-10-09 04:22:51'),
(247, 314, 383, 'post_like', NULL, NULL, NULL, 48, NULL, NULL, '2026-10-09 07:57:51', '2026-10-09 07:57:51'),
(248, 314, 400, 'post_like', NULL, NULL, NULL, 48, NULL, NULL, '2026-10-09 11:45:51', '2026-10-09 11:45:51'),
(249, 314, 380, 'post_like', NULL, NULL, NULL, 48, NULL, NULL, '2026-10-08 19:30:51', '2026-10-08 19:30:51'),
(250, 314, 396, 'post_like', NULL, NULL, NULL, 48, NULL, NULL, '2026-10-09 07:17:51', '2026-10-09 07:17:51'),
(251, 314, 391, 'post_like', NULL, NULL, NULL, 49, NULL, NULL, '2026-10-10 02:02:51', '2026-10-10 02:02:51'),
(252, 314, 385, 'post_like', NULL, NULL, NULL, 49, NULL, NULL, '2026-10-10 13:13:51', '2026-10-10 13:13:51'),
(253, 314, 394, 'post_like', NULL, NULL, NULL, 49, NULL, NULL, '2026-10-10 13:21:51', '2026-10-10 13:21:51'),
(254, 314, 382, 'post_like', NULL, NULL, NULL, 49, NULL, NULL, '2026-10-10 00:31:51', '2026-10-10 00:31:51'),
(255, 314, NULL, 'achievement', NULL, NULL, NULL, NULL, 91, NULL, '2026-10-09 12:19:59', '2026-10-09 12:19:59'),
(256, 314, NULL, 'achievement', NULL, NULL, NULL, NULL, 64, NULL, '2026-10-08 23:19:59', '2026-10-08 23:19:59'),
(257, 314, NULL, 'achievement', NULL, NULL, NULL, NULL, 81, NULL, '2026-10-08 18:19:59', '2026-10-08 18:19:59'),
(258, 314, NULL, 'reminder', '📚 \"Cell Biology Basics\" misses you!', 'You\'ve mastered 3 of 7 cards. Only 4 to go 💪', '{\"icon\": \"📚\", \"set_id\": 57}', NULL, NULL, NULL, '2026-10-09 21:19:59', '2026-10-09 21:19:59');

-- --------------------------------------------------------

--
-- Table structure for table `user_topic`
--

CREATE TABLE `user_topic` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `topic_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `user_topic`
--

INSERT INTO `user_topic` (`id`, `user_id`, `topic_id`, `created_at`, `updated_at`) VALUES
(15, 314, 3, '2026-10-06 04:36:48', '2026-10-06 04:36:48'),
(16, 314, 9, '2026-10-06 04:36:48', '2026-10-06 04:36:48'),
(99, 375, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(100, 375, 8, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(101, 376, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(102, 376, 13, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(103, 376, 22, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(104, 377, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(105, 377, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(106, 377, 22, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(107, 377, 18, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(108, 378, 22, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(109, 378, 18, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(110, 379, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(111, 379, 17, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(112, 379, 18, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(113, 379, 15, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(114, 380, 10, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(115, 380, 18, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(116, 380, 15, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(117, 381, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(118, 381, 9, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(119, 382, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(120, 382, 8, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(121, 382, 15, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(122, 383, 14, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(123, 383, 22, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(124, 383, 23, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(125, 384, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(126, 384, 15, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(127, 385, 13, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(128, 385, 17, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(129, 385, 15, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(130, 386, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(131, 386, 13, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(132, 386, 18, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(133, 387, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(134, 387, 10, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(135, 388, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(136, 388, 14, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(137, 388, 22, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(138, 388, 15, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(139, 389, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(140, 389, 8, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(141, 390, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(142, 390, 8, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(143, 390, 22, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(144, 391, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(145, 391, 14, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(146, 391, 22, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(147, 392, 8, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(148, 392, 17, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(149, 393, 13, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(150, 393, 22, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(151, 394, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(152, 394, 8, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(153, 394, 21, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(154, 394, 18, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(155, 395, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(156, 395, 8, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(157, 395, 22, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(158, 396, 9, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(159, 396, 21, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(160, 397, 14, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(161, 397, 21, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(162, 398, 14, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(163, 398, 18, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(164, 398, 23, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(165, 399, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(166, 399, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(167, 399, 8, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(168, 400, 2, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(169, 400, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(170, 400, 8, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(171, 400, 22, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(172, 401, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(173, 401, 21, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(174, 401, 23, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(175, 402, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(176, 402, 8, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(177, 402, 21, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(178, 403, 5, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(179, 403, 10, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(180, 403, 18, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(181, 403, 23, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(182, 404, 1, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(183, 404, 3, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(184, 404, 4, '2026-10-10 17:17:09', '2026-10-10 17:17:09'),
(185, 404, 8, '2026-10-10 17:17:09', '2026-10-10 17:17:09');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `achievements`
--
ALTER TABLE `achievements`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `achievements_key_unique` (`key`),
  ADD KEY `achievements_metric_index` (`metric`);

--
-- Indexes for table `action_events`
--
ALTER TABLE `action_events`
  ADD PRIMARY KEY (`id`),
  ADD KEY `action_events_actionable_type_actionable_id_index` (`actionable_type`,`actionable_id`),
  ADD KEY `action_events_target_type_target_id_index` (`target_type`,`target_id`),
  ADD KEY `action_events_batch_id_model_type_model_id_index` (`batch_id`,`model_type`,`model_id`),
  ADD KEY `action_events_user_id_index` (`user_id`);

--
-- Indexes for table `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`);

--
-- Indexes for table `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`);

--
-- Indexes for table `collections`
--
ALTER TABLE `collections`
  ADD PRIMARY KEY (`id`),
  ADD KEY `collections_user_id_foreign` (`user_id`);

--
-- Indexes for table `configs`
--
ALTER TABLE `configs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `configs_key_unique` (`key`);

--
-- Indexes for table `device_tokens`
--
ALTER TABLE `device_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `device_tokens_token_unique` (`token`),
  ADD KEY `device_tokens_user_id_foreign` (`user_id`);

--
-- Indexes for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`);

--
-- Indexes for table `flashcards`
--
ALTER TABLE `flashcards`
  ADD PRIMARY KEY (`id`),
  ADD KEY `flashcards_study_set_id_position_index` (`study_set_id`,`position`),
  ADD KEY `flashcards_created_at_index` (`created_at`);

--
-- Indexes for table `flashcard_bookmarks`
--
ALTER TABLE `flashcard_bookmarks`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `flashcard_bookmarks_user_id_flashcard_id_unique` (`user_id`,`flashcard_id`),
  ADD KEY `flashcard_bookmarks_flashcard_id_foreign` (`flashcard_id`);

--
-- Indexes for table `flashcard_progress`
--
ALTER TABLE `flashcard_progress`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `flashcard_progress_user_id_flashcard_id_unique` (`user_id`,`flashcard_id`),
  ADD KEY `flashcard_progress_flashcard_id_foreign` (`flashcard_id`);

--
-- Indexes for table `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Indexes for table `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `match_scores`
--
ALTER TABLE `match_scores`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `match_scores_study_set_id_user_id_unique` (`study_set_id`,`user_id`),
  ADD KEY `match_scores_user_id_foreign` (`user_id`),
  ADD KEY `match_scores_study_set_id_time_ms_index` (`study_set_id`,`time_ms`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `nova_field_attachments`
--
ALTER TABLE `nova_field_attachments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `nova_field_attachments_attachable_type_attachable_id_index` (`attachable_type`,`attachable_id`),
  ADD KEY `nova_field_attachments_url_index` (`url`);

--
-- Indexes for table `nova_notifications`
--
ALTER TABLE `nova_notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `nova_notifications_notifiable_type_notifiable_id_index` (`notifiable_type`,`notifiable_id`);

--
-- Indexes for table `nova_pending_field_attachments`
--
ALTER TABLE `nova_pending_field_attachments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `nova_pending_field_attachments_draft_id_index` (`draft_id`);

--
-- Indexes for table `passkeys`
--
ALTER TABLE `passkeys`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `passkeys_credential_id_unique` (`credential_id`),
  ADD KEY `passkeys_user_id_index` (`user_id`);

--
-- Indexes for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Indexes for table `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `payments_transaction_id_unique` (`transaction_id`),
  ADD KEY `payments_user_id_foreign` (`user_id`),
  ADD KEY `payments_plan_id_foreign` (`plan_id`),
  ADD KEY `payments_status_created_at_index` (`status`,`created_at`);

--
-- Indexes for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  ADD KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  ADD KEY `personal_access_tokens_expires_at_index` (`expires_at`);

--
-- Indexes for table `plans`
--
ALTER TABLE `plans`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `posts`
--
ALTER TABLE `posts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `posts_user_id_created_at_index` (`user_id`,`created_at`),
  ADD KEY `posts_visible_to_deleted_at_created_at_index` (`visible_to`,`deleted_at`,`created_at`);

--
-- Indexes for table `post_images`
--
ALTER TABLE `post_images`
  ADD PRIMARY KEY (`id`),
  ADD KEY `post_images_post_id_position_index` (`post_id`,`position`);

--
-- Indexes for table `post_likes`
--
ALTER TABLE `post_likes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `post_likes_post_id_user_id_unique` (`post_id`,`user_id`),
  ADD KEY `post_likes_user_id_foreign` (`user_id`);

--
-- Indexes for table `post_topic`
--
ALTER TABLE `post_topic`
  ADD PRIMARY KEY (`post_id`,`topic_id`),
  ADD KEY `post_topic_topic_id_index` (`topic_id`);

--
-- Indexes for table `questions`
--
ALTER TABLE `questions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `questions_collection_id_foreign` (`collection_id`);

--
-- Indexes for table `reports`
--
ALTER TABLE `reports`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `reports_reporter_id_reportable_type_reportable_id_unique` (`reporter_id`,`reportable_type`,`reportable_id`),
  ADD KEY `reports_reportable_type_reportable_id_index` (`reportable_type`,`reportable_id`),
  ADD KEY `reports_reviewed_by_foreign` (`reviewed_by`),
  ADD KEY `reports_status_index` (`status`),
  ADD KEY `reports_status_created_at_index` (`status`,`created_at`);

--
-- Indexes for table `search_logs`
--
ALTER TABLE `search_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `search_logs_topic_id_foreign` (`topic_id`),
  ADD KEY `search_logs_user_id_created_at_index` (`user_id`,`created_at`);

--
-- Indexes for table `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indexes for table `speed_round_scores`
--
ALTER TABLE `speed_round_scores`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `speed_round_scores_study_set_id_user_id_seconds_unique` (`study_set_id`,`user_id`,`seconds`),
  ADD KEY `speed_round_scores_user_id_foreign` (`user_id`),
  ADD KEY `speed_round_scores_study_set_id_seconds_score_index` (`study_set_id`,`seconds`,`score`);

--
-- Indexes for table `sponsored_ads`
--
ALTER TABLE `sponsored_ads`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sponsored_ads_active_starts_at_ends_at_index` (`active`,`starts_at`,`ends_at`);

--
-- Indexes for table `study_sessions`
--
ALTER TABLE `study_sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `study_sessions_study_set_id_foreign` (`study_set_id`),
  ADD KEY `study_sessions_user_id_local_date_index` (`user_id`,`local_date`),
  ADD KEY `study_sessions_set_owner_id_user_id_index` (`set_owner_id`,`user_id`),
  ADD KEY `study_sessions_user_id_study_set_id_mode_index` (`user_id`,`study_set_id`,`mode`);

--
-- Indexes for table `study_sets`
--
ALTER TABLE `study_sets`
  ADD PRIMARY KEY (`id`),
  ADD KEY `study_sets_visible_to_deleted_at_created_at_index` (`visible_to`,`deleted_at`,`created_at`),
  ADD KEY `study_sets_visible_to_deleted_at_updated_at_index` (`visible_to`,`deleted_at`,`updated_at`),
  ADD KEY `study_sets_user_id_created_at_index` (`user_id`,`created_at`);

--
-- Indexes for table `study_set_bookmarks`
--
ALTER TABLE `study_set_bookmarks`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `study_set_bookmarks_user_id_study_set_id_unique` (`user_id`,`study_set_id`),
  ADD KEY `study_set_bookmarks_study_set_id_foreign` (`study_set_id`);

--
-- Indexes for table `study_set_topic`
--
ALTER TABLE `study_set_topic`
  ADD PRIMARY KEY (`study_set_id`,`topic_id`),
  ADD KEY `study_set_topic_topic_id_index` (`topic_id`);

--
-- Indexes for table `subscriptions`
--
ALTER TABLE `subscriptions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `subscriptions_plan_id_foreign` (`plan_id`),
  ADD KEY `subscriptions_payment_id_foreign` (`payment_id`),
  ADD KEY `subscriptions_user_id_ends_at_index` (`user_id`,`ends_at`),
  ADD KEY `subscriptions_ends_at_index` (`ends_at`);

--
-- Indexes for table `support_reports`
--
ALTER TABLE `support_reports`
  ADD PRIMARY KEY (`id`),
  ADD KEY `support_reports_user_id_foreign` (`user_id`),
  ADD KEY `support_reports_status_index` (`status`),
  ADD KEY `support_reports_created_at_index` (`created_at`);

--
-- Indexes for table `topics`
--
ALTER TABLE `topics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `topics_slug_unique` (`slug`),
  ADD KEY `topics_created_by_foreign` (`created_by`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_email_unique` (`email`),
  ADD UNIQUE KEY `users_uid_unique` (`uid`),
  ADD UNIQUE KEY `users_phone_unique` (`phone`),
  ADD KEY `users_last_active_at_index` (`last_active_at`),
  ADD KEY `users_is_admin_index` (`is_admin`),
  ADD KEY `users_premium_until_index` (`premium_until`),
  ADD KEY `users_created_at_index` (`created_at`);

--
-- Indexes for table `user_achievements`
--
ALTER TABLE `user_achievements`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_achievements_user_id_achievement_id_unique` (`user_id`,`achievement_id`),
  ADD KEY `user_achievements_achievement_id_foreign` (`achievement_id`);

--
-- Indexes for table `user_devices`
--
ALTER TABLE `user_devices`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_devices_user_id_device_uid_unique` (`user_id`,`device_uid`),
  ADD KEY `user_devices_app_version_index` (`app_version`),
  ADD KEY `user_devices_last_seen_at_index` (`last_seen_at`);

--
-- Indexes for table `user_notifications`
--
ALTER TABLE `user_notifications`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_notifications_user_id_actor_id_type_post_id_unique` (`user_id`,`actor_id`,`type`,`post_id`),
  ADD KEY `user_notifications_actor_id_foreign` (`actor_id`),
  ADD KEY `user_notifications_post_id_foreign` (`post_id`),
  ADD KEY `user_notifications_user_id_read_at_index` (`user_id`,`read_at`),
  ADD KEY `user_notifications_achievement_id_foreign` (`achievement_id`);

--
-- Indexes for table `user_topic`
--
ALTER TABLE `user_topic`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_topic_user_id_topic_id_unique` (`user_id`,`topic_id`),
  ADD KEY `user_topic_topic_id_foreign` (`topic_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `achievements`
--
ALTER TABLE `achievements`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=101;

--
-- AUTO_INCREMENT for table `action_events`
--
ALTER TABLE `action_events`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=52;

--
-- AUTO_INCREMENT for table `collections`
--
ALTER TABLE `collections`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `configs`
--
ALTER TABLE `configs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `device_tokens`
--
ALTER TABLE `device_tokens`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `flashcards`
--
ALTER TABLE `flashcards`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=336;

--
-- AUTO_INCREMENT for table `flashcard_bookmarks`
--
ALTER TABLE `flashcard_bookmarks`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `flashcard_progress`
--
ALTER TABLE `flashcard_progress`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=230;

--
-- AUTO_INCREMENT for table `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `match_scores`
--
ALTER TABLE `match_scores`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=102;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=53;

--
-- AUTO_INCREMENT for table `nova_field_attachments`
--
ALTER TABLE `nova_field_attachments`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `nova_pending_field_attachments`
--
ALTER TABLE `nova_pending_field_attachments`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `passkeys`
--
ALTER TABLE `passkeys`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `payments`
--
ALTER TABLE `payments`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `plans`
--
ALTER TABLE `plans`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `posts`
--
ALTER TABLE `posts`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=50;

--
-- AUTO_INCREMENT for table `post_images`
--
ALTER TABLE `post_images`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=61;

--
-- AUTO_INCREMENT for table `post_likes`
--
ALTER TABLE `post_likes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=255;

--
-- AUTO_INCREMENT for table `questions`
--
ALTER TABLE `questions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `reports`
--
ALTER TABLE `reports`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `search_logs`
--
ALTER TABLE `search_logs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=97;

--
-- AUTO_INCREMENT for table `speed_round_scores`
--
ALTER TABLE `speed_round_scores`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=144;

--
-- AUTO_INCREMENT for table `sponsored_ads`
--
ALTER TABLE `sponsored_ads`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `study_sessions`
--
ALTER TABLE `study_sessions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=580;

--
-- AUTO_INCREMENT for table `study_sets`
--
ALTER TABLE `study_sets`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=62;

--
-- AUTO_INCREMENT for table `study_set_bookmarks`
--
ALTER TABLE `study_set_bookmarks`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=75;

--
-- AUTO_INCREMENT for table `subscriptions`
--
ALTER TABLE `subscriptions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `support_reports`
--
ALTER TABLE `support_reports`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `topics`
--
ALTER TABLE `topics`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=29;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=405;

--
-- AUTO_INCREMENT for table `user_achievements`
--
ALTER TABLE `user_achievements`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=948;

--
-- AUTO_INCREMENT for table `user_devices`
--
ALTER TABLE `user_devices`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=36;

--
-- AUTO_INCREMENT for table `user_notifications`
--
ALTER TABLE `user_notifications`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=259;

--
-- AUTO_INCREMENT for table `user_topic`
--
ALTER TABLE `user_topic`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=186;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `collections`
--
ALTER TABLE `collections`
  ADD CONSTRAINT `collections_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `device_tokens`
--
ALTER TABLE `device_tokens`
  ADD CONSTRAINT `device_tokens_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `flashcards`
--
ALTER TABLE `flashcards`
  ADD CONSTRAINT `flashcards_study_set_id_foreign` FOREIGN KEY (`study_set_id`) REFERENCES `study_sets` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `flashcard_bookmarks`
--
ALTER TABLE `flashcard_bookmarks`
  ADD CONSTRAINT `flashcard_bookmarks_flashcard_id_foreign` FOREIGN KEY (`flashcard_id`) REFERENCES `flashcards` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `flashcard_bookmarks_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `flashcard_progress`
--
ALTER TABLE `flashcard_progress`
  ADD CONSTRAINT `flashcard_progress_flashcard_id_foreign` FOREIGN KEY (`flashcard_id`) REFERENCES `flashcards` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `flashcard_progress_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `match_scores`
--
ALTER TABLE `match_scores`
  ADD CONSTRAINT `match_scores_study_set_id_foreign` FOREIGN KEY (`study_set_id`) REFERENCES `study_sets` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `match_scores_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `passkeys`
--
ALTER TABLE `passkeys`
  ADD CONSTRAINT `passkeys_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `payments`
--
ALTER TABLE `payments`
  ADD CONSTRAINT `payments_plan_id_foreign` FOREIGN KEY (`plan_id`) REFERENCES `plans` (`id`),
  ADD CONSTRAINT `payments_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `posts`
--
ALTER TABLE `posts`
  ADD CONSTRAINT `posts_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `post_images`
--
ALTER TABLE `post_images`
  ADD CONSTRAINT `post_images_post_id_foreign` FOREIGN KEY (`post_id`) REFERENCES `posts` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `post_likes`
--
ALTER TABLE `post_likes`
  ADD CONSTRAINT `post_likes_post_id_foreign` FOREIGN KEY (`post_id`) REFERENCES `posts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `post_likes_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `post_topic`
--
ALTER TABLE `post_topic`
  ADD CONSTRAINT `post_topic_post_id_foreign` FOREIGN KEY (`post_id`) REFERENCES `posts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `post_topic_topic_id_foreign` FOREIGN KEY (`topic_id`) REFERENCES `topics` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `questions`
--
ALTER TABLE `questions`
  ADD CONSTRAINT `questions_collection_id_foreign` FOREIGN KEY (`collection_id`) REFERENCES `collections` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `reports`
--
ALTER TABLE `reports`
  ADD CONSTRAINT `reports_reporter_id_foreign` FOREIGN KEY (`reporter_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `reports_reviewed_by_foreign` FOREIGN KEY (`reviewed_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `search_logs`
--
ALTER TABLE `search_logs`
  ADD CONSTRAINT `search_logs_topic_id_foreign` FOREIGN KEY (`topic_id`) REFERENCES `topics` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `search_logs_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `speed_round_scores`
--
ALTER TABLE `speed_round_scores`
  ADD CONSTRAINT `speed_round_scores_study_set_id_foreign` FOREIGN KEY (`study_set_id`) REFERENCES `study_sets` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `speed_round_scores_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `study_sessions`
--
ALTER TABLE `study_sessions`
  ADD CONSTRAINT `study_sessions_set_owner_id_foreign` FOREIGN KEY (`set_owner_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `study_sessions_study_set_id_foreign` FOREIGN KEY (`study_set_id`) REFERENCES `study_sets` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `study_sessions_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `study_sets`
--
ALTER TABLE `study_sets`
  ADD CONSTRAINT `study_sets_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `study_set_bookmarks`
--
ALTER TABLE `study_set_bookmarks`
  ADD CONSTRAINT `study_set_bookmarks_study_set_id_foreign` FOREIGN KEY (`study_set_id`) REFERENCES `study_sets` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `study_set_bookmarks_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `study_set_topic`
--
ALTER TABLE `study_set_topic`
  ADD CONSTRAINT `study_set_topic_study_set_id_foreign` FOREIGN KEY (`study_set_id`) REFERENCES `study_sets` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `study_set_topic_topic_id_foreign` FOREIGN KEY (`topic_id`) REFERENCES `topics` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `subscriptions`
--
ALTER TABLE `subscriptions`
  ADD CONSTRAINT `subscriptions_payment_id_foreign` FOREIGN KEY (`payment_id`) REFERENCES `payments` (`id`),
  ADD CONSTRAINT `subscriptions_plan_id_foreign` FOREIGN KEY (`plan_id`) REFERENCES `plans` (`id`),
  ADD CONSTRAINT `subscriptions_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `support_reports`
--
ALTER TABLE `support_reports`
  ADD CONSTRAINT `support_reports_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `topics`
--
ALTER TABLE `topics`
  ADD CONSTRAINT `topics_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `user_achievements`
--
ALTER TABLE `user_achievements`
  ADD CONSTRAINT `user_achievements_achievement_id_foreign` FOREIGN KEY (`achievement_id`) REFERENCES `achievements` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_achievements_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `user_devices`
--
ALTER TABLE `user_devices`
  ADD CONSTRAINT `user_devices_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `user_notifications`
--
ALTER TABLE `user_notifications`
  ADD CONSTRAINT `user_notifications_achievement_id_foreign` FOREIGN KEY (`achievement_id`) REFERENCES `achievements` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_notifications_actor_id_foreign` FOREIGN KEY (`actor_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_notifications_post_id_foreign` FOREIGN KEY (`post_id`) REFERENCES `posts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_notifications_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `user_topic`
--
ALTER TABLE `user_topic`
  ADD CONSTRAINT `user_topic_topic_id_foreign` FOREIGN KEY (`topic_id`) REFERENCES `topics` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_topic_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
