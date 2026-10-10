-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Oct 10, 2026 at 08:29 AM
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
(1, 'first_set', 'First Set', 'Create your first flashcard set', '🗂', 'sets_created', 1, 0, 1, '2026-09-30 02:48:32', '2026-09-30 02:48:32'),
(2, 'set_collector', 'Set Collector', 'Create 5 flashcard sets', '📚', 'sets_created', 5, 2, 1, '2026-09-30 02:48:32', '2026-09-30 03:14:09'),
(3, 'set_builder', 'Set Builder', 'Create 10 flashcard sets', '🏗️', 'sets_created', 10, 3, 1, '2026-09-30 02:48:32', '2026-09-30 03:14:09'),
(4, 'set_master', 'Set Master', 'Create 25 flashcard sets', '🎓', 'sets_created', 25, 4, 1, '2026-09-30 02:48:32', '2026-09-30 03:14:09'),
(5, 'card_starter', 'Card Starter', 'Write 10 flashcards', '✏️', 'cards_created', 10, 7, 1, '2026-09-30 02:48:32', '2026-09-30 03:14:09'),
(6, 'card_crafter', 'Card Crafter', 'Write 50 flashcards', '🃏', 'cards_created', 50, 9, 1, '2026-09-30 02:48:32', '2026-09-30 03:14:09'),
(7, 'card_century', 'Century of Cards', 'Write 100 flashcards', '💯', 'cards_created', 100, 10, 1, '2026-09-30 02:48:32', '2026-09-30 03:14:09'),
(8, 'card_legend', 'Card Legend', 'Write 500 flashcards', '🏛️', 'cards_created', 500, 12, 1, '2026-09-30 02:48:32', '2026-09-30 03:14:09'),
(9, 'first_post', 'Say Hello', 'Share your first post', '👋', 'posts_created', 1, 15, 1, '2026-09-30 02:48:33', '2026-09-30 03:14:09'),
(10, 'regular_voice', 'Regular Voice', 'Share 10 posts', '🗣️', 'posts_created', 10, 17, 1, '2026-09-30 02:48:33', '2026-09-30 03:14:09'),
(11, 'community_pillar', 'Community Pillar', 'Share 50 posts', '🌟', 'posts_created', 50, 19, 1, '2026-09-30 02:48:33', '2026-09-30 03:14:09'),
(12, 'snapshot', 'Snapshot', 'Post your first photo', '📸', 'photos_posted', 1, 21, 1, '2026-09-30 02:48:33', '2026-09-30 03:14:09'),
(13, 'first_like', 'First Like', 'Get your first like from someone', '❤️', 'likes_received', 1, 26, 1, '2026-09-30 02:48:33', '2026-09-30 03:14:09'),
(14, 'rising_star', 'Rising Star', 'Get 10 likes on your posts', '⭐', 'likes_received', 10, 28, 1, '2026-09-30 02:48:33', '2026-09-30 03:14:09'),
(15, 'fan_favourite', 'Fan Favourite', 'Get 50 likes on your posts', '🔥', 'likes_received', 50, 30, 1, '2026-09-30 02:48:33', '2026-09-30 03:14:09'),
(16, 'crowd_favourite', 'Crowd Favourite', 'Get 100 likes on your posts', '👑', 'likes_received', 100, 31, 1, '2026-09-30 02:48:33', '2026-09-30 03:14:09'),
(17, 'kind_heart', 'Kind Heart', 'Like someone else\'s post', '💙', 'likes_given', 1, 35, 1, '2026-09-30 02:48:33', '2026-09-30 03:14:09'),
(18, 'cheerleader', 'Cheerleader', 'Give 25 likes', '📣', 'likes_given', 25, 37, 1, '2026-09-30 02:48:33', '2026-09-30 03:14:09'),
(19, 'super_supporter', 'Super Supporter', 'Give 100 likes', '🤝', 'likes_given', 100, 39, 1, '2026-09-30 02:48:33', '2026-09-30 03:14:09'),
(20, 'explorer', 'Explorer', 'Use 5 different topics', '🧭', 'topics_used', 5, 44, 1, '2026-09-30 02:48:33', '2026-09-30 03:14:09'),
(21, 'sets_3', 'Getting Organised', 'Create 3 flashcard sets', '📁', 'sets_created', 3, 1, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(22, 'sets_50', 'Librarian', 'Create 50 flashcard sets', '🏫', 'sets_created', 50, 5, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(23, 'sets_100', 'Set Legend', 'Create 100 flashcard sets', '🏰', 'sets_created', 100, 6, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(24, 'cards_25', 'Quick Writer', 'Write 25 flashcards', '📝', 'cards_created', 25, 8, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(25, 'cards_250', 'Card Factory', 'Write 250 flashcards', '🏭', 'cards_created', 250, 11, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(26, 'cards_1000', 'Thousand Cards', 'Write 1,000 flashcards', '🗃️', 'cards_created', 1000, 13, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(27, 'cards_2500', 'Encyclopedia', 'Write 2,500 flashcards', '📖', 'cards_created', 2500, 14, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(28, 'posts_5', 'Chatty', 'Share 5 posts', '💬', 'posts_created', 5, 16, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(29, 'posts_25', 'Storyteller', 'Share 25 posts', '📰', 'posts_created', 25, 18, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(30, 'posts_100', 'Voice of Ilays', 'Share 100 posts', '📢', 'posts_created', 100, 20, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(31, 'photos_5', 'Photo Notes', 'Post 5 photos', '🖼️', 'photos_posted', 5, 22, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(32, 'photos_10', 'Shutterbug', 'Post 10 photos', '📷', 'photos_posted', 10, 23, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(33, 'photos_25', 'Gallery', 'Post 25 photos', '🎞️', 'photos_posted', 25, 24, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(34, 'photos_50', 'Photographer', 'Post 50 photos', '🎥', 'photos_posted', 50, 25, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(35, 'likes_in_5', 'Noticed', 'Get 5 likes on your posts', '💌', 'likes_received', 5, 27, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(36, 'likes_in_25', 'Popular', 'Get 25 likes on your posts', '✨', 'likes_received', 25, 29, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(37, 'likes_in_250', 'Trendsetter', 'Get 250 likes on your posts', '🚀', 'likes_received', 250, 32, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(38, 'likes_in_500', 'Celebrity', 'Get 500 likes on your posts', '🌠', 'likes_received', 500, 33, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(39, 'likes_in_1000', 'Legendary', 'Get 1,000 likes on your posts', '🏆', 'likes_received', 1000, 34, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(40, 'likes_out_10', 'Encourager', 'Give 10 likes', '👍', 'likes_given', 10, 36, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(41, 'likes_out_50', 'Good Friend', 'Give 50 likes', '🫶', 'likes_given', 50, 38, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(42, 'likes_out_250', 'Big Heart', 'Give 250 likes', '💖', 'likes_given', 250, 40, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(43, 'likes_out_500', 'Heart of Gold', 'Give 500 likes', '💛', 'likes_given', 500, 41, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(44, 'topics_1', 'Tagged', 'Add a topic to a post or set', '🏷️', 'topics_used', 1, 42, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(45, 'topics_3', 'Curious', 'Use 3 different topics', '🔍', 'topics_used', 3, 43, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(46, 'topics_10', 'Well-Rounded', 'Use 10 different topics', '🌍', 'topics_used', 10, 45, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(47, 'topics_20', 'Polymath', 'Use 20 different topics', '🧠', 'topics_used', 20, 46, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(48, 'study_1', 'First Study', 'Finish your first study session', '📖', 'study_sessions', 1, 47, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(49, 'study_5', 'Warming Up', 'Finish 5 study sessions', '🌱', 'study_sessions', 5, 48, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(50, 'study_10', 'Study Buddy', 'Finish 10 study sessions', '📘', 'study_sessions', 10, 49, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(51, 'study_25', 'Dedicated', 'Finish 25 study sessions', '🎯', 'study_sessions', 25, 50, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(52, 'study_50', 'Hard Worker', 'Finish 50 study sessions', '💪', 'study_sessions', 50, 51, 1, '2026-09-30 03:14:09', '2026-09-30 03:14:09'),
(53, 'study_100', 'Scholar', 'Finish 100 study sessions', '🧑‍🎓', 'study_sessions', 100, 52, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(54, 'study_250', 'Bookworm', 'Finish 250 study sessions', '🐛', 'study_sessions', 250, 53, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(55, 'study_500', 'Mastermind', 'Finish 500 study sessions', '🦉', 'study_sessions', 500, 54, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(56, 'studied_50', 'Flash Reader', 'Study 50 cards', '⚡', 'cards_studied', 50, 55, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(57, 'studied_100', 'Card Runner', 'Study 100 cards', '🏃', 'cards_studied', 100, 56, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(58, 'studied_500', 'Card Marathon', 'Study 500 cards', '🏅', 'cards_studied', 500, 57, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(59, 'studied_1000', 'Memory Machine', 'Study 1,000 cards', '🤖', 'cards_studied', 1000, 58, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(60, 'studied_5000', 'Memory Palace', 'Study 5,000 cards', '🏯', 'cards_studied', 5000, 59, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(61, 'studied_10000', 'Unstoppable', 'Study 10,000 cards', '🌋', 'cards_studied', 10000, 60, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(62, 'streak_2', 'Back Again', 'Study 2 days in a row', '🔁', 'study_streak', 2, 61, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(63, 'streak_3', 'On a Roll', 'Study 3 days in a row', '🎲', 'study_streak', 3, 62, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(64, 'streak_7', 'Week Warrior', 'Study 7 days in a row', '🔥', 'study_streak', 7, 63, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(65, 'streak_14', 'Two-Week Streak', 'Study 14 days in a row', '☄️', 'study_streak', 14, 64, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(66, 'streak_30', 'Monthly Master', 'Study 30 days in a row', '📅', 'study_streak', 30, 65, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(67, 'streak_60', 'Iron Will', 'Study 60 days in a row', '🛡️', 'study_streak', 60, 66, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(68, 'streak_100', 'Hundred Days', 'Study 100 days in a row', '💎', 'study_streak', 100, 67, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(69, 'streak_365', 'Year of Learning', 'Study 365 days in a row', '🌞', 'study_streak', 365, 68, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(70, 'days_5', 'Regular', 'Study on 5 different days', '🗓️', 'study_days', 5, 69, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(71, 'days_10', 'Habit Forming', 'Study on 10 different days', '🔂', 'study_days', 10, 70, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(72, 'days_30', 'Committed', 'Study on 30 different days', '📆', 'study_days', 30, 71, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(73, 'days_50', 'Devoted', 'Study on 50 different days', '🕯️', 'study_days', 50, 72, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(74, 'days_100', 'Lifelong Learner', 'Study on 100 different days', '🌳', 'study_days', 100, 73, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(75, 'days_200', 'Evergreen', 'Study on 200 different days', '🌲', 'study_days', 200, 74, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(76, 'sets_studied_1', 'Opening the Book', 'Study your first set', '📕', 'sets_studied', 1, 75, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(77, 'sets_studied_5', 'Browser', 'Study 5 different sets', '📗', 'sets_studied', 5, 76, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(78, 'sets_studied_10', 'Explorer of Sets', 'Study 10 different sets', '📙', 'sets_studied', 10, 77, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(79, 'sets_studied_25', 'Well Read', 'Study 25 different sets', '📚', 'sets_studied', 25, 78, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(80, 'sets_studied_50', 'Knowledge Seeker', 'Study 50 different sets', '🔭', 'sets_studied', 50, 79, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(81, 'borrowed_1', 'Learning Together', 'Study someone else\'s set', '🤲', 'others_sets_studied', 1, 80, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(82, 'borrowed_5', 'Team Player', 'Study 5 other people\'s sets', '👥', 'others_sets_studied', 5, 81, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(83, 'borrowed_10', 'Study Circle', 'Study 10 other people\'s sets', '⭕', 'others_sets_studied', 10, 82, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(84, 'borrowed_25', 'Community Learner', 'Study 25 other people\'s sets', '🌐', 'others_sets_studied', 25, 83, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(85, 'helper_1', 'Helpful', 'Someone studied one of your sets', '🙌', 'my_sets_studied_by_others', 1, 84, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(86, 'helper_5', 'Teacher', '5 people studied your sets', '🧑‍🏫', 'my_sets_studied_by_others', 5, 85, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(87, 'helper_10', 'Mentor', '10 people studied your sets', '🎖️', 'my_sets_studied_by_others', 10, 86, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(88, 'helper_25', 'Class Hero', '25 people studied your sets', '🦸', 'my_sets_studied_by_others', 25, 87, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(89, 'helper_50', 'Inspiring', '50 people studied your sets', '💡', 'my_sets_studied_by_others', 50, 88, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(90, 'helper_100', 'Ustaad', '100 people studied your sets', '🕌', 'my_sets_studied_by_others', 100, 89, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(91, 'night_owl', 'Night Owl', 'Study after 11 pm', '🌙', 'night_sessions', 1, 90, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(92, 'night_owl_10', 'Midnight Scholar', 'Study after 11 pm, 10 times', '🌌', 'night_sessions', 10, 91, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(93, 'early_bird', 'Early Bird', 'Study between 5 and 7 am', '🐦', 'early_sessions', 1, 92, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(94, 'early_bird_10', 'Fajr Achiever', 'Study between 5 and 7 am, 10 times', '🌅', 'early_sessions', 10, 93, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(95, 'friday_1', 'Jumu\'ah Study', 'Study on a Friday', '🕋', 'friday_sessions', 1, 94, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(96, 'friday_10', 'Friday Regular', 'Study on 10 Fridays', '📿', 'friday_sessions', 10, 95, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(97, 'member_30', 'One Month In', 'Be an Ilays member for 30 days', '🎂', 'account_age_days', 30, 96, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(98, 'member_100', 'Hundred Days In', 'Be an Ilays member for 100 days', '🎈', 'account_age_days', 100, 97, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(99, 'member_365', 'Anniversary', 'Be an Ilays member for a whole year', '🎉', 'account_age_days', 365, 98, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10'),
(100, 'big_set', 'Heavyweight', 'Make a single set with 50+ cards', '🐘', 'largest_set', 50, 99, 1, '2026-09-30 03:14:10', '2026-09-30 03:14:10');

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
('ilays_cache_4af7f9edc0f545f4de769f2e9e763df919915cab', 'i:1;', 1791367391),
('ilays_cache_4af7f9edc0f545f4de769f2e9e763df919915cab:timer', 'i:1791367391;', 1791367391),
('ilays_cache_6e21fce62b88ee824118ee6f3d791d78a748f9a5', 'i:2;', 1791609847),
('ilays_cache_6e21fce62b88ee824118ee6f3d791d78a748f9a5:timer', 'i:1791609847;', 1791609847),
('ilays_cache_ad:impression:1:314', 'b:1;', 1791613404),
('ilays_cache_config:app_update', 's:175:\"{\r\n  \"minimum_version\": \"110\",\r\n  \"update_title\": \"Update Required\",\r\n  \"update_message\": \"A newer version of Ilays is available. Update to continue studying and quizzing.\"\r\n}\";', 1791610386),
('ilays_cache_config:maintenance', 's:149:\"{\r\n  \"enabled\": false,\r\n  \"title\": \"Under Maintenance\",\r\n  \"message\": \"We are currently performing scheduled maintenance. Please try again later.\"\r\n}\";', 1791610023),
('ilays_cache_config:post_max_topics', 's:1:\"3\";', 1791352278),
('ilays_cache_config:topic_max_length', 's:2:\"30\";', 1791352278),
('ilays_cache_nova_valid_license_key', 'b:1;', 1791620957),
('ilays_cache_nova.metric.active-subscriptions.no-range.UTC.no-12-hour-time.no-resource-id.24ab2434a75386e4344cacfaab326ebe', 'O:32:\"Laravel\\Nova\\Metrics\\ValueResult\":11:{s:5:\"value\";i:0;s:8:\"previous\";N;s:13:\"previousLabel\";N;s:6:\"prefix\";N;s:6:\"suffix\";N;s:16:\"suffixInflection\";b:1;s:6:\"format\";s:9:\"(0[.]00a)\";s:10:\"zeroResult\";b:1;s:8:\"copyable\";b:0;s:13:\"tooltipFormat\";s:9:\"(0[.]00a)\";s:17:\"transformCallback\";N;}', 1791617658),
('ilays_cache_nova.metric.active-users.TODAY.UTC.no-12-hour-time.no-resource-id.24ab2434a75386e4344cacfaab326ebe', 'O:32:\"Laravel\\Nova\\Metrics\\ValueResult\":11:{s:5:\"value\";d:1;s:8:\"previous\";d:0;s:13:\"previousLabel\";N;s:6:\"prefix\";N;s:6:\"suffix\";N;s:16:\"suffixInflection\";b:1;s:6:\"format\";s:9:\"(0[.]00a)\";s:10:\"zeroResult\";b:0;s:8:\"copyable\";b:0;s:13:\"tooltipFormat\";s:9:\"(0[.]00a)\";s:17:\"transformCallback\";N;}', 1791617658),
('ilays_cache_nova.metric.new-flashcards.TODAY.UTC.no-12-hour-time.no-resource-id.24ab2434a75386e4344cacfaab326ebe', 'O:32:\"Laravel\\Nova\\Metrics\\ValueResult\":11:{s:5:\"value\";d:0;s:8:\"previous\";d:0;s:13:\"previousLabel\";N;s:6:\"prefix\";N;s:6:\"suffix\";N;s:16:\"suffixInflection\";b:1;s:6:\"format\";s:9:\"(0[.]00a)\";s:10:\"zeroResult\";b:0;s:8:\"copyable\";b:0;s:13:\"tooltipFormat\";s:9:\"(0[.]00a)\";s:17:\"transformCallback\";N;}', 1791617658),
('ilays_cache_nova.metric.new-posts.TODAY.UTC.no-12-hour-time.no-resource-id.24ab2434a75386e4344cacfaab326ebe', 'O:32:\"Laravel\\Nova\\Metrics\\ValueResult\":11:{s:5:\"value\";d:0;s:8:\"previous\";d:0;s:13:\"previousLabel\";N;s:6:\"prefix\";N;s:6:\"suffix\";N;s:16:\"suffixInflection\";b:1;s:6:\"format\";s:9:\"(0[.]00a)\";s:10:\"zeroResult\";b:0;s:8:\"copyable\";b:0;s:13:\"tooltipFormat\";s:9:\"(0[.]00a)\";s:17:\"transformCallback\";N;}', 1791617658),
('ilays_cache_nova.metric.new-study-sets.TODAY.UTC.no-12-hour-time.no-resource-id.24ab2434a75386e4344cacfaab326ebe', 'O:32:\"Laravel\\Nova\\Metrics\\ValueResult\":11:{s:5:\"value\";d:0;s:8:\"previous\";d:0;s:13:\"previousLabel\";N;s:6:\"prefix\";N;s:6:\"suffix\";N;s:16:\"suffixInflection\";b:1;s:6:\"format\";s:9:\"(0[.]00a)\";s:10:\"zeroResult\";b:0;s:8:\"copyable\";b:0;s:13:\"tooltipFormat\";s:9:\"(0[.]00a)\";s:17:\"transformCallback\";N;}', 1791617658),
('ilays_cache_nova.metric.new-users.TODAY.UTC.no-12-hour-time.no-resource-id.24ab2434a75386e4344cacfaab326ebe', 'O:32:\"Laravel\\Nova\\Metrics\\ValueResult\":11:{s:5:\"value\";d:0;s:8:\"previous\";d:0;s:13:\"previousLabel\";N;s:6:\"prefix\";N;s:6:\"suffix\";N;s:16:\"suffixInflection\";b:1;s:6:\"format\";s:9:\"(0[.]00a)\";s:10:\"zeroResult\";b:0;s:8:\"copyable\";b:0;s:13:\"tooltipFormat\";s:9:\"(0[.]00a)\";s:17:\"transformCallback\";N;}', 1791617657),
('ilays_cache_nova.metric.open-support-reports.no-range.UTC.no-12-hour-time.no-resource-id.24ab2434a75386e4344cacfaab326ebe', 'O:32:\"Laravel\\Nova\\Metrics\\ValueResult\":11:{s:5:\"value\";i:0;s:8:\"previous\";N;s:13:\"previousLabel\";N;s:6:\"prefix\";N;s:6:\"suffix\";N;s:16:\"suffixInflection\";b:1;s:6:\"format\";s:9:\"(0[.]00a)\";s:10:\"zeroResult\";b:1;s:8:\"copyable\";b:0;s:13:\"tooltipFormat\";s:9:\"(0[.]00a)\";s:17:\"transformCallback\";N;}', 1791617658),
('ilays_cache_nova.metric.payments-by-status.no-range.no-timezone.no-12-hour-time.no-resource-id.24ab2434a75386e4344cacfaab326ebe', 'O:36:\"Laravel\\Nova\\Metrics\\PartitionResult\":5:{s:6:\"labels\";a:0:{}s:6:\"colors\";O:36:\"Laravel\\Nova\\Metrics\\PartitionColors\":2:{s:45:\"\0Laravel\\Nova\\Metrics\\PartitionColors\0pointer\";i:0;s:6:\"colors\";a:3:{s:4:\"paid\";s:7:\"#22c55e\";s:7:\"pending\";s:7:\"#f59e0b\";s:6:\"failed\";s:7:\"#ef4444\";}}s:5:\"value\";a:0:{}s:17:\"roundingPrecision\";i:0;s:12:\"roundingMode\";i:1;}', 1791617658),
('ilays_cache_nova.metric.pending-reports.no-range.UTC.no-12-hour-time.no-resource-id.24ab2434a75386e4344cacfaab326ebe', 'O:32:\"Laravel\\Nova\\Metrics\\ValueResult\":11:{s:5:\"value\";i:10;s:8:\"previous\";N;s:13:\"previousLabel\";N;s:6:\"prefix\";N;s:6:\"suffix\";N;s:16:\"suffixInflection\";b:1;s:6:\"format\";s:9:\"(0[.]00a)\";s:10:\"zeroResult\";b:1;s:8:\"copyable\";b:0;s:13:\"tooltipFormat\";s:9:\"(0[.]00a)\";s:17:\"transformCallback\";N;}', 1791617658),
('ilays_cache_nova.metric.posts-per-day.7.UTC.true.no-resource-id.24ab2434a75386e4344cacfaab326ebe', 'O:32:\"Laravel\\Nova\\Metrics\\TrendResult\":7:{s:5:\"value\";d:7;s:5:\"trend\";a:7:{s:15:\"October 4, 2026\";d:1;s:15:\"October 5, 2026\";d:3;s:15:\"October 6, 2026\";d:3;s:15:\"October 7, 2026\";i:0;s:15:\"October 8, 2026\";i:0;s:15:\"October 9, 2026\";i:0;s:16:\"October 10, 2026\";i:0;}s:6:\"prefix\";N;s:6:\"suffix\";N;s:16:\"suffixInflection\";b:1;s:6:\"format\";N;s:17:\"transformCallback\";N;}', 1791617658),
('ilays_cache_nova.metric.premium-users-now.no-range.UTC.no-12-hour-time.no-resource-id.24ab2434a75386e4344cacfaab326ebe', 'O:32:\"Laravel\\Nova\\Metrics\\ValueResult\":11:{s:5:\"value\";i:0;s:8:\"previous\";N;s:13:\"previousLabel\";N;s:6:\"prefix\";N;s:6:\"suffix\";N;s:16:\"suffixInflection\";b:1;s:6:\"format\";s:9:\"(0[.]00a)\";s:10:\"zeroResult\";b:1;s:8:\"copyable\";b:0;s:13:\"tooltipFormat\";s:9:\"(0[.]00a)\";s:17:\"transformCallback\";N;}', 1791617658),
('ilays_cache_nova.metric.reports-by-reason.no-range.no-timezone.no-12-hour-time.no-resource-id.24ab2434a75386e4344cacfaab326ebe', 'O:36:\"Laravel\\Nova\\Metrics\\PartitionResult\":5:{s:6:\"labels\";a:5:{s:10:\"wrong_info\";s:10:\"Wrong Info\";s:4:\"spam\";s:4:\"Spam\";s:9:\"copyright\";s:9:\"Copyright\";s:5:\"other\";s:5:\"Other\";s:13:\"inappropriate\";s:13:\"Inappropriate\";}s:6:\"colors\";O:36:\"Laravel\\Nova\\Metrics\\PartitionColors\":2:{s:45:\"\0Laravel\\Nova\\Metrics\\PartitionColors\0pointer\";i:0;s:6:\"colors\";a:0:{}}s:5:\"value\";a:5:{s:10:\"wrong_info\";d:3;s:4:\"spam\";d:1;s:9:\"copyright\";d:2;s:5:\"other\";d:2;s:13:\"inappropriate\";d:2;}s:17:\"roundingPrecision\";i:0;s:12:\"roundingMode\";i:1;}', 1791610694),
('ilays_cache_nova.metric.revenue-per-day.7.UTC.true.no-resource-id.24ab2434a75386e4344cacfaab326ebe', 'O:32:\"Laravel\\Nova\\Metrics\\TrendResult\":7:{s:5:\"value\";i:0;s:5:\"trend\";a:7:{s:15:\"October 4, 2026\";i:0;s:15:\"October 5, 2026\";i:0;s:15:\"October 6, 2026\";i:0;s:15:\"October 7, 2026\";i:0;s:15:\"October 8, 2026\";i:0;s:15:\"October 9, 2026\";i:0;s:16:\"October 10, 2026\";i:0;}s:6:\"prefix\";s:1:\"$\";s:6:\"suffix\";N;s:16:\"suffixInflection\";b:1;s:6:\"format\";N;s:17:\"transformCallback\";N;}', 1791617658),
('ilays_cache_nova.metric.revenue.TODAY.UTC.no-12-hour-time.no-resource-id.24ab2434a75386e4344cacfaab326ebe', 'O:32:\"Laravel\\Nova\\Metrics\\ValueResult\":11:{s:5:\"value\";d:0;s:8:\"previous\";d:0;s:13:\"previousLabel\";N;s:6:\"prefix\";s:1:\"$\";s:6:\"suffix\";N;s:16:\"suffixInflection\";b:1;s:6:\"format\";s:6:\"0,0.00\";s:10:\"zeroResult\";b:0;s:8:\"copyable\";b:0;s:13:\"tooltipFormat\";s:9:\"(0[.]00a)\";s:17:\"transformCallback\";N;}', 1791617658),
('ilays_cache_nova.metric.sets-per-day.7.UTC.true.no-resource-id.24ab2434a75386e4344cacfaab326ebe', 'O:32:\"Laravel\\Nova\\Metrics\\TrendResult\":7:{s:5:\"value\";d:1;s:5:\"trend\";a:7:{s:15:\"October 4, 2026\";d:1;s:15:\"October 5, 2026\";i:0;s:15:\"October 6, 2026\";i:0;s:15:\"October 7, 2026\";i:0;s:15:\"October 8, 2026\";i:0;s:15:\"October 9, 2026\";i:0;s:16:\"October 10, 2026\";i:0;}s:6:\"prefix\";N;s:6:\"suffix\";N;s:16:\"suffixInflection\";b:1;s:6:\"format\";N;s:17:\"transformCallback\";N;}', 1791617658),
('ilays_cache_nova.metric.sign-ups-per-day.7.UTC.true.no-resource-id.24ab2434a75386e4344cacfaab326ebe', 'O:32:\"Laravel\\Nova\\Metrics\\TrendResult\":7:{s:5:\"value\";d:1;s:5:\"trend\";a:7:{s:15:\"October 4, 2026\";i:0;s:15:\"October 5, 2026\";i:0;s:15:\"October 6, 2026\";d:1;s:15:\"October 7, 2026\";i:0;s:15:\"October 8, 2026\";i:0;s:15:\"October 9, 2026\";i:0;s:16:\"October 10, 2026\";i:0;}s:6:\"prefix\";N;s:6:\"suffix\";N;s:16:\"suffixInflection\";b:1;s:6:\"format\";N;s:17:\"transformCallback\";N;}', 1791617658),
('ilays_cache_nova.metric.top-topics-posts-sets.no-range.no-timezone.no-12-hour-time.no-resource-id.24ab2434a75386e4344cacfaab326ebe', 'O:36:\"Laravel\\Nova\\Metrics\\PartitionResult\":5:{s:6:\"labels\";a:0:{}s:6:\"colors\";O:36:\"Laravel\\Nova\\Metrics\\PartitionColors\":2:{s:45:\"\0Laravel\\Nova\\Metrics\\PartitionColors\0pointer\";i:0;s:6:\"colors\";a:0:{}}s:5:\"value\";a:8:{s:11:\"Past Papers\";d:15;s:13:\"National Exam\";d:13;s:8:\"Revision\";d:12;s:6:\"Form 4\";d:11;s:9:\"Chemistry\";d:10;s:15:\"Islamic Studies\";d:10;s:7:\"History\";d:10;s:9:\"Exam Tips\";d:10;}s:17:\"roundingPrecision\";i:0;s:12:\"roundingMode\";i:1;}', 1791617659),
('ilays_cache_nova.metric.users-by-level.no-range.no-timezone.no-12-hour-time.no-resource-id.24ab2434a75386e4344cacfaab326ebe', 'O:36:\"Laravel\\Nova\\Metrics\\PartitionResult\":5:{s:6:\"labels\";a:7:{s:0:\"\";s:7:\"Not set\";s:5:\"form4\";s:6:\"Form 4\";s:5:\"other\";s:14:\"Something else\";s:10:\"university\";s:10:\"University\";s:5:\"form3\";s:6:\"Form 3\";s:5:\"form1\";s:6:\"Form 1\";s:5:\"form2\";s:6:\"Form 2\";}s:6:\"colors\";O:36:\"Laravel\\Nova\\Metrics\\PartitionColors\":2:{s:45:\"\0Laravel\\Nova\\Metrics\\PartitionColors\0pointer\";i:0;s:6:\"colors\";a:0:{}}s:5:\"value\";a:7:{s:0:\"\";d:2;s:5:\"form4\";d:12;s:5:\"other\";d:4;s:10:\"university\";d:4;s:5:\"form3\";d:4;s:5:\"form1\";d:4;s:5:\"form2\";d:3;}s:17:\"roundingPrecision\";i:0;s:12:\"roundingMode\";i:1;}', 1791617665);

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
(9, 'sets_enabled', '1', 'Show flashcard sets in the app: 1 = on, 0 = off (hides sets in the feed, home games and rows, library, profiles, search and the create button).', '2026-10-10 02:51:16', '2026-10-10 02:51:16');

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
(1, 1, 'Nucleus', 'Controls the cell and contains DNA', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(2, 1, 'Mitochondria', 'Releases energy through respiration', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(3, 1, 'Ribosome', 'Makes proteins', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(4, 1, 'Cell membrane', 'Controls what enters and leaves the cell', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(5, 1, 'Chloroplast', 'Site of photosynthesis in plant cells', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(6, 1, 'Cell wall', 'Made of cellulose; supports plant cells', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(7, 1, 'Vacuole', 'Stores cell sap in plant cells', NULL, 6, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(8, 2, 'H', 'Hydrogen', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(9, 2, 'He', 'Helium', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(10, 2, 'Li', 'Lithium', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(11, 2, 'C', 'Carbon', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(12, 2, 'N', 'Nitrogen', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(13, 2, 'O', 'Oxygen', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(14, 2, 'Na', 'Sodium', NULL, 6, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(15, 2, 'Mg', 'Magnesium', NULL, 7, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(16, 2, 'Cl', 'Chlorine', NULL, 8, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(17, 2, 'Ca', 'Calcium', NULL, 9, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(18, 2, 'K', 'Potassium', NULL, 10, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(19, 2, 'S', 'Sulfur', NULL, 11, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(20, 3, 'Speed', 'Distance ÷ time', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(21, 3, 'Force', 'Mass × acceleration', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(22, 3, 'Density', 'Mass ÷ volume', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(23, 3, 'Work done', 'Force × distance', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(24, 3, 'Power', 'Work ÷ time', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(25, 3, 'Ohm\'s law', 'V = I × R', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(26, 3, 'Pressure', 'Force ÷ area', NULL, 6, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(27, 3, 'Kinetic energy', '½ × m × v²', NULL, 7, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(28, 4, '1 July 1960', 'Independence and union of the north and south', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(29, 4, '26 June 1960', 'British Somaliland gains independence', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(30, 4, '1972', 'Somali script officially adopted (Latin alphabet)', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(31, 4, 'Mogadishu', 'Capital city of Somalia', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(32, 4, 'Aden Abdulle Osman', 'First President of Somalia', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(33, 4, 'Somali Youth League', 'Leading independence movement, founded 1943', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(34, 5, 'Abundant', 'Existing in large quantities', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(35, 5, 'Reluctant', 'Unwilling and hesitant', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(36, 5, 'Diligent', 'Hard-working and careful', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(37, 5, 'Ambiguous', 'Having more than one meaning', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(38, 5, 'Resilient', 'Able to recover quickly', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(39, 5, 'Meticulous', 'Showing great attention to detail', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(40, 5, 'Candid', 'Truthful and straightforward', NULL, 6, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(41, 5, 'Inevitable', 'Certain to happen', NULL, 7, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(42, 6, 'Climate', 'Average weather over a long period', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(43, 6, 'Humidity', 'Amount of water vapour in the air', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(44, 6, 'Monsoon', 'Seasonal wind bringing heavy rain', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(45, 6, 'Drought', 'Long period with little or no rain', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(46, 6, 'Isotherm', 'Line joining places of equal temperature', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(47, 6, 'Precipitation', 'Rain, snow, sleet or hail', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(48, 7, 'a² − b²', '(a + b)(a − b)', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(49, 7, '(a + b)²', 'a² + 2ab + b²', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(50, 7, 'aᵐ × aⁿ', 'aᵐ⁺ⁿ', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(51, 7, 'aᵐ ÷ aⁿ', 'aᵐ⁻ⁿ', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(52, 7, 'a⁰', '1', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(53, 7, 'Quadratic formula', 'x = (−b ± √(b² − 4ac)) / 2a', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(54, 8, 'Heart', 'Pumps blood around the body', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(55, 8, 'Lungs', 'Site of gas exchange', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(56, 8, 'Kidneys', 'Filter blood and make urine', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(57, 8, 'Liver', 'Breaks down toxins and makes bile', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(58, 8, 'Small intestine', 'Absorbs digested food', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(59, 8, 'Brain', 'Controls the nervous system', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(60, 9, 'Shahada', 'Declaration of faith', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(61, 9, 'Salah', 'Five daily prayers', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(62, 9, 'Zakat', 'Giving to those in need', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(63, 9, 'Sawm', 'Fasting in Ramadan', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(64, 9, 'Hajj', 'Pilgrimage to Makkah', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(65, 10, 'Acid', 'pH below 7; turns blue litmus red', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(66, 10, 'Base', 'pH above 7; turns red litmus blue', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(67, 10, 'Neutralisation', 'Acid + base → salt + water', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(68, 10, 'Indicator', 'Substance that changes colour with pH', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(69, 10, 'Hydrochloric acid', 'HCl', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(70, 10, 'Sodium hydroxide', 'NaOH', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(71, 11, 'Profit', 'Revenue minus costs', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(72, 11, 'Capital', 'Money used to start a business', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(73, 11, 'Invoice', 'Bill sent to a customer', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(74, 11, 'Wholesaler', 'Buys in bulk and sells to retailers', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(75, 11, 'Inflation', 'General rise in prices over time', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(76, 11, 'Budget', 'Plan of income and spending', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(77, 12, 'Reflection', 'Light bouncing off a surface', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(78, 12, 'Refraction', 'Bending of light between materials', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(79, 12, 'Focal length', 'Distance from lens to focal point', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(80, 12, 'Convex lens', 'Converges light rays', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(81, 12, 'Concave lens', 'Diverges light rays', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(82, 12, 'Speed of light', '3 × 10⁸ m/s', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(83, 13, 'Marhaban', 'Hello', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(84, 13, 'Shukran', 'Thank you', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(85, 13, 'Kitab', 'Book', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(86, 13, 'Madrasa', 'School', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(87, 13, 'Qalam', 'Pen', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(88, 13, 'Ma\'a salama', 'Goodbye', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(89, 14, 'CPU', 'Processes instructions; the brain of the computer', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(90, 14, 'RAM', 'Temporary memory used while running programs', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(91, 14, 'Operating system', 'Software that manages the computer', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(92, 14, 'Input device', 'Keyboard, mouse, scanner', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(93, 14, 'Output device', 'Monitor, printer, speakers', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(94, 14, 'Hard drive', 'Permanent storage for files', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(95, 15, 'Photosynthesis', 'Plants make glucose using light', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(96, 15, 'Chlorophyll', 'Green pigment that absorbs light', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(97, 15, 'Word equation', 'Carbon dioxide + water → glucose + oxygen', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(98, 15, 'Stomata', 'Pores in leaves for gas exchange', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(99, 15, 'Limiting factor', 'Light, CO₂ or temperature', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(100, 16, 'Newton\'s 1st law', 'An object stays at rest or moves steadily unless a force acts', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(101, 16, 'Newton\'s 2nd law', 'F = m × a', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(102, 16, 'Newton\'s 3rd law', 'Every action has an equal and opposite reaction', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(103, 16, 'Velocity', 'Speed in a given direction', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(104, 16, 'Acceleration', 'Change in velocity ÷ time', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(105, 16, 'Friction', 'Force that opposes motion', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(106, 17, 'Area of a circle', 'πr²', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(107, 17, 'Circumference', '2πr', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(108, 17, 'Area of a triangle', '½ × base × height', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(109, 17, 'Angles in a triangle', 'Add up to 180°', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(110, 17, 'Pythagoras', 'a² + b² = c²', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(111, 17, 'Right angle', 'Exactly 90°', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(112, 18, 'Nairobi', 'Capital of Kenya', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(113, 18, 'Addis Ababa', 'Capital of Ethiopia', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(114, 18, 'Djibouti', 'Capital of Djibouti', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(115, 18, 'Nile', 'Longest river in Africa', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(116, 18, 'Sahara', 'Largest hot desert in the world', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(117, 18, 'Kilimanjaro', 'Highest mountain in Africa', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(118, 19, 'Magac', 'Noun', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(119, 19, 'Fal', 'Verb', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(120, 19, 'Tilmaame', 'Adjective', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(121, 19, 'Magac-u-yaal', 'Pronoun', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(122, 19, 'Weer', 'Sentence', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(123, 20, 'Current', 'Flow of charge, measured in amps', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(124, 20, 'Voltage', 'Potential difference, measured in volts', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(125, 20, 'Resistance', 'Opposition to current, measured in ohms', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(126, 20, 'Series circuit', 'One path for current', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(127, 20, 'Parallel circuit', 'More than one path for current', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(128, 20, 'Fuse', 'Melts to protect a circuit', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(129, 21, 'DNA', 'Molecule that carries genetic information', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(130, 21, 'Gene', 'Section of DNA coding for a protein', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(131, 21, 'Allele', 'Different version of a gene', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(132, 21, 'Dominant', 'Allele expressed with one copy', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(133, 21, 'Recessive', 'Allele expressed only with two copies', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(134, 21, 'Chromosome', 'Long coiled strand of DNA', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(135, 22, 'Mean', 'Sum of values ÷ number of values', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(136, 22, 'Median', 'Middle value when ordered', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(137, 22, 'Mode', 'Most common value', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(138, 22, 'Range', 'Largest minus smallest value', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(139, 22, 'Probability', 'Chance of an event, from 0 to 1', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(140, 23, '1939', 'War begins in Europe', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(141, 23, '1945', 'War ends', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(142, 23, 'Allies', 'UK, USA, USSR and others', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(143, 23, 'Axis', 'Germany, Italy and Japan', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(144, 23, 'United Nations', 'Founded in 1945 to keep peace', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(145, 24, 'Ionic bond', 'Transfer of electrons between atoms', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(146, 24, 'Covalent bond', 'Sharing of electrons', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(147, 24, 'Metallic bond', 'Sea of delocalised electrons', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(148, 24, 'Ion', 'Atom that has gained or lost electrons', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(149, 24, 'Molecule', 'Two or more atoms bonded together', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(150, 25, 'Ecosystem', 'Living things and their environment', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(151, 25, 'Producer', 'Makes its own food, e.g. plants', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(152, 25, 'Consumer', 'Eats other organisms', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(153, 25, 'Decomposer', 'Breaks down dead material', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(154, 25, 'Food chain', 'Shows who eats whom', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(155, 25, 'Habitat', 'Where an organism lives', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(156, 26, 'Asset', 'Something the business owns', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(157, 26, 'Liability', 'Something the business owes', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(158, 26, 'Debit', 'Left side of an account', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(159, 26, 'Credit', 'Right side of an account', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(160, 26, 'Balance sheet', 'Shows assets, liabilities and capital', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(161, 27, 'Noun', 'Name of a person, place or thing', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(162, 27, 'Verb', 'Action or state word', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(163, 27, 'Adverb', 'Describes a verb', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(164, 27, 'Preposition', 'Shows position, e.g. on, under', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(165, 27, 'Past perfect', 'had + past participle', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(166, 27, 'Conjunction', 'Joins clauses, e.g. and, but', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(167, 28, 'Year of the Elephant', 'Year of the Prophet’s ﷺ birth', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(168, 28, 'Hijrah', 'Migration from Makkah to Madinah', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(169, 28, 'Badr', 'First major battle, 2 AH', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(170, 28, 'Treaty of Hudaybiyyah', 'Peace treaty with Quraysh, 6 AH', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(171, 28, 'Conquest of Makkah', '8 AH', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(172, 29, 'Ribosome', 'Makes proteins', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(173, 29, 'Nucleus', 'Controls the cell and contains DNA', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(174, 29, 'Mitochondria', 'Releases energy through respiration', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(175, 29, 'Cell wall', 'Made of cellulose; supports plant cells', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(176, 29, 'Vacuole', 'Stores cell sap in plant cells', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(177, 30, 'Na', 'Sodium', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(178, 30, 'S', 'Sulfur', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(179, 30, 'Li', 'Lithium', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(180, 30, 'H', 'Hydrogen', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(181, 30, 'N', 'Nitrogen', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(182, 30, 'K', 'Potassium', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(183, 30, 'Cl', 'Chlorine', NULL, 6, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(184, 30, 'Mg', 'Magnesium', NULL, 7, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(185, 30, 'Ca', 'Calcium', NULL, 8, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(186, 30, 'He', 'Helium', NULL, 9, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(187, 31, 'Pressure', 'Force ÷ area', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(188, 31, 'Kinetic energy', '½ × m × v²', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(189, 31, 'Density', 'Mass ÷ volume', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(190, 31, 'Speed', 'Distance ÷ time', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(191, 31, 'Work done', 'Force × distance', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(192, 31, 'Ohm\'s law', 'V = I × R', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(193, 32, 'Somali Youth League', 'Leading independence movement, founded 1943', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(194, 32, 'Mogadishu', 'Capital city of Somalia', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(195, 32, 'Aden Abdulle Osman', 'First President of Somalia', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(196, 32, '26 June 1960', 'British Somaliland gains independence', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(197, 33, 'Inevitable', 'Certain to happen', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(198, 33, 'Reluctant', 'Unwilling and hesitant', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(199, 33, 'Candid', 'Truthful and straightforward', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(200, 33, 'Resilient', 'Able to recover quickly', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(201, 33, 'Abundant', 'Existing in large quantities', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(202, 33, 'Ambiguous', 'Having more than one meaning', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(203, 34, 'Climate', 'Average weather over a long period', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(204, 34, 'Monsoon', 'Seasonal wind bringing heavy rain', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(205, 34, 'Drought', 'Long period with little or no rain', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(206, 34, 'Isotherm', 'Line joining places of equal temperature', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(207, 35, 'Quadratic formula', 'x = (−b ± √(b² − 4ac)) / 2a', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(208, 35, 'a² − b²', '(a + b)(a − b)', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(209, 35, 'aᵐ × aⁿ', 'aᵐ⁺ⁿ', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(210, 35, '(a + b)²', 'a² + 2ab + b²', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(211, 36, 'Kidneys', 'Filter blood and make urine', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(212, 36, 'Heart', 'Pumps blood around the body', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(213, 36, 'Brain', 'Controls the nervous system', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(214, 36, 'Liver', 'Breaks down toxins and makes bile', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(215, 37, 'Salah', 'Five daily prayers', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(216, 37, 'Shahada', 'Declaration of faith', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(217, 37, 'Zakat', 'Giving to those in need', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(218, 37, 'Hajj', 'Pilgrimage to Makkah', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(219, 38, 'Base', 'pH above 7; turns red litmus blue', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(220, 38, 'Hydrochloric acid', 'HCl', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(221, 38, 'Neutralisation', 'Acid + base → salt + water', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(222, 38, 'Acid', 'pH below 7; turns blue litmus red', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(223, 39, 'Capital', 'Money used to start a business', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(224, 39, 'Profit', 'Revenue minus costs', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(225, 39, 'Budget', 'Plan of income and spending', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(226, 39, 'Wholesaler', 'Buys in bulk and sells to retailers', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(227, 40, 'Convex lens', 'Converges light rays', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(228, 40, 'Focal length', 'Distance from lens to focal point', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(229, 40, 'Refraction', 'Bending of light between materials', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(230, 40, 'Reflection', 'Light bouncing off a surface', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(231, 41, 'Madrasa', 'School', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(232, 41, 'Marhaban', 'Hello', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(233, 41, 'Kitab', 'Book', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(234, 41, 'Qalam', 'Pen', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(235, 42, 'Output device', 'Monitor, printer, speakers', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(236, 42, 'Hard drive', 'Permanent storage for files', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(237, 42, 'Input device', 'Keyboard, mouse, scanner', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(238, 42, 'RAM', 'Temporary memory used while running programs', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(239, 43, 'Word equation', 'Carbon dioxide + water → glucose + oxygen', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(240, 43, 'Stomata', 'Pores in leaves for gas exchange', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(241, 43, 'Chlorophyll', 'Green pigment that absorbs light', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(242, 43, 'Photosynthesis', 'Plants make glucose using light', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(243, 44, 'Newton\'s 3rd law', 'Every action has an equal and opposite reaction', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(244, 44, 'Friction', 'Force that opposes motion', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(245, 44, 'Newton\'s 1st law', 'An object stays at rest or moves steadily unless a force acts', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(246, 44, 'Newton\'s 2nd law', 'F = m × a', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(247, 45, 'Area of a triangle', '½ × base × height', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(248, 45, 'Angles in a triangle', 'Add up to 180°', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(249, 45, 'Right angle', 'Exactly 90°', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(250, 45, 'Circumference', '2πr', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(251, 46, 'Djibouti', 'Capital of Djibouti', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(252, 46, 'Kilimanjaro', 'Highest mountain in Africa', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(253, 46, 'Sahara', 'Largest hot desert in the world', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(254, 46, 'Nairobi', 'Capital of Kenya', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(255, 47, 'Tilmaame', 'Adjective', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(256, 47, 'Magac-u-yaal', 'Pronoun', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(257, 47, 'Weer', 'Sentence', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(258, 47, 'Magac', 'Noun', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(259, 48, 'Voltage', 'Potential difference, measured in volts', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(260, 48, 'Fuse', 'Melts to protect a circuit', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(261, 48, 'Parallel circuit', 'More than one path for current', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(262, 48, 'Series circuit', 'One path for current', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(263, 49, 'DNA', 'Molecule that carries genetic information', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(264, 49, 'Dominant', 'Allele expressed with one copy', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(265, 49, 'Recessive', 'Allele expressed only with two copies', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(266, 49, 'Chromosome', 'Long coiled strand of DNA', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(267, 50, 'Mean', 'Sum of values ÷ number of values', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(268, 50, 'Mode', 'Most common value', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(269, 50, 'Probability', 'Chance of an event, from 0 to 1', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(270, 50, 'Range', 'Largest minus smallest value', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(271, 51, 'Axis', 'Germany, Italy and Japan', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(272, 51, '1939', 'War begins in Europe', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(273, 51, '1945', 'War ends', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(274, 51, 'Allies', 'UK, USA, USSR and others', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(275, 52, 'Ion', 'Atom that has gained or lost electrons', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(276, 52, 'Molecule', 'Two or more atoms bonded together', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(277, 52, 'Ionic bond', 'Transfer of electrons between atoms', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(278, 52, 'Covalent bond', 'Sharing of electrons', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(279, 53, 'Decomposer', 'Breaks down dead material', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(280, 53, 'Habitat', 'Where an organism lives', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(281, 53, 'Food chain', 'Shows who eats whom', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(282, 53, 'Producer', 'Makes its own food, e.g. plants', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(283, 54, 'Liability', 'Something the business owes', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(284, 54, 'Balance sheet', 'Shows assets, liabilities and capital', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(285, 54, 'Debit', 'Left side of an account', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(286, 54, 'Asset', 'Something the business owns', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(287, 55, 'Adverb', 'Describes a verb', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(288, 55, 'Past perfect', 'had + past participle', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(289, 55, 'Preposition', 'Shows position, e.g. on, under', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(290, 55, 'Noun', 'Name of a person, place or thing', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(291, 56, 'Treaty of Hudaybiyyah', 'Peace treaty with Quraysh, 6 AH', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(292, 56, 'Year of the Elephant', 'Year of the Prophet’s ﷺ birth', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(293, 56, 'Hijrah', 'Migration from Makkah to Madinah', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(294, 56, 'Badr', 'First major battle, 2 AH', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(295, 57, 'Nucleus', 'Controls the cell and contains DNA', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(296, 57, 'Mitochondria', 'Releases energy through respiration', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(297, 57, 'Ribosome', 'Makes proteins', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(298, 57, 'Cell membrane', 'Controls what enters and leaves the cell', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(299, 57, 'Chloroplast', 'Site of photosynthesis in plant cells', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(300, 57, 'Cell wall', 'Made of cellulose; supports plant cells', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(301, 57, 'Vacuole', 'Stores cell sap in plant cells', NULL, 6, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(302, 58, 'H1', 'Hydrogen', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 02:41:18'),
(303, 58, 'He', 'Helium', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 02:41:18'),
(304, 58, 'Li', 'Lithium', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 02:41:18'),
(305, 58, 'C', 'Carbon', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 02:41:18'),
(306, 58, 'N', 'Nitrogen', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 02:41:18'),
(307, 58, 'O', 'Oxygen', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 02:41:18'),
(308, 58, 'Na', 'Sodium', NULL, 6, '2026-10-07 01:55:17', '2026-10-07 02:41:18'),
(309, 58, 'Mg', 'Magnesium', NULL, 7, '2026-10-07 01:55:17', '2026-10-07 02:41:18'),
(310, 58, 'Cl', 'Chlorine', NULL, 8, '2026-10-07 01:55:17', '2026-10-07 02:41:18'),
(311, 58, 'Ca', 'Calcium', NULL, 9, '2026-10-07 01:55:17', '2026-10-07 02:41:18'),
(312, 58, 'K', 'Potassium', NULL, 10, '2026-10-07 01:55:17', '2026-10-07 02:41:18'),
(313, 58, 'S', 'Sulfur', NULL, 11, '2026-10-07 01:55:17', '2026-10-07 02:41:18'),
(314, 59, 'Speed', 'Distance ÷ time', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(315, 59, 'Force', 'Mass × acceleration', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(316, 59, 'Density', 'Mass ÷ volume', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(317, 59, 'Work done', 'Force × distance', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(318, 59, 'Power', 'Work ÷ time', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(319, 59, 'Ohm\'s law', 'V = I × R', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(320, 59, 'Pressure', 'Force ÷ area', NULL, 6, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(321, 59, 'Kinetic energy', '½ × m × v²', NULL, 7, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(322, 60, '1 July 1960', 'Independence and union of the north and south', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(323, 60, '26 June 1960', 'British Somaliland gains independence', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(324, 60, '1972', 'Somali script officially adopted (Latin alphabet)', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(325, 60, 'Mogadishu', 'Capital city of Somalia', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(326, 60, 'Aden Abdulle Osman', 'First President of Somalia', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(327, 60, 'Somali Youth League', 'Leading independence movement, founded 1943', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(328, 61, 'Abundant', 'Existing in large quantities', NULL, 0, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(329, 61, 'Reluctant', 'Unwilling and hesitant', NULL, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(330, 61, 'Diligent', 'Hard-working and careful', NULL, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(331, 61, 'Ambiguous', 'Having more than one meaning', NULL, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(332, 61, 'Resilient', 'Able to recover quickly', NULL, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(333, 61, 'Meticulous', 'Showing great attention to detail', NULL, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(334, 61, 'Candid', 'Truthful and straightforward', NULL, 6, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(335, 61, 'Inevitable', 'Certain to happen', NULL, 7, '2026-10-07 01:55:17', '2026-10-07 01:55:17');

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
(1, 314, 158, '2026-10-05 17:56:31', '2026-10-05 17:56:31'),
(2, 314, 319, '2026-10-05 16:56:31', '2026-10-05 16:56:31'),
(3, 314, 312, '2026-09-30 17:56:31', '2026-09-30 17:56:31'),
(4, 314, 157, '2026-09-30 12:56:31', '2026-09-30 12:56:31'),
(5, 314, 304, '2026-09-30 13:56:31', '2026-09-30 13:56:31'),
(6, 314, 317, '2026-10-06 17:56:31', '2026-10-06 17:56:31');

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
(1, 314, 299, 'mastered', 2, 0, '2026-10-04 23:26:31', '2026-10-06 23:26:31'),
(2, 314, 298, 'mastered', 4, 0, '2026-10-06 23:49:31', '2026-10-06 23:49:31'),
(3, 314, 300, 'mastered', 4, 0, '2026-10-04 23:29:31', '2026-10-06 23:29:31'),
(4, 314, 295, 'mastered', 2, 0, '2026-10-03 23:32:31', '2026-10-06 23:32:31'),
(5, 314, 301, 'mastered', 2, 0, '2026-10-04 23:37:31', '2026-10-06 23:37:31'),
(6, 314, 297, 'mastered', 5, 1, '2026-10-05 23:30:31', '2026-10-06 23:30:31'),
(7, 314, 296, 'learning', 0, 1, '2026-10-05 23:38:31', '2026-10-06 23:38:31'),
(8, 314, 306, 'mastered', 2, 0, '2026-10-03 00:45:31', '2026-10-06 00:45:31'),
(9, 314, 307, 'mastered', 2, 1, '2026-10-06 00:35:31', '2026-10-06 00:35:31'),
(10, 314, 313, 'mastered', 4, 0, '2026-10-06 00:35:31', '2026-10-06 00:35:31'),
(11, 314, 308, 'mastered', 2, 1, '2026-10-05 00:38:31', '2026-10-06 00:38:31'),
(12, 314, 302, 'mastered', 4, 1, '2026-10-06 00:33:31', '2026-10-06 00:33:31'),
(13, 314, 303, 'learning', 0, 3, '2026-10-04 00:56:31', '2026-10-06 00:56:31'),
(14, 314, 311, 'learning', 1, 1, '2026-10-06 00:34:31', '2026-10-06 00:34:31'),
(15, 314, 305, 'learning', 0, 3, '2026-10-04 00:43:31', '2026-10-06 00:43:31'),
(16, 314, 310, 'learning', 1, 3, '2026-10-05 00:45:31', '2026-10-06 00:45:31'),
(17, 314, 319, 'mastered', 5, 0, '2026-10-03 00:54:31', '2026-10-07 02:11:13'),
(18, 314, 316, 'mastered', 3, 2, '2026-10-04 00:43:31', '2026-10-07 02:11:13'),
(19, 314, 320, 'mastered', 2, 2, '2026-10-04 00:51:31', '2026-10-07 02:11:13'),
(20, 314, 156, 'mastered', 6, 1, '2026-09-30 22:49:31', '2026-10-07 02:17:22'),
(21, 314, 158, 'mastered', 4, 1, '2026-09-30 22:45:31', '2026-10-07 02:17:22'),
(22, 314, 159, 'mastered', 5, 1, '2026-10-03 22:27:31', '2026-10-07 02:17:22'),
(23, 314, 157, 'mastered', 3, 2, '2026-10-01 22:48:31', '2026-10-07 02:17:22'),
(24, 314, 107, 'mastered', 5, 0, '2026-09-29 21:51:31', '2026-10-02 21:51:31'),
(25, 314, 110, 'learning', 0, 1, '2026-09-29 21:31:31', '2026-10-02 21:31:31'),
(26, 314, 108, 'learning', 0, 2, '2026-10-02 21:46:31', '2026-10-02 21:46:31'),
(27, 345, 51, 'mastered', 2, 0, '2026-09-16 07:50:31', '2026-09-17 07:50:31'),
(28, 345, 49, 'mastered', 5, 1, '2026-09-15 07:45:31', '2026-09-17 07:45:31'),
(29, 345, 48, 'learning', 1, 1, '2026-09-15 07:31:31', '2026-09-17 07:31:31'),
(30, 345, 108, 'mastered', 2, 1, '2026-10-03 14:47:31', '2026-10-06 14:47:31'),
(31, 345, 107, 'mastered', 2, 1, '2026-10-03 14:52:31', '2026-10-06 14:52:31'),
(32, 345, 106, 'mastered', 4, 0, '2026-10-04 14:26:31', '2026-10-06 14:26:31'),
(33, 345, 110, 'mastered', 5, 0, '2026-10-06 14:29:31', '2026-10-06 14:29:31'),
(34, 345, 111, 'learning', 0, 2, '2026-10-06 14:56:31', '2026-10-06 14:56:31'),
(35, 345, 266, 'mastered', 5, 0, '2026-09-18 18:45:31', '2026-09-18 18:45:31'),
(36, 345, 263, 'learning', 0, 1, '2026-09-15 18:54:31', '2026-09-18 18:54:31'),
(37, 346, 32, 'mastered', 2, 0, '2026-09-27 23:27:31', '2026-09-30 23:27:31'),
(38, 346, 31, 'mastered', 4, 0, '2026-09-30 23:36:31', '2026-09-30 23:36:31'),
(39, 346, 33, 'mastered', 3, 1, '2026-09-27 23:26:31', '2026-09-30 23:26:31'),
(40, 346, 29, 'mastered', 2, 0, '2026-09-29 23:45:31', '2026-09-30 23:45:31'),
(41, 346, 30, 'learning', 0, 2, '2026-09-29 23:43:31', '2026-09-30 23:43:31'),
(42, 346, 157, 'mastered', 4, 0, '2026-09-21 06:53:31', '2026-09-21 06:53:31'),
(43, 346, 159, 'learning', 1, 3, '2026-09-20 06:46:31', '2026-09-21 06:46:31'),
(44, 346, 156, 'learning', 1, 2, '2026-09-18 06:48:31', '2026-09-21 06:48:31'),
(45, 346, 283, 'mastered', 3, 0, '2026-09-18 04:51:31', '2026-09-19 04:51:31'),
(46, 346, 284, 'mastered', 2, 0, '2026-09-19 04:32:31', '2026-09-19 04:32:31'),
(47, 346, 286, 'learning', 1, 2, '2026-09-19 04:29:31', '2026-09-19 04:29:31'),
(48, 347, 240, 'mastered', 5, 0, '2026-09-24 02:52:31', '2026-09-24 02:52:31'),
(49, 347, 242, 'mastered', 2, 1, '2026-09-24 02:56:31', '2026-09-24 02:56:31'),
(50, 347, 241, 'learning', 1, 2, '2026-09-23 02:32:31', '2026-09-24 02:32:31'),
(51, 347, 245, 'mastered', 2, 0, '2026-10-04 22:29:31', '2026-10-04 22:29:31'),
(52, 347, 244, 'mastered', 5, 1, '2026-10-04 22:50:31', '2026-10-04 22:50:31'),
(53, 347, 246, 'mastered', 5, 1, '2026-10-04 22:27:31', '2026-10-04 22:27:31'),
(54, 347, 243, 'learning', 1, 2, '2026-10-01 22:48:31', '2026-10-04 22:48:31'),
(55, 348, 103, 'mastered', 3, 0, '2026-10-02 17:50:31', '2026-10-05 17:50:31'),
(56, 348, 104, 'mastered', 2, 0, '2026-10-05 17:40:31', '2026-10-05 17:40:31'),
(57, 348, 102, 'mastered', 2, 1, '2026-10-05 17:34:31', '2026-10-05 17:34:31'),
(58, 348, 100, 'mastered', 2, 0, '2026-10-04 17:44:31', '2026-10-05 17:44:31'),
(59, 348, 101, 'learning', 1, 3, '2026-10-02 17:28:31', '2026-10-05 17:28:31'),
(60, 348, 170, 'mastered', 4, 1, '2026-10-06 17:32:31', '2026-10-06 17:32:31'),
(61, 348, 168, 'mastered', 4, 0, '2026-10-04 17:54:31', '2026-10-06 17:54:31'),
(62, 348, 167, 'mastered', 5, 1, '2026-10-04 17:37:31', '2026-10-06 17:37:31'),
(63, 348, 169, 'learning', 1, 3, '2026-10-06 17:47:31', '2026-10-06 17:47:31'),
(64, 348, 253, 'mastered', 3, 0, '2026-09-18 08:28:31', '2026-09-21 08:28:31'),
(65, 348, 251, 'mastered', 3, 1, '2026-09-20 08:33:31', '2026-09-21 08:33:31'),
(66, 348, 254, 'mastered', 3, 1, '2026-09-18 08:52:31', '2026-09-21 08:52:31'),
(67, 348, 252, 'learning', 1, 3, '2026-09-20 08:26:31', '2026-09-21 08:26:31'),
(68, 349, 139, 'mastered', 2, 0, '2026-09-15 23:39:31', '2026-09-16 23:39:31'),
(69, 349, 135, 'mastered', 2, 1, '2026-09-16 23:29:31', '2026-09-16 23:29:31'),
(70, 349, 136, 'learning', 1, 3, '2026-09-16 23:43:31', '2026-09-16 23:43:31'),
(71, 350, 260, 'mastered', 5, 1, '2026-09-26 19:45:31', '2026-09-28 19:45:31'),
(72, 350, 261, 'mastered', 2, 1, '2026-09-27 19:34:31', '2026-09-28 19:34:31'),
(73, 350, 259, 'learning', 0, 3, '2026-09-28 19:27:31', '2026-09-28 19:27:31'),
(74, 350, 271, 'mastered', 5, 1, '2026-10-01 00:36:31', '2026-10-01 00:36:31'),
(75, 350, 272, 'learning', 0, 3, '2026-09-30 00:37:31', '2026-10-01 00:37:31'),
(76, 350, 327, 'mastered', 4, 1, '2026-09-23 20:26:31', '2026-09-23 20:26:31'),
(77, 350, 322, 'learning', 0, 1, '2026-09-23 20:35:31', '2026-09-23 20:35:31'),
(78, 350, 323, 'learning', 0, 3, '2026-09-23 20:35:31', '2026-09-23 20:35:31'),
(79, 351, 75, 'mastered', 2, 0, '2026-09-18 08:47:31', '2026-09-18 08:47:31'),
(80, 351, 76, 'mastered', 4, 1, '2026-09-18 08:32:31', '2026-09-18 08:32:31'),
(81, 351, 72, 'learning', 0, 2, '2026-09-16 08:36:31', '2026-09-18 08:36:31'),
(82, 352, 116, 'mastered', 5, 1, '2026-09-20 05:34:31', '2026-09-22 05:34:31'),
(83, 352, 114, 'mastered', 2, 1, '2026-09-20 05:49:31', '2026-09-22 05:49:31'),
(84, 352, 113, 'mastered', 4, 1, '2026-09-19 05:47:31', '2026-09-22 05:47:31'),
(85, 352, 115, 'mastered', 5, 0, '2026-09-22 05:41:31', '2026-09-22 05:41:31'),
(86, 352, 112, 'learning', 0, 1, '2026-09-20 05:46:31', '2026-09-22 05:46:31'),
(87, 352, 117, 'learning', 1, 1, '2026-09-20 05:46:31', '2026-09-22 05:46:31'),
(88, 352, 254, 'mastered', 2, 1, '2026-10-03 07:56:31', '2026-10-03 07:56:31'),
(89, 352, 251, 'mastered', 5, 0, '2026-10-02 07:47:31', '2026-10-03 07:47:31'),
(90, 352, 252, 'learning', 0, 1, '2026-10-02 07:40:31', '2026-10-03 07:40:31'),
(91, 353, 219, 'mastered', 3, 0, '2026-10-06 07:48:31', '2026-10-06 07:48:31'),
(92, 353, 222, 'mastered', 3, 0, '2026-10-05 07:42:31', '2026-10-06 07:42:31'),
(93, 353, 220, 'learning', 0, 2, '2026-10-04 07:33:31', '2026-10-06 07:33:31'),
(94, 353, 329, 'mastered', 2, 0, '2026-09-23 06:46:31', '2026-09-23 06:46:31'),
(95, 353, 334, 'mastered', 5, 1, '2026-09-23 06:32:31', '2026-09-23 06:32:31'),
(96, 353, 332, 'mastered', 3, 1, '2026-09-22 06:32:31', '2026-09-23 06:32:31'),
(97, 353, 328, 'learning', 1, 1, '2026-09-22 06:37:31', '2026-09-23 06:37:31'),
(98, 353, 333, 'learning', 0, 1, '2026-09-21 06:52:31', '2026-09-23 06:52:31'),
(99, 354, 68, 'mastered', 5, 1, '2026-09-19 10:34:31', '2026-09-22 10:34:31'),
(100, 354, 66, 'mastered', 4, 1, '2026-09-19 10:34:31', '2026-09-22 10:34:31'),
(101, 354, 70, 'learning', 1, 2, '2026-09-21 10:50:31', '2026-09-22 10:50:31'),
(102, 354, 327, 'mastered', 4, 0, '2026-09-27 21:34:31', '2026-09-28 21:34:31'),
(103, 354, 322, 'mastered', 3, 1, '2026-09-26 21:51:31', '2026-09-28 21:51:31'),
(104, 354, 324, 'mastered', 5, 1, '2026-09-26 21:32:31', '2026-09-28 21:32:31'),
(105, 354, 325, 'mastered', 3, 1, '2026-09-26 21:42:31', '2026-09-28 21:42:31'),
(106, 354, 326, 'learning', 1, 2, '2026-09-26 21:41:31', '2026-09-28 21:41:31'),
(107, 355, 13, 'mastered', 2, 0, '2026-09-20 14:51:31', '2026-09-20 14:51:31'),
(108, 355, 12, 'mastered', 4, 1, '2026-09-20 14:34:31', '2026-09-20 14:34:31'),
(109, 355, 19, 'mastered', 2, 1, '2026-09-18 14:41:31', '2026-09-20 14:41:31'),
(110, 355, 10, 'mastered', 5, 1, '2026-09-19 14:54:31', '2026-09-20 14:54:31'),
(111, 355, 11, 'mastered', 5, 0, '2026-09-18 14:42:31', '2026-09-20 14:42:31'),
(112, 355, 16, 'mastered', 4, 0, '2026-09-20 14:39:31', '2026-09-20 14:39:31'),
(113, 355, 9, 'mastered', 5, 1, '2026-09-17 14:29:31', '2026-09-20 14:29:31'),
(114, 355, 8, 'learning', 0, 1, '2026-09-19 14:46:31', '2026-09-20 14:46:31'),
(115, 355, 18, 'learning', 1, 1, '2026-09-17 14:43:31', '2026-09-20 14:43:31'),
(116, 355, 15, 'learning', 0, 3, '2026-09-19 14:42:31', '2026-09-20 14:42:31'),
(117, 355, 14, 'learning', 1, 2, '2026-09-19 14:52:31', '2026-09-20 14:52:31'),
(118, 355, 22, 'mastered', 5, 0, '2026-09-27 22:28:31', '2026-09-28 22:28:31'),
(119, 355, 20, 'mastered', 2, 0, '2026-09-27 22:39:31', '2026-09-28 22:39:31'),
(120, 355, 26, 'learning', 1, 1, '2026-09-25 22:40:31', '2026-09-28 22:40:31'),
(121, 355, 21, 'learning', 0, 2, '2026-09-25 22:46:31', '2026-09-28 22:46:31'),
(122, 356, 9, 'mastered', 4, 1, '2026-10-02 15:33:31', '2026-10-05 15:33:31'),
(123, 356, 19, 'mastered', 4, 1, '2026-10-02 15:44:31', '2026-10-05 15:44:31'),
(124, 356, 15, 'learning', 0, 2, '2026-10-02 15:30:31', '2026-10-05 15:30:31'),
(125, 356, 17, 'learning', 1, 2, '2026-10-03 15:30:31', '2026-10-05 15:30:31'),
(126, 356, 16, 'learning', 0, 3, '2026-10-03 15:29:31', '2026-10-05 15:29:31'),
(127, 356, 11, 'learning', 1, 1, '2026-10-03 15:54:31', '2026-10-05 15:54:31'),
(128, 356, 197, 'mastered', 2, 0, '2026-09-21 16:50:31', '2026-09-22 16:50:31'),
(129, 356, 199, 'mastered', 5, 0, '2026-09-22 16:50:31', '2026-09-22 16:50:31'),
(130, 356, 198, 'mastered', 3, 0, '2026-09-21 16:50:31', '2026-09-22 16:50:31'),
(131, 356, 200, 'mastered', 4, 0, '2026-09-22 16:45:31', '2026-09-22 16:45:31'),
(132, 356, 202, 'learning', 0, 3, '2026-09-21 16:41:31', '2026-09-22 16:41:31'),
(133, 356, 240, 'mastered', 3, 0, '2026-09-21 11:46:31', '2026-09-22 11:46:31'),
(134, 356, 242, 'learning', 0, 1, '2026-09-21 11:46:31', '2026-09-22 11:46:31'),
(135, 357, 250, 'mastered', 2, 0, '2026-10-02 08:42:31', '2026-10-03 08:42:31'),
(136, 357, 249, 'mastered', 4, 0, '2026-10-02 08:48:31', '2026-10-03 08:48:31'),
(137, 357, 248, 'learning', 0, 1, '2026-10-01 08:31:31', '2026-10-03 08:31:31'),
(138, 358, 47, 'mastered', 2, 0, '2026-10-06 00:27:31', '2026-10-06 00:27:31'),
(139, 358, 43, 'mastered', 3, 0, '2026-10-05 00:56:31', '2026-10-06 00:56:31'),
(140, 358, 44, 'learning', 0, 3, '2026-10-05 00:39:31', '2026-10-06 00:39:31'),
(141, 358, 42, 'learning', 0, 1, '2026-10-04 00:31:31', '2026-10-06 00:31:31'),
(142, 358, 192, 'mastered', 5, 0, '2026-09-29 04:47:31', '2026-10-01 04:47:31'),
(143, 358, 187, 'mastered', 4, 0, '2026-09-28 04:39:31', '2026-10-01 04:39:31'),
(144, 358, 191, 'mastered', 3, 0, '2026-09-30 04:49:31', '2026-10-01 04:49:31'),
(145, 358, 189, 'mastered', 2, 1, '2026-09-29 04:50:31', '2026-10-01 04:50:31'),
(146, 358, 190, 'learning', 1, 3, '2026-10-01 04:46:31', '2026-10-01 04:46:31'),
(147, 358, 188, 'learning', 0, 3, '2026-09-28 04:48:31', '2026-10-01 04:48:31'),
(148, 358, 292, 'mastered', 3, 1, '2026-09-19 21:47:31', '2026-09-22 21:47:31'),
(149, 358, 293, 'learning', 0, 2, '2026-09-19 21:41:31', '2026-09-22 21:41:31'),
(150, 359, 290, 'mastered', 4, 1, '2026-09-27 13:45:31', '2026-09-28 13:45:31'),
(151, 359, 287, 'learning', 0, 3, '2026-09-26 13:45:31', '2026-09-28 13:45:31'),
(152, 360, 60, 'mastered', 5, 0, '2026-09-15 09:37:31', '2026-09-17 09:37:31'),
(153, 360, 64, 'mastered', 5, 1, '2026-09-16 09:41:31', '2026-09-17 09:41:31'),
(154, 360, 63, 'mastered', 4, 0, '2026-09-15 09:43:31', '2026-09-17 09:43:31'),
(155, 360, 62, 'learning', 1, 1, '2026-09-15 09:37:31', '2026-09-17 09:37:31'),
(156, 360, 61, 'learning', 0, 2, '2026-09-17 09:37:31', '2026-09-17 09:37:31'),
(157, 360, 265, 'mastered', 4, 0, '2026-09-22 18:48:31', '2026-09-23 18:48:31'),
(158, 360, 264, 'learning', 1, 1, '2026-09-22 18:52:31', '2026-09-23 18:52:31'),
(159, 360, 296, 'mastered', 2, 0, '2026-09-18 10:40:31', '2026-09-20 10:40:31'),
(160, 360, 298, 'mastered', 3, 0, '2026-09-18 10:43:31', '2026-09-20 10:43:31'),
(161, 360, 299, 'mastered', 4, 1, '2026-09-20 10:28:31', '2026-09-20 10:28:31'),
(162, 360, 301, 'mastered', 4, 1, '2026-09-19 10:42:31', '2026-09-20 10:42:31'),
(163, 360, 297, 'learning', 0, 3, '2026-09-19 10:49:31', '2026-09-20 10:49:31'),
(164, 361, 221, 'mastered', 2, 0, '2026-09-22 10:32:31', '2026-09-24 10:32:31'),
(165, 361, 222, 'learning', 0, 3, '2026-09-23 10:27:31', '2026-09-24 10:27:31'),
(166, 361, 225, 'mastered', 4, 1, '2026-09-28 13:36:31', '2026-09-29 13:36:31'),
(167, 361, 223, 'mastered', 5, 1, '2026-09-29 13:28:31', '2026-09-29 13:28:31'),
(168, 361, 226, 'learning', 1, 2, '2026-09-26 13:40:31', '2026-09-29 13:40:31'),
(169, 362, 97, 'mastered', 5, 1, '2026-09-23 19:42:31', '2026-09-25 19:42:31'),
(170, 362, 99, 'mastered', 4, 1, '2026-09-23 19:44:31', '2026-09-25 19:44:31'),
(171, 362, 98, 'learning', 0, 3, '2026-09-22 19:54:31', '2026-09-25 19:54:31'),
(172, 362, 167, 'mastered', 5, 0, '2026-09-14 09:51:31', '2026-09-16 09:51:31'),
(173, 362, 169, 'mastered', 5, 0, '2026-09-16 09:52:31', '2026-09-16 09:52:31'),
(174, 362, 171, 'learning', 1, 1, '2026-09-16 09:28:31', '2026-09-16 09:28:31'),
(175, 362, 168, 'learning', 0, 1, '2026-09-15 09:33:31', '2026-09-16 09:33:31'),
(176, 363, 32, 'mastered', 3, 0, '2026-09-28 18:53:31', '2026-10-01 18:53:31'),
(177, 363, 29, 'mastered', 3, 0, '2026-09-28 18:50:31', '2026-10-01 18:50:31'),
(178, 363, 28, 'mastered', 2, 1, '2026-09-28 18:41:31', '2026-10-01 18:41:31'),
(179, 363, 33, 'mastered', 3, 1, '2026-09-29 18:33:31', '2026-10-01 18:33:31'),
(180, 363, 31, 'learning', 0, 2, '2026-09-30 18:54:31', '2026-10-01 18:54:31'),
(181, 363, 30, 'learning', 0, 3, '2026-09-30 18:43:31', '2026-10-01 18:43:31'),
(182, 363, 223, 'mastered', 3, 1, '2026-09-23 06:31:31', '2026-09-24 06:31:31'),
(183, 363, 226, 'mastered', 3, 0, '2026-09-21 06:30:31', '2026-09-24 06:30:31'),
(184, 363, 224, 'learning', 1, 3, '2026-09-22 06:47:31', '2026-09-24 06:47:31'),
(185, 364, 100, 'mastered', 3, 1, '2026-09-14 06:53:31', '2026-09-16 06:53:31'),
(186, 364, 104, 'mastered', 2, 0, '2026-09-16 06:32:31', '2026-09-16 06:32:31'),
(187, 364, 102, 'mastered', 3, 1, '2026-09-13 06:42:31', '2026-09-16 06:42:31'),
(188, 364, 101, 'mastered', 4, 1, '2026-09-15 06:54:31', '2026-09-16 06:54:31'),
(189, 364, 103, 'learning', 1, 1, '2026-09-14 06:35:31', '2026-09-16 06:35:31'),
(190, 364, 105, 'learning', 0, 2, '2026-09-13 06:26:31', '2026-09-16 06:26:31'),
(191, 364, 163, 'mastered', 5, 1, '2026-10-02 12:44:31', '2026-10-04 12:44:31'),
(192, 364, 162, 'mastered', 5, 1, '2026-10-02 12:28:31', '2026-10-04 12:28:31'),
(193, 364, 165, 'learning', 0, 1, '2026-10-04 12:46:31', '2026-10-04 12:46:31'),
(194, 364, 257, 'mastered', 3, 1, '2026-09-20 22:44:31', '2026-09-20 22:44:31'),
(195, 364, 256, 'learning', 1, 1, '2026-09-20 22:51:31', '2026-09-20 22:51:31'),
(196, 365, 20, 'mastered', 4, 1, '2026-09-18 03:38:31', '2026-09-19 03:38:31'),
(197, 365, 21, 'learning', 0, 1, '2026-09-17 03:33:31', '2026-09-19 03:33:31'),
(198, 365, 25, 'learning', 0, 2, '2026-09-16 03:41:31', '2026-09-19 03:41:31'),
(199, 365, 166, 'mastered', 4, 0, '2026-09-21 04:33:31', '2026-09-24 04:33:31'),
(200, 365, 163, 'learning', 1, 2, '2026-09-24 04:37:31', '2026-09-24 04:37:31'),
(201, 366, 191, 'mastered', 5, 0, '2026-09-25 00:30:31', '2026-09-25 00:30:31'),
(202, 366, 192, 'mastered', 3, 1, '2026-09-24 00:39:31', '2026-09-25 00:39:31'),
(203, 366, 188, 'learning', 1, 2, '2026-09-25 00:47:31', '2026-09-25 00:47:31'),
(204, 366, 315, 'mastered', 5, 0, '2026-09-20 13:31:31', '2026-09-20 13:31:31'),
(205, 366, 317, 'mastered', 3, 0, '2026-09-20 13:27:31', '2026-09-20 13:27:31'),
(206, 366, 319, 'mastered', 5, 1, '2026-09-19 13:40:31', '2026-09-20 13:40:31'),
(207, 366, 321, 'mastered', 4, 0, '2026-09-17 13:35:31', '2026-09-20 13:35:31'),
(208, 366, 318, 'learning', 0, 2, '2026-09-17 13:43:31', '2026-09-20 13:43:31'),
(209, 366, 316, 'learning', 0, 2, '2026-09-17 13:44:31', '2026-09-20 13:44:31'),
(210, 367, 29, 'mastered', 5, 0, '2026-10-02 01:28:31', '2026-10-03 01:28:31'),
(211, 367, 30, 'mastered', 5, 1, '2026-10-02 01:34:31', '2026-10-03 01:34:31'),
(212, 367, 31, 'mastered', 3, 1, '2026-09-30 01:44:31', '2026-10-03 01:44:31'),
(213, 367, 28, 'mastered', 2, 1, '2026-09-30 01:47:31', '2026-10-03 01:47:31'),
(214, 367, 32, 'learning', 0, 2, '2026-09-30 01:55:31', '2026-10-03 01:55:31'),
(215, 367, 250, 'mastered', 5, 0, '2026-09-21 04:46:31', '2026-09-21 04:46:31'),
(216, 367, 248, 'mastered', 4, 0, '2026-09-20 04:40:31', '2026-09-21 04:40:31'),
(217, 367, 247, 'learning', 0, 1, '2026-09-20 04:56:31', '2026-09-21 04:56:31'),
(218, 367, 266, 'mastered', 2, 0, '2026-10-04 14:27:31', '2026-10-04 14:27:31'),
(219, 367, 265, 'mastered', 4, 1, '2026-10-04 14:39:31', '2026-10-04 14:39:31'),
(220, 367, 264, 'learning', 0, 1, '2026-10-04 14:47:31', '2026-10-04 14:47:31'),
(221, 368, 216, 'mastered', 4, 0, '2026-09-16 18:47:31', '2026-09-19 18:47:31'),
(222, 368, 215, 'mastered', 4, 0, '2026-09-19 18:41:31', '2026-09-19 18:41:31'),
(223, 368, 218, 'learning', 0, 1, '2026-09-17 18:35:31', '2026-09-19 18:35:31'),
(224, 368, 241, 'mastered', 5, 1, '2026-09-26 17:48:31', '2026-09-29 17:48:31'),
(225, 368, 242, 'mastered', 2, 0, '2026-09-26 17:48:31', '2026-09-29 17:48:31'),
(226, 368, 239, 'learning', 0, 1, '2026-09-28 17:46:31', '2026-09-29 17:46:31'),
(227, 368, 263, 'mastered', 5, 1, '2026-09-30 04:36:31', '2026-10-01 04:36:31'),
(228, 368, 265, 'mastered', 4, 1, '2026-09-30 04:50:31', '2026-10-01 04:50:31'),
(229, 368, 264, 'learning', 0, 1, '2026-09-30 04:53:31', '2026-10-01 04:53:31'),
(230, 369, 128, 'mastered', 2, 1, '2026-09-18 14:46:31', '2026-09-19 14:46:31'),
(231, 369, 126, 'learning', 0, 1, '2026-09-16 14:40:31', '2026-09-19 14:40:31'),
(232, 369, 123, 'learning', 1, 2, '2026-09-19 14:32:31', '2026-09-19 14:32:31'),
(233, 370, 61, 'mastered', 2, 1, '2026-09-25 03:27:31', '2026-09-25 03:27:31'),
(234, 370, 62, 'learning', 1, 2, '2026-09-24 03:48:31', '2026-09-25 03:48:31'),
(235, 370, 60, 'learning', 0, 1, '2026-09-23 03:26:31', '2026-09-25 03:26:31'),
(236, 370, 249, 'mastered', 4, 0, '2026-09-16 20:38:31', '2026-09-18 20:38:31'),
(237, 370, 248, 'mastered', 5, 0, '2026-09-18 20:48:31', '2026-09-18 20:48:31'),
(238, 370, 250, 'learning', 0, 1, '2026-09-18 20:36:31', '2026-09-18 20:36:31'),
(239, 370, 301, 'mastered', 2, 1, '2026-09-16 05:34:31', '2026-09-19 05:34:31'),
(240, 370, 299, 'mastered', 5, 1, '2026-09-18 05:50:31', '2026-09-19 05:50:31'),
(241, 370, 300, 'mastered', 3, 1, '2026-09-19 05:45:31', '2026-09-19 05:45:31'),
(242, 370, 298, 'learning', 1, 1, '2026-09-17 05:39:31', '2026-09-19 05:39:31'),
(243, 371, 321, 'mastered', 3, 1, '2026-09-18 07:53:31', '2026-09-21 07:53:31'),
(244, 371, 318, 'learning', 1, 1, '2026-09-19 07:40:31', '2026-09-21 07:40:31'),
(245, 372, 83, 'mastered', 2, 0, '2026-10-02 06:47:31', '2026-10-04 06:47:31'),
(246, 372, 87, 'mastered', 3, 1, '2026-10-02 06:46:31', '2026-10-04 06:46:31'),
(247, 372, 86, 'mastered', 5, 0, '2026-10-03 06:29:31', '2026-10-04 06:29:31'),
(248, 372, 88, 'learning', 0, 3, '2026-10-02 06:47:31', '2026-10-04 06:47:31'),
(249, 372, 85, 'learning', 1, 1, '2026-10-02 06:44:31', '2026-10-04 06:44:31'),
(250, 372, 286, 'mastered', 3, 0, '2026-09-27 11:42:31', '2026-09-27 11:42:31'),
(251, 372, 284, 'mastered', 2, 1, '2026-09-24 11:39:31', '2026-09-27 11:39:31'),
(252, 372, 283, 'learning', 0, 2, '2026-09-27 11:45:31', '2026-09-27 11:45:31'),
(253, 373, 81, 'mastered', 2, 0, '2026-09-30 22:31:31', '2026-10-03 22:31:31'),
(254, 373, 80, 'learning', 1, 2, '2026-09-30 22:39:31', '2026-10-03 22:39:31'),
(255, 373, 125, 'mastered', 4, 0, '2026-09-20 10:40:31', '2026-09-23 10:40:31'),
(256, 373, 123, 'mastered', 2, 1, '2026-09-23 10:37:31', '2026-09-23 10:37:31'),
(257, 373, 127, 'mastered', 5, 1, '2026-09-21 10:38:31', '2026-09-23 10:38:31'),
(258, 373, 126, 'learning', 0, 3, '2026-09-21 10:50:31', '2026-09-23 10:50:31'),
(259, 373, 128, 'learning', 0, 3, '2026-09-22 10:54:31', '2026-09-23 10:54:31'),
(260, 374, 243, 'mastered', 3, 0, '2026-09-29 19:48:31', '2026-10-02 19:48:31'),
(261, 374, 244, 'learning', 1, 2, '2026-09-29 19:45:31', '2026-10-02 19:45:31'),
(262, 374, 322, 'mastered', 4, 0, '2026-09-24 04:33:31', '2026-09-27 04:33:31'),
(263, 374, 325, 'learning', 1, 1, '2026-09-27 04:34:31', '2026-09-27 04:34:31'),
(264, 314, 314, 'mastered', 2, 0, '2026-10-07 02:04:33', '2026-10-07 02:11:13'),
(265, 314, 315, 'mastered', 2, 0, '2026-10-07 02:04:33', '2026-10-07 02:11:13'),
(266, 314, 317, 'mastered', 2, 0, '2026-10-07 02:04:33', '2026-10-07 02:11:13'),
(267, 314, 318, 'mastered', 2, 0, '2026-10-07 02:04:33', '2026-10-07 02:11:13'),
(268, 314, 321, 'mastered', 2, 0, '2026-10-07 02:04:33', '2026-10-07 02:11:13'),
(269, 314, 160, 'mastered', 2, 0, '2026-10-07 02:17:01', '2026-10-07 02:17:22');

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
(49, '2026_10_10_120000_create_speed_round_scores_table', 38);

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
(1, 348, 'Just finished revising the whole biology syllabus 🙌 Who else is starting past papers this week?', 'posts/demo_0.jpg', 'everyone', NULL, '2026-08-28 11:25:17', '2026-08-28 11:25:17', NULL),
(2, 355, 'Tip: make flashcards for every formula in physics. Saved me so much time before the mock exam.', NULL, 'everyone', NULL, '2026-10-06 05:01:21', '2026-10-06 05:01:21', NULL),
(3, 362, 'Study group at the library tomorrow after Asr. Chemistry acids & bases. Everyone welcome!', 'posts/demo_20.jpg', 'everyone', NULL, '2026-09-08 20:55:21', '2026-09-08 20:55:21', NULL),
(4, 369, 'Does anyone have good notes on the Somali independence chapter? Mine are a mess 😅', NULL, 'everyone', NULL, '2026-09-10 09:55:23', '2026-09-10 09:55:23', NULL),
(5, 346, 'My desk setup for the exam season. Coffee, notes, and zero distractions.', 'posts/demo_40.jpg', 'everyone', NULL, '2026-09-05 14:43:23', '2026-09-05 14:43:23', NULL),
(6, 353, '30 days until the national exam. We can do this 💪', NULL, 'everyone', NULL, '2026-09-19 09:28:25', '2026-09-19 09:28:25', NULL),
(7, 360, 'Finally understood the quadratic formula after watching it explained three different ways.', 'posts/demo_60.jpg', 'just_me', NULL, '2026-09-21 02:19:25', '2026-09-21 02:19:25', NULL),
(8, 367, 'Reminder: take breaks! 25 minutes study, 5 minutes rest. It actually works.', NULL, 'everyone', NULL, '2026-09-28 00:41:26', '2026-09-28 00:41:26', NULL),
(9, 374, 'Shared my Cell Biology set, go check it out and tell me if I missed anything.', 'posts/demo_80.jpg', 'everyone', NULL, '2026-08-23 09:55:26', '2026-08-23 09:55:26', NULL),
(10, 351, 'Early morning revision hits different ☀️', NULL, 'people_with_link', NULL, '2026-09-19 19:46:29', '2026-09-19 19:46:29', NULL),
(11, 358, 'Which is harder for you: chemistry or physics? I think chemistry.', 'posts/demo_100.jpg', 'everyone', NULL, '2026-09-21 11:59:29', '2026-09-21 11:59:29', NULL),
(12, 365, 'Got 18/20 on the practice test today. Flashcards are the secret 🔥', NULL, 'everyone', NULL, '2026-08-27 00:31:32', '2026-08-27 00:31:32', NULL),
(13, 372, 'Anyone else struggling with English vocabulary? Let\'s quiz each other.', 'posts/demo_120.jpg', 'everyone', NULL, '2026-09-16 11:18:32', '2026-09-16 11:18:32', NULL),
(14, 349, 'Beautiful evening to finish the geography chapter.', NULL, 'everyone', NULL, '2026-10-06 05:21:33', '2026-10-06 05:21:33', NULL),
(15, 356, 'Past paper 2019 was so much harder than 2020. Be ready!', 'posts/demo_140.jpg', 'everyone', NULL, '2026-09-15 14:30:33', '2026-09-15 14:30:33', NULL),
(16, 363, 'Made a new set for Islamic Studies. Short but covers the basics.', NULL, 'everyone', NULL, '2026-08-31 20:19:36', '2026-08-31 20:19:36', NULL),
(17, 370, 'Library is full today, everyone is serious now 📚', 'posts/demo_160.jpg', 'everyone', NULL, '2026-10-03 04:21:36', '2026-10-03 04:21:36', NULL),
(18, 347, 'Maths tip: write the formula first, then plug in the numbers. Fewer silly mistakes.', NULL, 'everyone', NULL, '2026-08-27 01:53:37', '2026-08-27 01:53:37', NULL),
(19, 354, 'Group photo from our study circle last weekend!', 'posts/demo_180.jpg', 'everyone', NULL, '2026-09-19 08:55:37', '2026-09-19 08:55:37', NULL),
(20, 361, 'Good luck to everyone sitting exams this month. Kulligeen waan guuleysan doonnaa 🤲', NULL, 'just_me', NULL, '2026-09-03 09:22:41', '2026-09-03 09:22:41', NULL),
(21, 368, 'Genetics finally makes sense. Dominant vs recessive is easy once you draw the Punnett square.', 'posts/demo_200.jpg', 'everyone', NULL, '2026-09-19 21:59:41', '2026-09-19 21:59:41', NULL),
(22, 345, 'Who wants to start a WhatsApp group for Form 4 maths?', NULL, 'everyone', NULL, '2026-09-21 04:15:43', '2026-09-21 04:15:43', NULL),
(23, 352, 'Revision snack of the day: dates and tea ☕', 'posts/demo_220.jpg', 'everyone', NULL, '2026-08-31 10:13:43', '2026-08-31 10:13:43', NULL),
(24, 359, 'Tried the Pomodoro method for a week. 10/10 would recommend.', NULL, 'everyone', NULL, '2026-09-23 13:06:44', '2026-09-23 13:06:44', NULL),
(25, 366, 'Electricity chapter is tough. Series vs parallel circuits trips me up every time.', 'posts/demo_240.jpg', 'everyone', NULL, '2026-08-31 21:36:44', '2026-08-31 21:36:44', NULL),
(26, 373, 'Don\'t forget: past papers are the best teachers.', NULL, 'everyone', NULL, '2026-08-30 07:33:45', '2026-08-30 07:33:45', NULL),
(27, 350, 'Just made a set on World War II, 5 key facts you must know.', 'posts/demo_260.jpg', 'people_with_link', NULL, '2026-09-23 06:09:45', '2026-09-23 06:09:45', NULL),
(28, 357, 'Anyone know a good way to memorise the periodic table? I\'m on element 12 😂', NULL, 'everyone', NULL, '2026-08-25 11:13:49', '2026-08-25 11:13:49', NULL),
(29, 364, 'Sunset walk after a long day of accounting revision.', 'posts/demo_280.jpg', 'everyone', NULL, '2026-08-22 13:31:49', '2026-08-22 13:31:49', NULL),
(30, 371, 'Teacher said this year\'s exam will focus on algebra. Practice, practice, practice!', NULL, 'everyone', NULL, '2026-09-28 20:22:53', '2026-09-28 20:22:53', NULL),
(31, 348, 'Studying with friends > studying alone. Change my mind.', 'posts/demo_300.jpg', 'everyone', NULL, '2026-08-23 19:16:53', '2026-08-23 19:16:53', NULL),
(32, 355, 'Finished all my English grammar flashcards. Onto literature next.', NULL, 'everyone', NULL, '2026-08-29 04:10:55', '2026-08-29 04:10:55', NULL),
(33, 362, 'My notes for the ecology chapter. Food chains everywhere 🌿', 'posts/demo_320.jpg', 'just_me', NULL, '2026-09-11 10:09:55', '2026-09-11 10:09:55', NULL),
(34, 369, 'Can someone explain refraction in simple words?', NULL, 'everyone', NULL, '2026-09-14 17:49:00', '2026-09-14 17:49:00', NULL),
(35, 346, 'Alhamdulillah, got my mock exam results back. Hard work pays off!', 'posts/demo_340.jpg', 'everyone', NULL, '2026-09-11 09:29:00', '2026-09-11 09:29:00', NULL),
(36, 353, 'Morning motivation: small progress every day adds up.', NULL, 'everyone', NULL, '2026-09-01 19:40:04', '2026-09-01 19:40:04', NULL),
(37, 360, 'Who else studies better at night? 🌙', 'posts/demo_360.jpg', 'everyone', NULL, '2026-10-04 18:23:04', '2026-10-04 18:23:04', NULL),
(38, 367, 'New set: Africa capitals. Test yourself!', NULL, 'everyone', NULL, '2026-10-05 20:15:07', '2026-10-05 20:15:07', NULL),
(39, 374, 'The statistics chapter is surprisingly fun. Mean, median, mode 🎯', 'posts/demo_380.jpg', 'everyone', NULL, '2026-09-11 17:16:07', '2026-09-11 17:16:07', NULL),
(40, 351, 'Remember to sleep well before the exam. Your brain needs it.', NULL, 'everyone', NULL, '2026-09-30 08:30:11', '2026-09-30 08:30:11', NULL),
(41, 356, NULL, 'posts/demo_10100.jpg', 'everyone', NULL, '2026-09-14 09:08:15', '2026-09-14 09:08:15', NULL),
(42, 367, NULL, 'posts/demo_10200.jpg', 'everyone', NULL, '2026-10-05 20:21:17', '2026-10-05 20:21:17', NULL),
(43, 348, NULL, 'posts/demo_10300.jpg', 'everyone', NULL, '2026-10-01 23:20:19', '2026-10-01 23:20:19', NULL),
(44, 359, NULL, 'posts/demo_10400.jpg', 'everyone', NULL, '2026-09-06 05:21:24', '2026-09-06 05:21:24', NULL),
(45, 370, NULL, 'posts/demo_10500.jpg', 'everyone', NULL, '2026-09-20 12:33:27', '2026-09-20 12:33:27', NULL),
(46, 351, NULL, 'posts/demo_10600.jpg', 'everyone', NULL, '2026-09-13 22:31:30', '2026-09-13 22:31:30', NULL),
(47, 314, 'Just made my first Ilays set — Biology cells. Tell me what you think! 🧬', NULL, 'everyone', NULL, '2026-10-03 19:56:31', '2026-10-03 19:56:31', NULL),
(48, 314, 'Anyone else revising for the national exam this month? Let’s study together 📚', NULL, 'everyone', NULL, '2026-10-04 23:56:31', '2026-10-04 23:56:31', NULL),
(49, 314, 'Tip: study 20 minutes, rest 5. My flashcards finally stick!', NULL, 'everyone', NULL, '2026-10-06 00:56:31', '2026-10-06 00:56:31', NULL);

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
(1, 1, 'posts/demo_0.jpg', 0, '2026-10-07 01:55:21', '2026-10-07 01:55:21'),
(2, 1, 'posts/demo_1.jpg', 1, '2026-10-07 01:55:21', '2026-10-07 01:55:21'),
(3, 3, 'posts/demo_20.jpg', 0, '2026-10-07 01:55:23', '2026-10-07 01:55:23'),
(4, 5, 'posts/demo_40.jpg', 0, '2026-10-07 01:55:25', '2026-10-07 01:55:25'),
(5, 5, 'posts/demo_41.jpg', 1, '2026-10-07 01:55:25', '2026-10-07 01:55:25'),
(6, 7, 'posts/demo_60.jpg', 0, '2026-10-07 01:55:26', '2026-10-07 01:55:26'),
(7, 9, 'posts/demo_80.jpg', 0, '2026-10-07 01:55:29', '2026-10-07 01:55:29'),
(8, 9, 'posts/demo_81.jpg', 1, '2026-10-07 01:55:29', '2026-10-07 01:55:29'),
(9, 11, 'posts/demo_100.jpg', 0, '2026-10-07 01:55:32', '2026-10-07 01:55:32'),
(10, 11, 'posts/demo_101.jpg', 1, '2026-10-07 01:55:32', '2026-10-07 01:55:32'),
(11, 13, 'posts/demo_120.jpg', 0, '2026-10-07 01:55:33', '2026-10-07 01:55:33'),
(12, 15, 'posts/demo_140.jpg', 0, '2026-10-07 01:55:36', '2026-10-07 01:55:36'),
(13, 15, 'posts/demo_141.jpg', 1, '2026-10-07 01:55:36', '2026-10-07 01:55:36'),
(14, 15, 'posts/demo_142.jpg', 2, '2026-10-07 01:55:36', '2026-10-07 01:55:36'),
(15, 17, 'posts/demo_160.jpg', 0, '2026-10-07 01:55:37', '2026-10-07 01:55:37'),
(16, 19, 'posts/demo_180.jpg', 0, '2026-10-07 01:55:41', '2026-10-07 01:55:41'),
(17, 19, 'posts/demo_181.jpg', 1, '2026-10-07 01:55:41', '2026-10-07 01:55:41'),
(18, 19, 'posts/demo_182.jpg', 2, '2026-10-07 01:55:41', '2026-10-07 01:55:41'),
(19, 21, 'posts/demo_200.jpg', 0, '2026-10-07 01:55:43', '2026-10-07 01:55:43'),
(20, 21, 'posts/demo_201.jpg', 1, '2026-10-07 01:55:43', '2026-10-07 01:55:43'),
(21, 23, 'posts/demo_220.jpg', 0, '2026-10-07 01:55:44', '2026-10-07 01:55:44'),
(22, 25, 'posts/demo_240.jpg', 0, '2026-10-07 01:55:45', '2026-10-07 01:55:45'),
(23, 27, 'posts/demo_260.jpg', 0, '2026-10-07 01:55:49', '2026-10-07 01:55:49'),
(24, 27, 'posts/demo_261.jpg', 1, '2026-10-07 01:55:49', '2026-10-07 01:55:49'),
(25, 27, 'posts/demo_262.jpg', 2, '2026-10-07 01:55:49', '2026-10-07 01:55:49'),
(26, 29, 'posts/demo_280.jpg', 0, '2026-10-07 01:55:53', '2026-10-07 01:55:53'),
(27, 29, 'posts/demo_281.jpg', 1, '2026-10-07 01:55:53', '2026-10-07 01:55:53'),
(28, 29, 'posts/demo_282.jpg', 2, '2026-10-07 01:55:53', '2026-10-07 01:55:53'),
(29, 31, 'posts/demo_300.jpg', 0, '2026-10-07 01:55:55', '2026-10-07 01:55:55'),
(30, 31, 'posts/demo_301.jpg', 1, '2026-10-07 01:55:55', '2026-10-07 01:55:55'),
(31, 33, 'posts/demo_320.jpg', 0, '2026-10-07 01:56:00', '2026-10-07 01:56:00'),
(32, 33, 'posts/demo_321.jpg', 1, '2026-10-07 01:56:00', '2026-10-07 01:56:00'),
(33, 33, 'posts/demo_322.jpg', 2, '2026-10-07 01:56:00', '2026-10-07 01:56:00'),
(34, 35, 'posts/demo_340.jpg', 0, '2026-10-07 01:56:04', '2026-10-07 01:56:04'),
(35, 35, 'posts/demo_341.jpg', 1, '2026-10-07 01:56:04', '2026-10-07 01:56:04'),
(36, 35, 'posts/demo_342.jpg', 2, '2026-10-07 01:56:04', '2026-10-07 01:56:04'),
(37, 37, 'posts/demo_360.jpg', 0, '2026-10-07 01:56:07', '2026-10-07 01:56:07'),
(38, 37, 'posts/demo_361.jpg', 1, '2026-10-07 01:56:07', '2026-10-07 01:56:07'),
(39, 37, 'posts/demo_362.jpg', 2, '2026-10-07 01:56:07', '2026-10-07 01:56:07'),
(40, 39, 'posts/demo_380.jpg', 0, '2026-10-07 01:56:11', '2026-10-07 01:56:11'),
(41, 39, 'posts/demo_381.jpg', 1, '2026-10-07 01:56:11', '2026-10-07 01:56:11'),
(42, 39, 'posts/demo_382.jpg', 2, '2026-10-07 01:56:11', '2026-10-07 01:56:11'),
(43, 41, 'posts/demo_10100.jpg', 0, '2026-10-07 01:56:15', '2026-10-07 01:56:15'),
(44, 41, 'posts/demo_10101.jpg', 1, '2026-10-07 01:56:15', '2026-10-07 01:56:15'),
(45, 41, 'posts/demo_10102.jpg', 2, '2026-10-07 01:56:15', '2026-10-07 01:56:15'),
(46, 41, 'posts/demo_10103.jpg', 3, '2026-10-07 01:56:15', '2026-10-07 01:56:15'),
(47, 42, 'posts/demo_10200.jpg', 0, '2026-10-07 01:56:17', '2026-10-07 01:56:17'),
(48, 42, 'posts/demo_10201.jpg', 1, '2026-10-07 01:56:17', '2026-10-07 01:56:17'),
(49, 43, 'posts/demo_10300.jpg', 0, '2026-10-07 01:56:19', '2026-10-07 01:56:19'),
(50, 43, 'posts/demo_10301.jpg', 1, '2026-10-07 01:56:19', '2026-10-07 01:56:19'),
(51, 44, 'posts/demo_10400.jpg', 0, '2026-10-07 01:56:24', '2026-10-07 01:56:24'),
(52, 44, 'posts/demo_10401.jpg', 1, '2026-10-07 01:56:24', '2026-10-07 01:56:24'),
(53, 44, 'posts/demo_10402.jpg', 2, '2026-10-07 01:56:24', '2026-10-07 01:56:24'),
(54, 44, 'posts/demo_10403.jpg', 3, '2026-10-07 01:56:24', '2026-10-07 01:56:24'),
(55, 45, 'posts/demo_10500.jpg', 0, '2026-10-07 01:56:27', '2026-10-07 01:56:27'),
(56, 45, 'posts/demo_10501.jpg', 1, '2026-10-07 01:56:27', '2026-10-07 01:56:27'),
(57, 46, 'posts/demo_10600.jpg', 0, '2026-10-07 01:56:30', '2026-10-07 01:56:30'),
(58, 46, 'posts/demo_10601.jpg', 1, '2026-10-07 01:56:30', '2026-10-07 01:56:30'),
(59, 46, 'posts/demo_10602.jpg', 2, '2026-10-07 01:56:30', '2026-10-07 01:56:30');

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
(1, 1, 349, '2026-08-29 16:24:17', '2026-08-29 16:24:17'),
(2, 1, 361, '2026-08-29 18:21:17', '2026-08-29 18:21:17'),
(3, 1, 363, '2026-08-29 09:29:17', '2026-08-29 09:29:17'),
(4, 1, 370, '2026-08-30 08:09:17', '2026-08-30 08:09:17'),
(5, 1, 350, '2026-08-29 13:52:17', '2026-08-29 13:52:17'),
(6, 1, 365, '2026-08-29 05:30:17', '2026-08-29 05:30:17'),
(7, 2, 354, '2026-10-06 18:16:21', '2026-10-06 18:16:21'),
(8, 2, 362, '2026-10-07 01:56:30', '2026-10-07 01:56:30'),
(9, 2, 372, '2026-10-07 01:56:30', '2026-10-07 01:56:30'),
(10, 2, 353, '2026-10-07 01:56:30', '2026-10-07 01:56:30'),
(11, 2, 371, '2026-10-06 07:12:21', '2026-10-06 07:12:21'),
(12, 3, 356, '2026-09-09 05:38:21', '2026-09-09 05:38:21'),
(13, 3, 346, '2026-09-10 17:52:21', '2026-09-10 17:52:21'),
(14, 3, 366, '2026-09-10 15:37:21', '2026-09-10 15:37:21'),
(15, 3, 359, '2026-09-09 12:26:21', '2026-09-09 12:26:21'),
(16, 3, 352, '2026-09-10 00:28:21', '2026-09-10 00:28:21'),
(17, 3, 353, '2026-09-10 17:48:21', '2026-09-10 17:48:21'),
(18, 3, 373, '2026-09-10 14:04:21', '2026-09-10 14:04:21'),
(19, 3, 360, '2026-09-10 08:51:21', '2026-09-10 08:51:21'),
(20, 3, 368, '2026-09-09 13:24:21', '2026-09-09 13:24:21'),
(21, 3, 347, '2026-09-08 23:54:21', '2026-09-08 23:54:21'),
(22, 3, 365, '2026-09-09 20:25:21', '2026-09-09 20:25:21'),
(23, 3, 349, '2026-09-10 15:21:21', '2026-09-10 15:21:21'),
(24, 3, 358, '2026-09-10 15:35:21', '2026-09-10 15:35:21'),
(25, 3, 370, '2026-09-09 01:06:21', '2026-09-09 01:06:21'),
(26, 3, 354, '2026-09-09 01:51:21', '2026-09-09 01:51:21'),
(27, 3, 350, '2026-09-09 19:25:21', '2026-09-09 19:25:21'),
(28, 3, 372, '2026-09-10 14:06:21', '2026-09-10 14:06:21'),
(29, 3, 364, '2026-09-09 22:51:21', '2026-09-09 22:51:21'),
(30, 3, 345, '2026-09-10 12:13:21', '2026-09-10 12:13:21'),
(31, 3, 369, '2026-09-09 19:10:21', '2026-09-09 19:10:21'),
(32, 3, 363, '2026-09-09 13:49:21', '2026-09-09 13:49:21'),
(33, 3, 361, '2026-09-09 16:32:21', '2026-09-09 16:32:21'),
(34, 3, 348, '2026-09-10 20:38:21', '2026-09-10 20:38:21'),
(35, 4, 361, '2026-09-11 08:27:23', '2026-09-11 08:27:23'),
(36, 4, 362, '2026-09-11 13:22:23', '2026-09-11 13:22:23'),
(37, 4, 352, '2026-09-11 03:15:23', '2026-09-11 03:15:23'),
(38, 4, 367, '2026-09-12 02:28:23', '2026-09-12 02:28:23'),
(39, 4, 371, '2026-09-11 21:07:23', '2026-09-11 21:07:23'),
(40, 5, 356, '2026-09-06 03:09:23', '2026-09-06 03:09:23'),
(41, 5, 368, '2026-09-07 06:26:23', '2026-09-07 06:26:23'),
(42, 5, 373, '2026-09-07 02:09:23', '2026-09-07 02:09:23'),
(43, 5, 348, '2026-09-07 07:21:23', '2026-09-07 07:21:23'),
(44, 5, 347, '2026-09-07 03:15:23', '2026-09-07 03:15:23'),
(45, 5, 362, '2026-09-06 16:41:23', '2026-09-06 16:41:23'),
(46, 5, 359, '2026-09-06 21:57:23', '2026-09-06 21:57:23'),
(47, 5, 349, '2026-09-06 12:30:23', '2026-09-06 12:30:23'),
(48, 6, 374, '2026-09-21 07:11:25', '2026-09-21 07:11:25'),
(49, 6, 370, '2026-09-21 06:02:25', '2026-09-21 06:02:25'),
(50, 6, 355, '2026-09-20 05:14:25', '2026-09-20 05:14:25'),
(51, 6, 369, '2026-09-19 23:42:25', '2026-09-19 23:42:25'),
(52, 8, 370, '2026-09-30 00:10:26', '2026-09-30 00:10:26'),
(53, 8, 369, '2026-09-28 07:11:26', '2026-09-28 07:11:26'),
(54, 8, 352, '2026-09-28 08:51:26', '2026-09-28 08:51:26'),
(55, 8, 373, '2026-09-28 07:00:26', '2026-09-28 07:00:26'),
(56, 8, 360, '2026-09-28 10:31:26', '2026-09-28 10:31:26'),
(57, 8, 362, '2026-09-28 06:44:26', '2026-09-28 06:44:26'),
(58, 8, 372, '2026-09-28 14:07:26', '2026-09-28 14:07:26'),
(59, 8, 364, '2026-09-29 03:14:26', '2026-09-29 03:14:26'),
(60, 8, 368, '2026-09-28 03:09:26', '2026-09-28 03:09:26'),
(61, 8, 374, '2026-09-29 15:08:26', '2026-09-29 15:08:26'),
(62, 8, 356, '2026-09-29 06:26:26', '2026-09-29 06:26:26'),
(63, 8, 349, '2026-09-29 18:35:26', '2026-09-29 18:35:26'),
(64, 8, 348, '2026-09-29 03:53:26', '2026-09-29 03:53:26'),
(65, 8, 357, '2026-09-29 23:43:26', '2026-09-29 23:43:26'),
(66, 8, 353, '2026-09-29 00:32:26', '2026-09-29 00:32:26'),
(67, 9, 359, '2026-08-24 13:48:26', '2026-08-24 13:48:26'),
(68, 9, 368, '2026-08-24 23:38:26', '2026-08-24 23:38:26'),
(69, 9, 347, '2026-08-24 12:50:26', '2026-08-24 12:50:26'),
(70, 9, 345, '2026-08-25 00:29:26', '2026-08-25 00:29:26'),
(71, 9, 346, '2026-08-25 08:54:26', '2026-08-25 08:54:26'),
(72, 9, 350, '2026-08-24 11:22:26', '2026-08-24 11:22:26'),
(73, 9, 360, '2026-08-24 11:14:26', '2026-08-24 11:14:26'),
(74, 9, 372, '2026-08-23 12:58:26', '2026-08-23 12:58:26'),
(75, 10, 355, '2026-09-21 09:26:29', '2026-09-21 09:26:29'),
(76, 10, 352, '2026-09-21 11:38:29', '2026-09-21 11:38:29'),
(77, 10, 362, '2026-09-21 16:10:29', '2026-09-21 16:10:29'),
(78, 10, 360, '2026-09-20 19:48:29', '2026-09-20 19:48:29'),
(79, 10, 354, '2026-09-21 08:43:29', '2026-09-21 08:43:29'),
(80, 10, 346, '2026-09-20 13:57:29', '2026-09-20 13:57:29'),
(81, 10, 350, '2026-09-21 10:14:29', '2026-09-21 10:14:29'),
(82, 11, 350, '2026-09-22 22:11:29', '2026-09-22 22:11:29'),
(83, 11, 355, '2026-09-23 02:33:29', '2026-09-23 02:33:29'),
(84, 11, 372, '2026-09-22 00:25:29', '2026-09-22 00:25:29'),
(85, 11, 347, '2026-09-21 23:52:29', '2026-09-21 23:52:29'),
(86, 11, 354, '2026-09-23 06:56:29', '2026-09-23 06:56:29'),
(87, 12, 349, '2026-08-27 14:58:32', '2026-08-27 14:58:32'),
(88, 12, 357, '2026-08-27 21:02:32', '2026-08-27 21:02:32'),
(89, 12, 360, '2026-08-28 08:04:32', '2026-08-28 08:04:32'),
(90, 12, 362, '2026-08-27 16:41:32', '2026-08-27 16:41:32'),
(91, 12, 345, '2026-08-28 18:28:32', '2026-08-28 18:28:32'),
(92, 12, 355, '2026-08-28 18:01:32', '2026-08-28 18:01:32'),
(93, 12, 367, '2026-08-27 17:34:32', '2026-08-27 17:34:32'),
(94, 12, 347, '2026-08-27 17:57:32', '2026-08-27 17:57:32'),
(95, 13, 348, '2026-09-17 22:01:32', '2026-09-17 22:01:32'),
(96, 13, 367, '2026-09-18 10:47:32', '2026-09-18 10:47:32'),
(97, 13, 360, '2026-09-16 13:08:32', '2026-09-16 13:08:32'),
(98, 13, 349, '2026-09-16 21:33:32', '2026-09-16 21:33:32'),
(99, 13, 347, '2026-09-16 14:37:32', '2026-09-16 14:37:32'),
(100, 13, 368, '2026-09-16 15:19:32', '2026-09-16 15:19:32'),
(101, 14, 370, '2026-10-06 09:19:33', '2026-10-06 09:19:33'),
(102, 15, 369, '2026-09-15 18:27:33', '2026-09-15 18:27:33'),
(103, 15, 373, '2026-09-17 01:06:33', '2026-09-17 01:06:33'),
(104, 15, 370, '2026-09-15 21:28:33', '2026-09-15 21:28:33'),
(105, 15, 362, '2026-09-17 01:39:33', '2026-09-17 01:39:33'),
(106, 15, 357, '2026-09-17 09:35:33', '2026-09-17 09:35:33'),
(107, 15, 372, '2026-09-16 21:35:33', '2026-09-16 21:35:33'),
(108, 16, 354, '2026-09-01 20:39:36', '2026-09-01 20:39:36'),
(109, 16, 370, '2026-09-01 15:14:36', '2026-09-01 15:14:36'),
(110, 16, 345, '2026-09-01 22:47:36', '2026-09-01 22:47:36'),
(111, 16, 351, '2026-09-01 19:23:36', '2026-09-01 19:23:36'),
(112, 16, 353, '2026-09-01 09:19:36', '2026-09-01 09:19:36'),
(113, 16, 369, '2026-09-01 16:17:36', '2026-09-01 16:17:36'),
(114, 16, 361, '2026-09-01 02:36:36', '2026-09-01 02:36:36'),
(115, 16, 356, '2026-09-01 06:14:36', '2026-09-01 06:14:36'),
(116, 16, 365, '2026-09-01 23:30:36', '2026-09-01 23:30:36'),
(117, 16, 372, '2026-09-01 21:00:36', '2026-09-01 21:00:36'),
(118, 16, 367, '2026-09-01 10:28:36', '2026-09-01 10:28:36'),
(119, 16, 359, '2026-08-31 21:41:36', '2026-08-31 21:41:36'),
(120, 16, 350, '2026-09-01 07:25:36', '2026-09-01 07:25:36'),
(121, 16, 347, '2026-09-01 04:24:36', '2026-09-01 04:24:36'),
(122, 17, 352, '2026-10-03 04:55:36', '2026-10-03 04:55:36'),
(123, 17, 360, '2026-10-03 13:47:36', '2026-10-03 13:47:36'),
(124, 17, 345, '2026-10-04 14:26:36', '2026-10-04 14:26:36'),
(125, 17, 355, '2026-10-04 21:09:36', '2026-10-04 21:09:36'),
(126, 17, 367, '2026-10-05 02:10:36', '2026-10-05 02:10:36'),
(127, 17, 356, '2026-10-03 19:15:36', '2026-10-03 19:15:36'),
(128, 17, 372, '2026-10-04 04:48:36', '2026-10-04 04:48:36'),
(129, 18, 372, '2026-08-28 16:03:37', '2026-08-28 16:03:37'),
(130, 18, 349, '2026-08-27 18:44:37', '2026-08-27 18:44:37'),
(131, 18, 365, '2026-08-27 18:35:37', '2026-08-27 18:35:37'),
(132, 18, 371, '2026-08-27 23:39:37', '2026-08-27 23:39:37'),
(133, 18, 354, '2026-08-28 15:41:37', '2026-08-28 15:41:37'),
(134, 18, 350, '2026-08-27 22:53:37', '2026-08-27 22:53:37'),
(135, 18, 352, '2026-08-28 06:42:37', '2026-08-28 06:42:37'),
(136, 18, 361, '2026-08-27 07:22:37', '2026-08-27 07:22:37'),
(137, 19, 355, '2026-09-20 22:50:37', '2026-09-20 22:50:37'),
(138, 19, 367, '2026-09-19 09:30:37', '2026-09-19 09:30:37'),
(139, 19, 370, '2026-09-21 00:31:37', '2026-09-21 00:31:37'),
(140, 19, 360, '2026-09-21 02:48:37', '2026-09-21 02:48:37'),
(141, 21, 363, '2026-09-20 18:14:41', '2026-09-20 18:14:41'),
(142, 21, 353, '2026-09-20 07:56:41', '2026-09-20 07:56:41'),
(143, 21, 364, '2026-09-20 19:28:41', '2026-09-20 19:28:41'),
(144, 21, 347, '2026-09-20 18:16:41', '2026-09-20 18:16:41'),
(145, 21, 348, '2026-09-21 01:20:41', '2026-09-21 01:20:41'),
(146, 21, 374, '2026-09-20 04:08:41', '2026-09-20 04:08:41'),
(147, 21, 359, '2026-09-21 11:34:41', '2026-09-21 11:34:41'),
(148, 22, 347, '2026-09-21 16:08:43', '2026-09-21 16:08:43'),
(149, 22, 349, '2026-09-21 12:17:43', '2026-09-21 12:17:43'),
(150, 22, 365, '2026-09-21 05:59:43', '2026-09-21 05:59:43'),
(151, 22, 359, '2026-09-22 07:32:43', '2026-09-22 07:32:43'),
(152, 23, 355, '2026-09-02 08:24:43', '2026-09-02 08:24:43'),
(153, 23, 369, '2026-09-01 05:24:43', '2026-09-01 05:24:43'),
(154, 23, 351, '2026-09-01 04:01:43', '2026-09-01 04:01:43'),
(155, 23, 365, '2026-09-01 04:15:43', '2026-09-01 04:15:43'),
(156, 23, 350, '2026-09-01 05:39:43', '2026-09-01 05:39:43'),
(157, 23, 367, '2026-08-31 16:22:43', '2026-08-31 16:22:43'),
(158, 23, 358, '2026-09-01 20:18:43', '2026-09-01 20:18:43'),
(159, 24, 352, '2026-09-24 05:06:44', '2026-09-24 05:06:44'),
(160, 24, 366, '2026-09-24 08:30:44', '2026-09-24 08:30:44'),
(161, 24, 345, '2026-09-24 16:44:44', '2026-09-24 16:44:44'),
(162, 24, 349, '2026-09-24 22:02:44', '2026-09-24 22:02:44'),
(163, 25, 346, '2026-09-01 03:44:44', '2026-09-01 03:44:44'),
(164, 25, 345, '2026-09-01 20:00:44', '2026-09-01 20:00:44'),
(165, 26, 348, '2026-08-30 22:23:45', '2026-08-30 22:23:45'),
(166, 26, 352, '2026-08-30 11:05:45', '2026-08-30 11:05:45'),
(167, 27, 366, '2026-09-23 23:12:45', '2026-09-23 23:12:45'),
(168, 28, 366, '2026-08-26 20:34:49', '2026-08-26 20:34:49'),
(169, 28, 348, '2026-08-26 01:10:49', '2026-08-26 01:10:49'),
(170, 28, 370, '2026-08-27 00:52:49', '2026-08-27 00:52:49'),
(171, 28, 361, '2026-08-26 12:47:49', '2026-08-26 12:47:49'),
(172, 28, 374, '2026-08-26 11:17:49', '2026-08-26 11:17:49'),
(173, 28, 350, '2026-08-26 11:27:49', '2026-08-26 11:27:49'),
(174, 28, 345, '2026-08-25 13:20:49', '2026-08-25 13:20:49'),
(175, 28, 365, '2026-08-25 22:41:49', '2026-08-25 22:41:49'),
(176, 28, 352, '2026-08-25 11:18:49', '2026-08-25 11:18:49'),
(177, 28, 346, '2026-08-27 00:06:49', '2026-08-27 00:06:49'),
(178, 28, 355, '2026-08-26 20:54:49', '2026-08-26 20:54:49'),
(179, 28, 359, '2026-08-25 20:23:49', '2026-08-25 20:23:49'),
(180, 28, 362, '2026-08-26 10:38:49', '2026-08-26 10:38:49'),
(181, 28, 369, '2026-08-26 04:56:49', '2026-08-26 04:56:49'),
(182, 30, 345, '2026-09-29 13:50:53', '2026-09-29 13:50:53'),
(183, 30, 348, '2026-09-30 07:37:53', '2026-09-30 07:37:53'),
(184, 30, 365, '2026-09-29 04:09:53', '2026-09-29 04:09:53'),
(185, 30, 372, '2026-09-30 04:39:53', '2026-09-30 04:39:53'),
(186, 30, 346, '2026-09-30 11:30:53', '2026-09-30 11:30:53'),
(187, 30, 350, '2026-09-28 20:28:53', '2026-09-28 20:28:53'),
(188, 31, 369, '2026-08-24 01:34:53', '2026-08-24 01:34:53'),
(189, 31, 347, '2026-08-23 21:01:53', '2026-08-23 21:01:53'),
(190, 31, 351, '2026-08-24 19:52:53', '2026-08-24 19:52:53'),
(191, 31, 366, '2026-08-24 15:48:53', '2026-08-24 15:48:53'),
(192, 31, 358, '2026-08-24 10:41:53', '2026-08-24 10:41:53'),
(193, 31, 363, '2026-08-24 22:06:53', '2026-08-24 22:06:53'),
(194, 31, 353, '2026-08-24 04:59:53', '2026-08-24 04:59:53'),
(195, 31, 345, '2026-08-24 16:27:53', '2026-08-24 16:27:53'),
(196, 31, 371, '2026-08-25 09:00:53', '2026-08-25 09:00:53'),
(197, 31, 362, '2026-08-24 01:33:53', '2026-08-24 01:33:53'),
(198, 31, 355, '2026-08-25 10:20:53', '2026-08-25 10:20:53'),
(199, 31, 364, '2026-08-24 00:52:53', '2026-08-24 00:52:53'),
(200, 31, 357, '2026-08-24 09:02:53', '2026-08-24 09:02:53'),
(201, 31, 352, '2026-08-23 21:35:53', '2026-08-23 21:35:53'),
(202, 31, 359, '2026-08-25 09:46:53', '2026-08-25 09:46:53'),
(203, 31, 354, '2026-08-23 23:40:53', '2026-08-23 23:40:53'),
(204, 31, 370, '2026-08-25 03:19:53', '2026-08-25 03:19:53'),
(205, 31, 360, '2026-08-25 08:19:53', '2026-08-25 08:19:53'),
(206, 31, 356, '2026-08-24 13:45:53', '2026-08-24 13:45:53'),
(207, 31, 367, '2026-08-25 17:03:53', '2026-08-25 17:03:53'),
(208, 31, 350, '2026-08-25 13:26:53', '2026-08-25 13:26:53'),
(209, 31, 361, '2026-08-25 10:21:53', '2026-08-25 10:21:53'),
(210, 31, 368, '2026-08-24 14:00:53', '2026-08-24 14:00:53'),
(211, 34, 347, '2026-09-15 02:50:00', '2026-09-15 02:50:00'),
(212, 34, 353, '2026-09-15 14:15:00', '2026-09-15 14:15:00'),
(213, 34, 371, '2026-09-16 14:34:00', '2026-09-16 14:34:00'),
(214, 34, 368, '2026-09-14 21:09:00', '2026-09-14 21:09:00'),
(215, 34, 373, '2026-09-15 04:52:00', '2026-09-15 04:52:00'),
(216, 35, 370, '2026-09-12 08:54:00', '2026-09-12 08:54:00'),
(217, 36, 374, '2026-09-02 07:16:04', '2026-09-02 07:16:04'),
(218, 36, 363, '2026-09-02 15:23:04', '2026-09-02 15:23:04'),
(219, 36, 360, '2026-09-02 02:47:04', '2026-09-02 02:47:04'),
(220, 36, 347, '2026-09-03 12:47:04', '2026-09-03 12:47:04'),
(221, 36, 350, '2026-09-03 09:09:04', '2026-09-03 09:09:04'),
(222, 36, 369, '2026-09-02 07:08:04', '2026-09-02 07:08:04'),
(223, 36, 352, '2026-09-03 14:43:04', '2026-09-03 14:43:04'),
(224, 36, 373, '2026-09-02 16:31:04', '2026-09-02 16:31:04'),
(225, 36, 351, '2026-09-03 07:28:04', '2026-09-03 07:28:04'),
(226, 36, 368, '2026-09-02 02:44:04', '2026-09-02 02:44:04'),
(227, 36, 364, '2026-09-02 06:58:04', '2026-09-02 06:58:04'),
(228, 36, 365, '2026-09-03 15:13:04', '2026-09-03 15:13:04'),
(229, 37, 355, '2026-10-05 22:15:04', '2026-10-05 22:15:04'),
(230, 37, 345, '2026-10-05 23:00:04', '2026-10-05 23:00:04'),
(231, 37, 349, '2026-10-05 18:42:04', '2026-10-05 18:42:04'),
(232, 37, 353, '2026-10-05 08:35:04', '2026-10-05 08:35:04'),
(233, 37, 365, '2026-10-06 00:05:04', '2026-10-06 00:05:04'),
(234, 37, 364, '2026-10-06 04:00:04', '2026-10-06 04:00:04'),
(235, 37, 356, '2026-10-05 08:17:04', '2026-10-05 08:17:04'),
(236, 37, 373, '2026-10-06 12:11:04', '2026-10-06 12:11:04'),
(237, 38, 359, '2026-10-06 07:24:07', '2026-10-06 07:24:07'),
(238, 38, 373, '2026-10-07 01:56:31', '2026-10-07 01:56:31'),
(239, 39, 357, '2026-09-13 08:58:07', '2026-09-13 08:58:07'),
(240, 39, 361, '2026-09-13 02:16:07', '2026-09-13 02:16:07'),
(241, 39, 365, '2026-09-12 08:12:07', '2026-09-12 08:12:07'),
(242, 40, 367, '2026-10-01 15:38:11', '2026-10-01 15:38:11'),
(243, 40, 346, '2026-10-01 07:26:11', '2026-10-01 07:26:11'),
(244, 40, 355, '2026-10-01 18:54:11', '2026-10-01 18:54:11'),
(245, 40, 369, '2026-09-30 17:02:11', '2026-09-30 17:02:11'),
(246, 40, 347, '2026-09-30 14:16:11', '2026-09-30 14:16:11'),
(247, 40, 356, '2026-10-01 12:28:11', '2026-10-01 12:28:11'),
(248, 40, 353, '2026-10-01 07:10:11', '2026-10-01 07:10:11'),
(249, 41, 357, '2026-09-16 03:29:15', '2026-09-16 03:29:15'),
(250, 43, 353, '2026-10-02 11:32:19', '2026-10-02 11:32:19'),
(251, 43, 371, '2026-10-03 05:38:19', '2026-10-03 05:38:19'),
(252, 43, 370, '2026-10-02 01:53:19', '2026-10-02 01:53:19'),
(253, 43, 367, '2026-10-02 01:34:19', '2026-10-02 01:34:19'),
(254, 43, 363, '2026-10-02 18:32:19', '2026-10-02 18:32:19'),
(255, 43, 369, '2026-10-02 20:07:19', '2026-10-02 20:07:19'),
(256, 43, 373, '2026-10-03 08:30:19', '2026-10-03 08:30:19'),
(257, 43, 356, '2026-10-02 03:42:19', '2026-10-02 03:42:19'),
(258, 43, 352, '2026-10-02 23:27:19', '2026-10-02 23:27:19'),
(259, 43, 359, '2026-10-03 21:23:19', '2026-10-03 21:23:19'),
(260, 43, 345, '2026-10-03 17:00:19', '2026-10-03 17:00:19'),
(261, 43, 347, '2026-10-03 14:31:19', '2026-10-03 14:31:19'),
(262, 43, 361, '2026-10-02 18:29:19', '2026-10-02 18:29:19'),
(263, 43, 366, '2026-10-02 23:12:19', '2026-10-02 23:12:19'),
(264, 43, 368, '2026-10-03 02:03:19', '2026-10-03 02:03:19'),
(265, 43, 360, '2026-10-03 11:25:19', '2026-10-03 11:25:19'),
(266, 43, 355, '2026-10-03 18:08:19', '2026-10-03 18:08:19'),
(267, 43, 349, '2026-10-02 04:39:19', '2026-10-02 04:39:19'),
(268, 43, 358, '2026-10-03 15:44:19', '2026-10-03 15:44:19'),
(269, 43, 362, '2026-10-03 04:20:19', '2026-10-03 04:20:19'),
(270, 43, 350, '2026-10-03 09:07:19', '2026-10-03 09:07:19'),
(271, 43, 364, '2026-10-02 09:07:19', '2026-10-02 09:07:19'),
(272, 43, 346, '2026-10-03 10:28:19', '2026-10-03 10:28:19'),
(273, 43, 365, '2026-10-02 21:59:19', '2026-10-02 21:59:19'),
(274, 43, 374, '2026-10-02 03:18:19', '2026-10-02 03:18:19'),
(275, 44, 345, '2026-09-06 13:16:24', '2026-09-06 13:16:24'),
(276, 44, 351, '2026-09-07 06:40:24', '2026-09-07 06:40:24'),
(277, 44, 363, '2026-09-07 20:18:24', '2026-09-07 20:18:24'),
(278, 44, 370, '2026-09-07 17:53:24', '2026-09-07 17:53:24'),
(279, 44, 367, '2026-09-07 01:18:24', '2026-09-07 01:18:24'),
(280, 44, 356, '2026-09-07 06:19:24', '2026-09-07 06:19:24'),
(281, 44, 373, '2026-09-07 10:22:24', '2026-09-07 10:22:24'),
(282, 44, 350, '2026-09-06 20:15:24', '2026-09-06 20:15:24'),
(283, 44, 358, '2026-09-07 18:29:24', '2026-09-07 18:29:24'),
(284, 44, 355, '2026-09-06 17:33:24', '2026-09-06 17:33:24'),
(285, 44, 347, '2026-09-07 22:10:24', '2026-09-07 22:10:24'),
(286, 44, 364, '2026-09-07 14:17:24', '2026-09-07 14:17:24'),
(287, 44, 371, '2026-09-07 17:29:24', '2026-09-07 17:29:24'),
(288, 44, 349, '2026-09-08 00:11:24', '2026-09-08 00:11:24'),
(289, 44, 366, '2026-09-07 13:04:24', '2026-09-07 13:04:24'),
(290, 44, 362, '2026-09-06 17:51:24', '2026-09-06 17:51:24'),
(291, 44, 361, '2026-09-07 12:47:24', '2026-09-07 12:47:24'),
(292, 44, 354, '2026-09-07 16:35:24', '2026-09-07 16:35:24'),
(293, 44, 372, '2026-09-06 16:58:24', '2026-09-06 16:58:24'),
(294, 44, 352, '2026-09-06 21:45:24', '2026-09-06 21:45:24'),
(295, 44, 353, '2026-09-07 22:03:24', '2026-09-07 22:03:24'),
(296, 44, 360, '2026-09-08 02:09:24', '2026-09-08 02:09:24'),
(297, 44, 374, '2026-09-07 07:44:24', '2026-09-07 07:44:24'),
(298, 44, 369, '2026-09-06 17:33:24', '2026-09-06 17:33:24'),
(299, 44, 346, '2026-09-07 13:30:24', '2026-09-07 13:30:24'),
(300, 45, 356, '2026-09-21 16:16:27', '2026-09-21 16:16:27'),
(301, 45, 345, '2026-09-21 00:07:27', '2026-09-21 00:07:27'),
(302, 45, 346, '2026-09-21 06:16:27', '2026-09-21 06:16:27'),
(303, 45, 373, '2026-09-22 06:17:27', '2026-09-22 06:17:27'),
(304, 45, 349, '2026-09-20 20:42:27', '2026-09-20 20:42:27'),
(305, 45, 362, '2026-09-22 03:35:27', '2026-09-22 03:35:27'),
(306, 46, 353, '2026-09-14 18:19:30', '2026-09-14 18:19:30'),
(307, 46, 370, '2026-09-14 13:37:30', '2026-09-14 13:37:30'),
(308, 46, 373, '2026-09-14 14:52:30', '2026-09-14 14:52:30'),
(309, 46, 365, '2026-09-15 20:45:30', '2026-09-15 20:45:30'),
(310, 46, 363, '2026-09-15 18:51:30', '2026-09-15 18:51:30'),
(311, 46, 368, '2026-09-15 00:25:30', '2026-09-15 00:25:30'),
(312, 47, 345, '2026-10-04 01:16:31', '2026-10-04 01:16:31'),
(313, 47, 370, '2026-10-04 18:32:31', '2026-10-04 18:32:31'),
(314, 47, 359, '2026-10-03 20:52:31', '2026-10-03 20:52:31'),
(315, 47, 346, '2026-10-04 23:32:31', '2026-10-04 23:32:31'),
(316, 47, 347, '2026-10-04 05:33:31', '2026-10-04 05:33:31'),
(317, 47, 355, '2026-10-04 22:28:31', '2026-10-04 22:28:31'),
(318, 48, 359, '2026-10-05 11:01:31', '2026-10-05 11:01:31'),
(319, 48, 351, '2026-10-05 14:43:31', '2026-10-05 14:43:31'),
(320, 48, 372, '2026-10-05 04:11:31', '2026-10-05 04:11:31'),
(321, 48, 357, '2026-10-05 05:21:31', '2026-10-05 05:21:31'),
(322, 48, 365, '2026-10-06 02:42:31', '2026-10-06 02:42:31'),
(323, 48, 363, '2026-10-05 04:09:31', '2026-10-05 04:09:31'),
(324, 48, 356, '2026-10-06 01:17:31', '2026-10-06 01:17:31'),
(325, 48, 345, '2026-10-05 22:55:31', '2026-10-05 22:55:31'),
(326, 48, 353, '2026-10-06 00:15:31', '2026-10-06 00:15:31'),
(327, 48, 346, '2026-10-05 08:07:31', '2026-10-05 08:07:31'),
(328, 49, 369, '2026-10-06 03:29:31', '2026-10-06 03:29:31'),
(329, 49, 350, '2026-10-06 13:56:31', '2026-10-06 13:56:31'),
(330, 49, 368, '2026-10-06 11:47:31', '2026-10-06 11:47:31'),
(331, 49, 354, '2026-10-06 18:19:31', '2026-10-06 18:19:31'),
(332, 49, 348, '2026-10-07 01:56:31', '2026-10-07 01:56:31'),
(333, 49, 374, '2026-10-07 01:56:31', '2026-10-07 01:56:31'),
(334, 49, 364, '2026-10-07 01:09:31', '2026-10-07 01:09:31'),
(335, 49, 349, '2026-10-06 11:31:31', '2026-10-06 11:31:31'),
(336, 49, 373, '2026-10-06 21:40:31', '2026-10-06 21:40:31'),
(337, 49, 372, '2026-10-06 16:17:31', '2026-10-06 16:17:31'),
(338, 49, 345, '2026-10-06 08:20:31', '2026-10-06 08:20:31'),
(339, 49, 371, '2026-10-06 04:16:31', '2026-10-06 04:16:31');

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
(23, 1),
(39, 1),
(48, 1),
(49, 1),
(2, 2),
(19, 2),
(29, 2),
(23, 3),
(31, 3),
(37, 3),
(17, 4),
(22, 4),
(30, 4),
(15, 5),
(23, 5),
(33, 5),
(17, 8),
(18, 8),
(28, 8),
(33, 8),
(7, 9),
(18, 9),
(40, 9),
(1, 10),
(14, 10),
(2, 13),
(12, 13),
(25, 13),
(31, 13),
(1, 14),
(4, 14),
(12, 14),
(14, 14),
(15, 14),
(21, 14),
(35, 14),
(37, 14),
(49, 14),
(4, 15),
(12, 15),
(13, 15),
(17, 15),
(22, 15),
(36, 15),
(38, 15),
(48, 15),
(7, 17),
(19, 17),
(38, 17),
(48, 17),
(2, 18),
(8, 18),
(27, 18),
(22, 21),
(28, 21),
(40, 21),
(49, 21),
(4, 22),
(11, 22),
(35, 22),
(39, 22),
(33, 23),
(35, 23);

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
(1, 346, 'App\\Models\\Post', 36, 'wrong_info', 'Some of the answers are wrong.', 'pending', NULL, NULL, '2026-10-07 01:56:31', '2026-10-07 01:56:31'),
(2, 357, 'App\\Models\\Post', 12, 'spam', NULL, 'pending', NULL, NULL, '2026-10-07 01:56:31', '2026-10-07 01:56:31'),
(3, 356, 'App\\Models\\Post', 12, 'copyright', 'Not related to studying.', 'pending', NULL, NULL, '2026-10-07 01:56:31', '2026-10-07 01:56:31'),
(4, 373, 'App\\Models\\Post', 37, 'other', NULL, 'pending', NULL, NULL, '2026-10-07 01:56:31', '2026-10-07 01:56:31'),
(5, 369, 'App\\Models\\Post', 37, 'wrong_info', 'Some of the answers are wrong.', 'pending', NULL, NULL, '2026-10-07 01:56:31', '2026-10-07 01:56:31'),
(6, 347, 'App\\Models\\Post', 43, 'copyright', 'Not related to studying.', 'pending', NULL, NULL, '2026-10-07 01:56:31', '2026-10-07 01:56:31'),
(7, 345, 'App\\Models\\Post', 43, 'other', NULL, 'pending', NULL, NULL, '2026-10-07 01:56:31', '2026-10-07 01:56:31'),
(8, 368, 'App\\Models\\StudySet', 45, 'wrong_info', 'Some of the answers are wrong.', 'pending', NULL, NULL, '2026-10-07 01:56:31', '2026-10-07 01:56:31'),
(9, 361, 'App\\Models\\StudySet', 47, 'inappropriate', 'This looks copied from a textbook.', 'pending', NULL, NULL, '2026-10-07 01:56:31', '2026-10-07 01:56:31'),
(10, 358, 'App\\Models\\StudySet', 43, 'inappropriate', 'This looks copied from a textbook.', 'pending', NULL, NULL, '2026-10-07 01:56:31', '2026-10-07 01:56:31');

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
(1, 'Class Project', 'https://api.dicebear.com/9.x/initials/png?seed=class-project&size=96', 'Prepare for the national exam', 'Thousands of past-paper questions for Form 4. Practise anywhere, even offline.', 'https://picsum.photos/seed/ilays-ad0/900/500', 'Get the app', 'https://kulmiss.com', 1, 3, '2026-10-04 01:56:31', '2026-11-06 01:56:31', 1, 0, '2026-10-07 01:56:31', '2026-10-10 02:23:24'),
(2, 'Class Lite', 'https://api.dicebear.com/9.x/initials/png?seed=class-lite&size=96', 'Light on data, big on practice', 'The same exam questions in a smaller app for older phones.', 'https://picsum.photos/seed/ilays-ad1/900/500', 'Try it free', 'https://kulmiss.com', 1, 2, '2026-10-04 01:56:31', '2026-11-06 01:56:31', 0, 0, '2026-10-07 01:56:31', '2026-10-07 01:56:31'),
(3, 'Kulmiss', 'https://api.dicebear.com/9.x/initials/png?seed=kulmiss&size=96', 'Somali learning apps', 'Faith, general knowledge and school apps — all in Somali.', 'https://picsum.photos/seed/ilays-ad2/900/500', 'See all apps', 'https://kulmiss.com', 1, 1, '2026-10-04 01:56:31', '2026-11-06 01:56:31', 0, 0, '2026-10-07 01:56:31', '2026-10-07 01:56:31'),
(4, 'QalinUp', NULL, '🏆 Leaderboards are here!', 'Play Match or Speed Round on any set and see where you rank against everyone. Can you reach #1?', NULL, 'Play now', 'http://127.0.0.1:8000/s/2?play=match', 1, 1000, '2026-10-10 05:24:19', '2026-10-24 05:24:19', 0, 0, '2026-10-10 05:24:19', '2026-10-10 05:24:19');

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
(1, 345, 18, NULL, 374, 20, 277, '2026-10-03', 17, 6, '2026-10-03 14:35:00'),
(2, 345, 42, NULL, 359, 21, 800, '2026-10-02', 20, 5, '2026-10-02 17:01:00'),
(3, 345, 58, NULL, 314, 20, 761, '2026-10-01', 8, 4, '2026-10-01 05:34:00'),
(4, 345, 28, NULL, 354, 19, 99, '2026-09-30', 21, 3, '2026-09-30 18:56:00'),
(5, 345, 46, NULL, 357, 15, 356, '2026-09-29', 8, 2, '2026-09-29 05:51:00'),
(6, 345, 43, NULL, 366, 4, 762, '2026-09-28', 20, 1, '2026-09-28 17:18:00'),
(7, 345, 6, NULL, 350, 22, 884, '2026-09-27', 17, 7, '2026-09-27 14:46:00'),
(8, 345, 43, NULL, 366, 15, 155, '2026-09-26', 14, 6, '2026-09-26 11:54:00'),
(9, 345, 31, NULL, 372, 16, 799, '2026-09-25', 22, 5, '2026-09-25 19:35:00'),
(10, 345, 51, NULL, 362, 10, 91, '2026-09-24', 16, 4, '2026-09-24 13:33:00'),
(11, 345, 12, NULL, 362, 19, 299, '2026-09-07', 14, 1, '2026-09-07 11:14:00'),
(12, 345, 22, NULL, 372, 23, 195, '2026-08-30', 22, 7, '2026-08-30 19:27:00'),
(13, 345, 18, NULL, 374, 22, 896, '2026-09-10', 16, 4, '2026-09-10 13:15:00'),
(14, 345, 61, NULL, 314, 19, 171, '2026-08-27', 16, 4, '2026-08-27 13:54:00'),
(15, 345, 4, NULL, 366, 21, 564, '2026-09-25', 20, 5, '2026-09-25 17:43:00'),
(16, 345, 61, NULL, 314, 19, 773, '2026-08-11', 6, 2, '2026-08-11 03:42:00'),
(17, 345, 15, NULL, 353, 17, 701, '2026-09-29', 20, 2, '2026-09-29 17:09:00'),
(18, 345, 59, NULL, 314, 20, 363, '2026-09-09', 14, 3, '2026-09-09 11:50:00'),
(19, 345, 15, NULL, 353, 11, 703, '2026-09-22', 17, 2, '2026-09-22 14:59:00'),
(20, 346, 38, NULL, 361, 24, 398, '2026-10-04', 14, 7, '2026-10-04 11:31:00'),
(21, 346, 43, NULL, 366, 20, 498, '2026-10-03', 19, 6, '2026-10-03 16:30:00'),
(22, 346, 48, NULL, 371, 11, 169, '2026-10-02', 17, 5, '2026-10-02 14:50:00'),
(23, 346, 45, NULL, 350, 15, 792, '2026-10-01', 23, 4, '2026-10-01 20:07:00'),
(24, 346, 54, NULL, 353, 16, 825, '2026-09-30', 20, 3, '2026-09-30 17:25:00'),
(25, 346, 3, NULL, 359, 20, 698, '2026-09-29', 21, 2, '2026-09-29 18:26:00'),
(26, 346, 21, NULL, 365, 15, 135, '2026-09-20', 22, 7, '2026-09-20 19:12:00'),
(27, 346, 6, NULL, 350, 10, 533, '2026-09-27', 6, 7, '2026-09-27 03:02:00'),
(28, 346, 21, NULL, 365, 20, 739, '2026-08-28', 22, 5, '2026-08-28 19:31:00'),
(29, 346, 13, NULL, 369, 13, 726, '2026-09-09', 17, 3, '2026-09-09 14:24:00'),
(30, 346, 18, NULL, 374, 19, 186, '2026-08-16', 19, 7, '2026-08-16 16:00:00'),
(31, 346, 49, NULL, 348, 15, 605, '2026-08-16', 6, 7, '2026-08-16 03:58:00'),
(32, 347, 13, NULL, 369, 21, 705, '2026-10-02', 8, 5, '2026-10-02 05:24:00'),
(33, 347, 7, NULL, 357, 14, 604, '2026-10-01', 20, 4, '2026-10-01 17:54:00'),
(34, 347, 27, NULL, 347, 18, 575, '2026-09-30', 21, 3, '2026-09-30 18:59:00'),
(35, 347, 21, NULL, 365, 6, 459, '2026-09-20', 22, 7, '2026-09-20 19:50:00'),
(36, 347, 18, NULL, 374, 16, 621, '2026-09-20', 23, 7, '2026-09-20 20:30:00'),
(37, 347, 45, NULL, 350, 16, 243, '2026-08-28', 22, 5, '2026-08-28 19:56:00'),
(38, 347, 46, NULL, 357, 14, 851, '2026-09-12', 6, 6, '2026-09-12 03:23:00'),
(39, 347, 10, NULL, 348, 18, 805, '2026-09-26', 22, 6, '2026-09-26 19:31:00'),
(40, 347, 3, NULL, 359, 19, 280, '2026-08-22', 8, 6, '2026-08-22 05:55:00'),
(41, 347, 13, NULL, 369, 16, 435, '2026-08-20', 16, 4, '2026-08-20 13:21:00'),
(42, 347, 43, NULL, 366, 10, 327, '2026-08-24', 20, 1, '2026-08-24 17:01:00'),
(43, 347, 33, NULL, 356, 22, 756, '2026-09-06', 19, 7, '2026-09-06 16:18:00'),
(44, 347, 24, NULL, 356, 17, 487, '2026-08-15', 14, 6, '2026-08-15 11:48:00'),
(45, 347, 51, NULL, 362, 25, 381, '2026-09-17', 6, 4, '2026-09-17 03:18:00'),
(46, 347, 13, NULL, 369, 9, 224, '2026-09-28', 22, 1, '2026-09-28 19:52:00'),
(47, 347, 57, NULL, 314, 20, 287, '2026-08-13', 21, 4, '2026-08-13 18:20:00'),
(48, 347, 18, NULL, 374, 25, 79, '2026-09-07', 16, 1, '2026-09-07 13:34:00'),
(49, 347, 12, NULL, 362, 13, 483, '2026-09-22', 23, 2, '2026-09-22 20:01:00'),
(50, 347, 10, NULL, 348, 13, 779, '2026-09-27', 20, 7, '2026-09-27 17:57:00'),
(51, 348, 22, NULL, 372, 14, 621, '2026-10-04', 20, 7, '2026-10-04 17:27:00'),
(52, 348, 55, NULL, 360, 9, 196, '2026-10-03', 22, 6, '2026-10-03 19:10:00'),
(53, 348, 10, NULL, 348, 18, 616, '2026-10-02', 8, 5, '2026-10-02 05:44:00'),
(54, 348, 36, NULL, 347, 25, 154, '2026-10-01', 20, 4, '2026-10-01 17:41:00'),
(55, 348, 27, NULL, 347, 21, 618, '2026-09-30', 8, 3, '2026-09-30 05:38:00'),
(56, 348, 26, NULL, 370, 13, 442, '2026-09-29', 20, 2, '2026-09-29 17:11:00'),
(57, 348, 60, NULL, 314, 15, 313, '2026-09-28', 22, 1, '2026-09-28 19:31:00'),
(58, 348, 22, NULL, 372, 20, 616, '2026-09-27', 20, 7, '2026-09-27 17:18:00'),
(59, 348, 2, NULL, 352, 21, 447, '2026-09-26', 14, 6, '2026-09-26 11:32:00'),
(60, 348, 42, NULL, 359, 15, 406, '2026-09-25', 20, 5, '2026-09-25 17:51:00'),
(61, 348, 42, NULL, 359, 12, 295, '2026-09-24', 23, 4, '2026-09-24 20:08:00'),
(62, 348, 46, NULL, 357, 23, 762, '2026-08-26', 17, 3, '2026-08-26 14:49:00'),
(63, 348, 28, NULL, 354, 4, 421, '2026-09-27', 19, 7, '2026-09-27 16:52:00'),
(64, 348, 10, NULL, 348, 7, 429, '2026-08-11', 16, 2, '2026-08-11 13:41:00'),
(65, 348, 59, NULL, 314, 10, 382, '2026-09-29', 19, 2, '2026-09-29 16:57:00'),
(66, 348, 49, NULL, 348, 8, 358, '2026-10-01', 21, 4, '2026-10-01 18:25:00'),
(67, 348, 2, NULL, 352, 11, 652, '2026-09-19', 20, 6, '2026-09-19 17:04:00'),
(68, 348, 51, NULL, 362, 6, 153, '2026-09-17', 6, 4, '2026-09-17 03:09:00'),
(69, 348, 17, NULL, 367, 15, 598, '2026-09-20', 16, 7, '2026-09-20 13:58:00'),
(70, 348, 15, NULL, 353, 17, 462, '2026-09-20', 20, 7, '2026-09-20 17:05:00'),
(71, 348, 40, NULL, 345, 4, 379, '2026-09-11', 20, 5, '2026-09-11 17:20:00'),
(72, 348, 58, NULL, 314, 7, 105, '2026-08-27', 22, 4, '2026-08-27 19:39:00'),
(73, 349, 39, NULL, 368, 25, 196, '2026-10-04', 20, 7, '2026-10-04 17:21:00'),
(74, 349, 18, NULL, 374, 16, 155, '2026-09-23', 20, 3, '2026-09-23 17:50:00'),
(75, 349, 59, NULL, 314, 15, 513, '2026-09-26', 14, 6, '2026-09-26 11:45:00'),
(76, 349, 18, NULL, 374, 22, 413, '2026-08-17', 22, 1, '2026-08-17 19:18:00'),
(77, 349, 36, NULL, 347, 20, 542, '2026-09-21', 6, 1, '2026-09-21 03:43:00'),
(78, 349, 29, NULL, 358, 19, 791, '2026-08-22', 8, 6, '2026-08-22 05:29:00'),
(79, 349, 42, NULL, 359, 19, 464, '2026-09-02', 22, 3, '2026-09-02 19:35:00'),
(80, 349, 38, NULL, 361, 9, 370, '2026-08-13', 17, 4, '2026-08-13 14:44:00'),
(81, 349, 61, NULL, 314, 12, 171, '2026-08-24', 23, 1, '2026-08-24 20:17:00'),
(82, 349, 26, NULL, 370, 18, 318, '2026-09-20', 20, 7, '2026-09-20 17:46:00'),
(83, 349, 18, NULL, 374, 16, 674, '2026-09-14', 16, 1, '2026-09-14 13:23:00'),
(84, 349, 28, NULL, 354, 22, 567, '2026-09-17', 6, 4, '2026-09-17 03:41:00'),
(85, 349, 21, NULL, 365, 20, 104, '2026-08-13', 14, 4, '2026-08-13 11:45:00'),
(86, 350, 36, NULL, 347, 20, 805, '2026-10-07', 16, 3, '2026-10-07 13:44:00'),
(87, 350, 3, NULL, 359, 5, 855, '2026-10-06', 23, 2, '2026-10-06 20:18:00'),
(88, 350, 44, NULL, 373, 13, 446, '2026-10-05', 8, 1, '2026-10-05 05:46:00'),
(89, 350, 56, NULL, 367, 14, 786, '2026-10-04', 20, 7, '2026-10-04 17:52:00'),
(90, 350, 35, NULL, 370, 19, 568, '2026-10-03', 21, 6, '2026-10-03 18:56:00'),
(91, 350, 15, NULL, 353, 18, 501, '2026-10-02', 6, 5, '2026-10-02 03:51:00'),
(92, 350, 26, NULL, 370, 15, 660, '2026-10-01', 14, 4, '2026-10-01 11:54:00'),
(93, 350, 40, NULL, 345, 9, 580, '2026-09-30', 16, 3, '2026-09-30 13:31:00'),
(94, 350, 31, NULL, 372, 6, 337, '2026-09-22', 8, 2, '2026-09-22 05:54:00'),
(95, 350, 13, NULL, 369, 24, 357, '2026-09-24', 14, 4, '2026-09-24 11:58:00'),
(96, 350, 15, NULL, 353, 11, 858, '2026-08-19', 19, 3, '2026-08-19 16:25:00'),
(97, 350, 2, NULL, 352, 4, 470, '2026-09-22', 6, 2, '2026-09-22 03:34:00'),
(98, 350, 61, NULL, 314, 12, 224, '2026-09-30', 16, 3, '2026-09-30 13:18:00'),
(99, 350, 31, NULL, 372, 5, 178, '2026-09-04', 21, 5, '2026-09-04 18:41:00'),
(100, 350, 29, NULL, 358, 24, 722, '2026-08-18', 17, 2, '2026-08-18 14:01:00'),
(101, 351, 34, NULL, 363, 22, 191, '2026-10-05', 16, 1, '2026-10-05 13:08:00'),
(102, 351, 15, NULL, 353, 8, 102, '2026-10-04', 23, 7, '2026-10-04 20:05:00'),
(103, 351, 45, NULL, 350, 24, 438, '2026-10-03', 17, 6, '2026-10-03 14:33:00'),
(104, 351, 4, NULL, 366, 7, 581, '2026-10-02', 23, 5, '2026-10-02 20:47:00'),
(105, 351, 28, NULL, 354, 22, 615, '2026-10-01', 17, 4, '2026-10-01 14:12:00'),
(106, 351, 56, NULL, 367, 16, 271, '2026-09-30', 22, 3, '2026-09-30 19:41:00'),
(107, 351, 25, NULL, 363, 17, 677, '2026-09-29', 23, 2, '2026-09-29 20:11:00'),
(108, 351, 11, NULL, 355, 14, 222, '2026-09-28', 20, 1, '2026-09-28 17:51:00'),
(109, 351, 26, NULL, 370, 18, 487, '2026-09-27', 23, 7, '2026-09-27 20:03:00'),
(110, 351, 54, NULL, 353, 6, 237, '2026-09-26', 21, 6, '2026-09-26 18:06:00'),
(111, 351, 35, NULL, 370, 16, 234, '2026-09-25', 21, 5, '2026-09-25 18:53:00'),
(112, 351, 44, NULL, 373, 21, 711, '2026-09-09', 16, 3, '2026-09-09 13:40:00'),
(113, 351, 27, NULL, 347, 19, 824, '2026-08-13', 6, 4, '2026-08-13 03:53:00'),
(114, 351, 39, NULL, 368, 25, 251, '2026-08-22', 20, 6, '2026-08-22 17:59:00'),
(115, 351, 29, NULL, 358, 19, 775, '2026-09-28', 23, 1, '2026-09-28 20:42:00'),
(116, 351, 59, NULL, 314, 14, 537, '2026-09-30', 6, 3, '2026-09-30 03:39:00'),
(117, 351, 53, NULL, 346, 25, 245, '2026-09-12', 8, 6, '2026-09-12 05:30:00'),
(118, 351, 44, NULL, 373, 11, 712, '2026-09-24', 6, 4, '2026-09-24 03:53:00'),
(119, 351, 38, NULL, 361, 19, 162, '2026-09-11', 20, 5, '2026-09-11 17:05:00'),
(120, 351, 9, NULL, 371, 13, 166, '2026-09-02', 20, 3, '2026-09-02 17:08:00'),
(121, 351, 24, NULL, 356, 17, 133, '2026-09-25', 14, 5, '2026-09-25 11:11:00'),
(122, 351, 43, NULL, 366, 19, 443, '2026-08-31', 20, 1, '2026-08-31 17:09:00'),
(123, 351, 27, NULL, 347, 11, 359, '2026-09-17', 6, 4, '2026-09-17 03:08:00'),
(124, 352, 25, NULL, 363, 22, 823, '2026-10-05', 16, 1, '2026-10-05 13:14:00'),
(125, 352, 44, NULL, 373, 20, 111, '2026-10-04', 6, 7, '2026-10-04 03:42:00'),
(126, 352, 54, NULL, 353, 11, 401, '2026-10-03', 20, 6, '2026-10-03 17:57:00'),
(127, 352, 20, NULL, 358, 19, 761, '2026-10-02', 17, 5, '2026-10-02 14:01:00'),
(128, 352, 17, NULL, 367, 23, 892, '2026-10-01', 16, 4, '2026-10-01 13:05:00'),
(129, 352, 49, NULL, 348, 18, 277, '2026-09-30', 14, 3, '2026-09-30 11:43:00'),
(130, 352, 42, NULL, 359, 19, 413, '2026-09-29', 8, 2, '2026-09-29 05:04:00'),
(131, 352, 18, NULL, 374, 25, 685, '2026-09-28', 6, 1, '2026-09-28 03:51:00'),
(132, 352, 33, NULL, 356, 16, 708, '2026-09-27', 21, 7, '2026-09-27 18:07:00'),
(133, 352, 31, NULL, 372, 19, 191, '2026-08-15', 14, 6, '2026-08-15 11:06:00'),
(134, 352, 42, NULL, 359, 15, 409, '2026-09-06', 16, 7, '2026-09-06 13:47:00'),
(135, 352, 60, NULL, 314, 20, 859, '2026-08-17', 21, 1, '2026-08-17 18:12:00'),
(136, 352, 57, NULL, 314, 16, 696, '2026-09-08', 14, 2, '2026-09-08 11:48:00'),
(137, 352, 49, NULL, 348, 15, 413, '2026-09-25', 14, 5, '2026-09-25 11:17:00'),
(138, 352, 11, NULL, 355, 10, 253, '2026-09-09', 21, 3, '2026-09-09 18:41:00'),
(139, 352, 48, NULL, 371, 20, 338, '2026-09-12', 8, 6, '2026-09-12 05:27:00'),
(140, 353, 27, NULL, 347, 10, 461, '2026-10-02', 19, 5, '2026-10-02 16:18:00'),
(141, 353, 57, NULL, 314, 25, 704, '2026-10-01', 16, 4, '2026-10-01 13:38:00'),
(142, 353, 6, NULL, 350, 7, 543, '2026-09-30', 6, 3, '2026-09-30 03:54:00'),
(143, 353, 12, NULL, 362, 24, 830, '2026-09-29', 19, 2, '2026-09-29 16:15:00'),
(144, 353, 47, NULL, 364, 8, 86, '2026-08-08', 19, 6, '2026-08-08 16:47:00'),
(145, 353, 20, NULL, 358, 14, 846, '2026-08-11', 14, 2, '2026-08-11 11:45:00'),
(146, 353, 42, NULL, 359, 21, 350, '2026-09-24', 23, 4, '2026-09-24 20:53:00'),
(147, 353, 47, NULL, 364, 14, 89, '2026-08-11', 8, 2, '2026-08-11 05:10:00'),
(148, 353, 7, NULL, 357, 11, 669, '2026-10-01', 20, 4, '2026-10-01 17:09:00'),
(149, 353, 35, NULL, 370, 18, 326, '2026-08-15', 14, 6, '2026-08-15 11:10:00'),
(150, 353, 43, NULL, 366, 8, 870, '2026-08-13', 6, 4, '2026-08-13 03:23:00'),
(151, 353, 17, NULL, 367, 13, 205, '2026-08-09', 21, 7, '2026-08-09 18:37:00'),
(152, 353, 16, NULL, 360, 24, 722, '2026-09-08', 20, 2, '2026-09-08 17:22:00'),
(153, 353, 49, NULL, 348, 12, 374, '2026-09-01', 23, 2, '2026-09-01 20:17:00'),
(154, 353, 58, NULL, 314, 10, 880, '2026-08-12', 16, 3, '2026-08-12 13:33:00'),
(155, 353, 24, NULL, 356, 25, 116, '2026-08-09', 14, 7, '2026-08-09 11:28:00'),
(156, 353, 26, NULL, 370, 12, 665, '2026-08-22', 22, 6, '2026-08-22 19:55:00'),
(157, 353, 56, NULL, 367, 6, 114, '2026-08-15', 21, 6, '2026-08-15 18:28:00'),
(158, 353, 39, NULL, 368, 7, 793, '2026-10-01', 14, 4, '2026-10-01 11:18:00'),
(159, 353, 4, NULL, 366, 22, 259, '2026-09-10', 23, 4, '2026-09-10 20:12:00'),
(160, 353, 7, NULL, 357, 11, 765, '2026-09-02', 17, 3, '2026-09-02 14:56:00'),
(161, 353, 27, NULL, 347, 4, 146, '2026-09-05', 19, 6, '2026-09-05 16:56:00'),
(162, 354, 4, NULL, 366, 17, 817, '2026-10-04', 8, 7, '2026-10-04 05:59:00'),
(163, 354, 35, NULL, 370, 16, 258, '2026-10-03', 21, 6, '2026-10-03 18:07:00'),
(164, 354, 21, NULL, 365, 21, 179, '2026-10-02', 21, 5, '2026-10-02 18:50:00'),
(165, 354, 7, NULL, 357, 24, 94, '2026-10-01', 6, 4, '2026-10-01 03:27:00'),
(166, 354, 2, NULL, 352, 20, 348, '2026-09-30', 23, 3, '2026-09-30 20:40:00'),
(167, 354, 48, NULL, 371, 20, 761, '2026-09-29', 17, 2, '2026-09-29 14:17:00'),
(168, 354, 6, NULL, 350, 18, 118, '2026-09-28', 23, 1, '2026-09-28 20:45:00'),
(169, 354, 7, NULL, 357, 23, 477, '2026-09-01', 22, 2, '2026-09-01 19:37:00'),
(170, 354, 17, NULL, 367, 11, 590, '2026-09-21', 21, 1, '2026-09-21 18:13:00'),
(171, 354, 60, NULL, 314, 17, 562, '2026-08-13', 16, 4, '2026-08-13 13:19:00'),
(172, 354, 4, NULL, 366, 19, 374, '2026-09-08', 23, 2, '2026-09-08 20:32:00'),
(173, 354, 2, NULL, 352, 23, 263, '2026-08-29', 23, 6, '2026-08-29 20:09:00'),
(174, 355, 9, NULL, 371, 17, 130, '2026-10-04', 21, 7, '2026-10-04 18:22:00'),
(175, 355, 42, NULL, 359, 7, 508, '2026-09-19', 8, 6, '2026-09-19 05:48:00'),
(176, 355, 24, NULL, 356, 25, 369, '2026-08-12', 19, 3, '2026-08-12 16:10:00'),
(177, 355, 11, NULL, 355, 4, 106, '2026-09-03', 23, 4, '2026-09-03 20:05:00'),
(178, 355, 48, NULL, 371, 13, 476, '2026-09-09', 19, 3, '2026-09-09 16:35:00'),
(179, 355, 17, NULL, 367, 15, 660, '2026-09-22', 21, 2, '2026-09-22 18:37:00'),
(180, 355, 26, NULL, 370, 25, 517, '2026-09-28', 19, 1, '2026-09-28 16:35:00'),
(181, 356, 47, NULL, 364, 25, 201, '2026-10-04', 17, 7, '2026-10-04 14:38:00'),
(182, 356, 53, NULL, 346, 12, 394, '2026-10-03', 14, 6, '2026-10-03 11:51:00'),
(183, 356, 57, NULL, 314, 10, 329, '2026-10-02', 20, 5, '2026-10-02 17:03:00'),
(184, 356, 61, NULL, 314, 4, 866, '2026-09-18', 16, 5, '2026-09-18 13:00:00'),
(185, 356, 48, NULL, 371, 23, 415, '2026-08-24', 20, 1, '2026-08-24 17:06:00'),
(186, 356, 2, NULL, 352, 9, 668, '2026-08-23', 19, 7, '2026-08-23 16:38:00'),
(187, 356, 4, NULL, 366, 21, 397, '2026-09-20', 21, 7, '2026-09-20 18:56:00'),
(188, 356, 18, NULL, 374, 25, 710, '2026-09-08', 17, 2, '2026-09-08 14:38:00'),
(189, 356, 6, NULL, 350, 22, 203, '2026-09-27', 19, 7, '2026-09-27 16:24:00'),
(190, 356, 54, NULL, 353, 10, 662, '2026-08-24', 23, 1, '2026-08-24 20:50:00'),
(191, 356, 2, NULL, 352, 18, 660, '2026-08-09', 14, 7, '2026-08-09 11:10:00'),
(192, 356, 13, NULL, 369, 8, 61, '2026-09-05', 20, 6, '2026-09-05 17:19:00'),
(193, 356, 15, NULL, 353, 17, 646, '2026-09-04', 6, 5, '2026-09-04 03:56:00'),
(194, 356, 11, NULL, 355, 23, 646, '2026-08-12', 20, 3, '2026-08-12 17:50:00'),
(195, 356, 21, NULL, 365, 20, 835, '2026-09-29', 22, 2, '2026-09-29 19:51:00'),
(196, 356, 35, NULL, 370, 8, 891, '2026-08-13', 16, 4, '2026-08-13 13:30:00'),
(197, 356, 48, NULL, 371, 17, 600, '2026-09-24', 6, 4, '2026-09-24 03:04:00'),
(198, 356, 3, NULL, 359, 18, 304, '2026-09-04', 17, 5, '2026-09-04 14:35:00'),
(199, 356, 53, NULL, 346, 11, 635, '2026-08-24', 21, 1, '2026-08-24 18:04:00'),
(200, 356, 22, NULL, 372, 16, 70, '2026-08-25', 16, 2, '2026-08-25 13:47:00'),
(201, 357, 35, NULL, 370, 25, 599, '2026-10-04', 22, 7, '2026-10-04 19:33:00'),
(202, 357, 11, NULL, 355, 13, 595, '2026-10-03', 20, 6, '2026-10-03 17:09:00'),
(203, 357, 11, NULL, 355, 10, 203, '2026-10-02', 22, 5, '2026-10-02 19:12:00'),
(204, 357, 44, NULL, 373, 25, 155, '2026-10-01', 20, 4, '2026-10-01 17:17:00'),
(205, 357, 53, NULL, 346, 21, 771, '2026-09-30', 19, 3, '2026-09-30 16:27:00'),
(206, 357, 12, NULL, 362, 14, 370, '2026-09-29', 16, 2, '2026-09-29 13:47:00'),
(207, 357, 37, NULL, 354, 4, 675, '2026-09-28', 17, 1, '2026-09-28 14:40:00'),
(208, 357, 49, NULL, 348, 10, 653, '2026-09-06', 6, 7, '2026-09-06 03:37:00'),
(209, 357, 39, NULL, 368, 5, 293, '2026-09-07', 19, 1, '2026-09-07 16:09:00'),
(210, 357, 11, NULL, 355, 8, 281, '2026-09-28', 6, 1, '2026-09-28 03:41:00'),
(211, 357, 25, NULL, 363, 18, 315, '2026-08-28', 19, 5, '2026-08-28 16:42:00'),
(212, 357, 29, NULL, 358, 16, 517, '2026-09-26', 19, 6, '2026-09-26 16:17:00'),
(213, 357, 20, NULL, 358, 22, 257, '2026-08-15', 16, 6, '2026-08-15 13:30:00'),
(214, 357, 39, NULL, 368, 13, 598, '2026-09-03', 14, 4, '2026-09-03 11:10:00'),
(215, 357, 39, NULL, 368, 11, 120, '2026-08-23', 14, 7, '2026-08-23 11:54:00'),
(216, 357, 43, NULL, 366, 8, 639, '2026-09-04', 14, 5, '2026-09-04 11:03:00'),
(217, 357, 18, NULL, 374, 9, 531, '2026-08-26', 20, 3, '2026-08-26 17:11:00'),
(218, 357, 40, NULL, 345, 12, 696, '2026-09-09', 14, 3, '2026-09-09 11:31:00'),
(219, 357, 61, NULL, 314, 5, 638, '2026-08-29', 20, 6, '2026-08-29 17:59:00'),
(220, 358, 60, NULL, 314, 15, 357, '2026-10-04', 14, 7, '2026-10-04 11:48:00'),
(221, 358, 35, NULL, 370, 20, 467, '2026-10-03', 23, 6, '2026-10-03 20:59:00'),
(222, 358, 11, NULL, 355, 5, 188, '2026-10-02', 22, 5, '2026-10-02 19:33:00'),
(223, 358, 43, NULL, 366, 13, 154, '2026-10-01', 17, 4, '2026-10-01 14:59:00'),
(224, 358, 6, NULL, 350, 7, 139, '2026-09-30', 19, 3, '2026-09-30 16:32:00'),
(225, 358, 36, NULL, 347, 19, 876, '2026-09-29', 17, 2, '2026-09-29 14:11:00'),
(226, 358, 47, NULL, 364, 5, 569, '2026-09-28', 8, 1, '2026-09-28 05:04:00'),
(227, 358, 3, NULL, 359, 16, 376, '2026-09-27', 16, 7, '2026-09-27 13:59:00'),
(228, 358, 61, NULL, 314, 14, 777, '2026-08-29', 19, 6, '2026-08-29 16:04:00'),
(229, 358, 9, NULL, 371, 5, 195, '2026-08-31', 19, 1, '2026-08-31 16:05:00'),
(230, 358, 47, NULL, 364, 20, 73, '2026-09-13', 8, 7, '2026-09-13 05:36:00'),
(231, 358, 3, NULL, 359, 25, 883, '2026-08-27', 19, 4, '2026-08-27 16:43:00'),
(232, 358, 60, NULL, 314, 12, 826, '2026-09-07', 6, 1, '2026-09-07 03:36:00'),
(233, 358, 25, NULL, 363, 7, 585, '2026-09-04', 16, 5, '2026-09-04 13:54:00'),
(234, 359, 22, NULL, 372, 12, 364, '2026-10-05', 17, 1, '2026-10-05 14:01:00'),
(235, 359, 47, NULL, 364, 9, 224, '2026-10-04', 21, 7, '2026-10-04 18:11:00'),
(236, 359, 33, NULL, 356, 24, 604, '2026-10-03', 17, 6, '2026-10-03 14:05:00'),
(237, 359, 59, NULL, 314, 23, 818, '2026-10-02', 21, 5, '2026-10-02 18:28:00'),
(238, 359, 13, NULL, 369, 7, 111, '2026-10-01', 22, 4, '2026-10-01 19:48:00'),
(239, 359, 3, NULL, 359, 19, 215, '2026-09-30', 17, 3, '2026-09-30 14:09:00'),
(240, 359, 51, NULL, 362, 21, 607, '2026-09-23', 21, 3, '2026-09-23 18:39:00'),
(241, 359, 53, NULL, 346, 6, 296, '2026-08-11', 17, 2, '2026-08-11 14:13:00'),
(242, 359, 13, NULL, 369, 23, 213, '2026-08-26', 19, 3, '2026-08-26 16:20:00'),
(243, 359, 54, NULL, 353, 22, 604, '2026-09-07', 14, 1, '2026-09-07 11:57:00'),
(244, 359, 12, NULL, 362, 4, 287, '2026-08-12', 8, 3, '2026-08-12 05:57:00'),
(245, 359, 26, NULL, 370, 14, 818, '2026-08-30', 23, 7, '2026-08-30 20:16:00'),
(246, 359, 40, NULL, 345, 14, 110, '2026-09-28', 8, 1, '2026-09-28 05:54:00'),
(247, 359, 27, NULL, 347, 10, 424, '2026-09-25', 19, 5, '2026-09-25 16:34:00'),
(248, 360, 58, NULL, 314, 18, 796, '2026-10-02', 20, 5, '2026-10-02 17:18:00'),
(249, 360, 18, NULL, 374, 17, 343, '2026-10-01', 6, 4, '2026-10-01 03:09:00'),
(250, 360, 58, NULL, 314, 24, 476, '2026-09-30', 23, 3, '2026-09-30 20:34:00'),
(251, 360, 1, NULL, 345, 6, 400, '2026-09-29', 19, 2, '2026-09-29 16:01:00'),
(252, 360, 59, NULL, 314, 19, 515, '2026-08-14', 14, 5, '2026-08-14 11:21:00'),
(253, 360, 24, NULL, 356, 20, 326, '2026-08-31', 6, 1, '2026-08-31 03:32:00'),
(254, 360, 55, NULL, 360, 7, 317, '2026-08-24', 17, 1, '2026-08-24 14:22:00'),
(255, 360, 42, NULL, 359, 10, 703, '2026-09-03', 17, 4, '2026-09-03 14:57:00'),
(256, 360, 39, NULL, 368, 11, 244, '2026-08-23', 17, 7, '2026-08-23 14:10:00'),
(257, 360, 27, NULL, 347, 20, 841, '2026-09-03', 14, 4, '2026-09-03 11:58:00'),
(258, 360, 10, NULL, 348, 6, 843, '2026-08-26', 17, 3, '2026-08-26 14:48:00'),
(259, 360, 53, NULL, 346, 20, 234, '2026-08-13', 16, 4, '2026-08-13 13:41:00'),
(260, 360, 39, NULL, 368, 8, 747, '2026-09-04', 14, 5, '2026-09-04 11:33:00'),
(261, 360, 27, NULL, 347, 7, 226, '2026-09-22', 16, 2, '2026-09-22 13:38:00'),
(262, 360, 6, NULL, 350, 24, 397, '2026-08-24', 19, 1, '2026-08-24 16:25:00'),
(263, 360, 61, NULL, 314, 4, 506, '2026-08-26', 6, 3, '2026-08-26 03:48:00'),
(264, 360, 56, NULL, 367, 6, 678, '2026-08-16', 19, 7, '2026-08-16 16:12:00'),
(265, 360, 12, NULL, 362, 14, 150, '2026-09-18', 16, 5, '2026-09-18 13:22:00'),
(266, 360, 39, NULL, 368, 24, 641, '2026-08-23', 8, 7, '2026-08-23 05:43:00'),
(267, 360, 12, NULL, 362, 24, 851, '2026-09-13', 8, 7, '2026-09-13 05:58:00'),
(268, 361, 60, NULL, 314, 13, 723, '2026-10-03', 16, 6, '2026-10-03 13:39:00'),
(269, 361, 22, NULL, 372, 4, 463, '2026-08-30', 23, 7, '2026-08-30 20:36:00'),
(270, 361, 3, NULL, 359, 15, 199, '2026-09-18', 17, 5, '2026-09-18 14:51:00'),
(271, 361, 12, NULL, 362, 19, 602, '2026-09-27', 17, 7, '2026-09-27 14:05:00'),
(272, 361, 56, NULL, 367, 5, 834, '2026-09-04', 14, 5, '2026-09-04 11:25:00'),
(273, 361, 22, NULL, 372, 6, 490, '2026-08-29', 17, 6, '2026-08-29 14:11:00'),
(274, 361, 22, NULL, 372, 10, 109, '2026-08-24', 22, 1, '2026-08-24 19:00:00'),
(275, 361, 15, NULL, 353, 7, 419, '2026-08-30', 20, 7, '2026-08-30 17:54:00'),
(276, 361, 60, NULL, 314, 4, 180, '2026-08-28', 23, 5, '2026-08-28 20:56:00'),
(277, 361, 43, NULL, 366, 23, 357, '2026-09-26', 23, 6, '2026-09-26 20:09:00'),
(278, 361, 22, NULL, 372, 14, 702, '2026-09-09', 22, 3, '2026-09-09 19:55:00'),
(279, 362, 36, NULL, 347, 15, 139, '2026-10-05', 6, 1, '2026-10-05 03:35:00'),
(280, 362, 58, NULL, 314, 14, 138, '2026-10-04', 19, 7, '2026-10-04 16:40:00'),
(281, 362, 25, NULL, 363, 11, 803, '2026-10-03', 21, 6, '2026-10-03 18:02:00'),
(282, 362, 7, NULL, 357, 20, 131, '2026-10-02', 8, 5, '2026-10-02 05:45:00'),
(283, 362, 3, NULL, 359, 19, 598, '2026-10-01', 6, 4, '2026-10-01 03:59:00'),
(284, 362, 33, NULL, 356, 25, 310, '2026-09-30', 8, 3, '2026-09-30 05:51:00'),
(285, 362, 29, NULL, 358, 12, 131, '2026-09-29', 22, 2, '2026-09-29 19:03:00'),
(286, 362, 9, NULL, 371, 19, 793, '2026-09-28', 14, 1, '2026-09-28 11:07:00'),
(287, 362, 46, NULL, 357, 24, 890, '2026-09-27', 21, 7, '2026-09-27 18:56:00'),
(288, 362, 61, NULL, 314, 23, 811, '2026-09-26', 16, 6, '2026-09-26 13:44:00'),
(289, 362, 17, NULL, 367, 21, 438, '2026-08-25', 16, 2, '2026-08-25 13:10:00'),
(290, 362, 44, NULL, 373, 4, 888, '2026-09-02', 14, 3, '2026-09-02 11:33:00'),
(291, 362, 21, NULL, 365, 4, 117, '2026-09-03', 17, 4, '2026-09-03 14:48:00'),
(292, 363, 18, NULL, 374, 25, 489, '2026-10-03', 16, 6, '2026-10-03 13:01:00'),
(293, 363, 51, NULL, 362, 14, 576, '2026-10-02', 19, 5, '2026-10-02 16:52:00'),
(294, 363, 54, NULL, 353, 17, 173, '2026-10-01', 19, 4, '2026-10-01 16:41:00'),
(295, 363, 1, NULL, 345, 7, 750, '2026-09-30', 23, 3, '2026-09-30 20:09:00'),
(296, 363, 25, NULL, 363, 14, 747, '2026-09-29', 21, 2, '2026-09-29 18:36:00'),
(297, 363, 20, NULL, 358, 7, 433, '2026-09-28', 21, 1, '2026-09-28 18:31:00'),
(298, 363, 25, NULL, 363, 12, 400, '2026-09-27', 19, 7, '2026-09-27 16:45:00'),
(299, 363, 27, NULL, 347, 17, 730, '2026-09-26', 8, 6, '2026-09-26 05:22:00'),
(300, 363, 38, NULL, 361, 18, 99, '2026-09-25', 17, 5, '2026-09-25 14:10:00'),
(301, 363, 58, NULL, 314, 5, 174, '2026-09-24', 19, 4, '2026-09-24 16:01:00'),
(302, 363, 25, NULL, 363, 20, 113, '2026-09-23', 22, 3, '2026-09-23 19:04:00'),
(303, 363, 61, NULL, 314, 4, 414, '2026-08-20', 8, 4, '2026-08-20 05:38:00'),
(304, 363, 59, NULL, 314, 16, 590, '2026-08-31', 16, 1, '2026-08-31 13:46:00'),
(305, 363, 54, NULL, 353, 13, 730, '2026-08-15', 20, 6, '2026-08-15 17:45:00'),
(306, 363, 20, NULL, 358, 24, 325, '2026-09-13', 16, 7, '2026-09-13 13:04:00'),
(307, 363, 25, NULL, 363, 13, 65, '2026-09-08', 16, 2, '2026-09-08 13:17:00'),
(308, 363, 42, NULL, 359, 20, 541, '2026-08-10', 14, 1, '2026-08-10 11:56:00'),
(309, 363, 45, NULL, 350, 7, 83, '2026-09-19', 17, 6, '2026-09-19 14:25:00'),
(310, 363, 61, NULL, 314, 14, 560, '2026-09-30', 19, 3, '2026-09-30 16:19:00'),
(311, 363, 43, NULL, 366, 22, 311, '2026-08-22', 8, 6, '2026-08-22 05:46:00'),
(312, 363, 28, NULL, 354, 7, 627, '2026-08-25', 21, 2, '2026-08-25 18:24:00'),
(313, 363, 61, NULL, 314, 10, 688, '2026-09-30', 16, 3, '2026-09-30 13:16:00'),
(314, 363, 55, NULL, 360, 22, 743, '2026-09-24', 16, 4, '2026-09-24 13:25:00'),
(315, 363, 28, NULL, 354, 4, 754, '2026-09-22', 21, 2, '2026-09-22 18:16:00'),
(316, 363, 1, NULL, 345, 24, 371, '2026-09-11', 21, 5, '2026-09-11 18:57:00'),
(317, 363, 10, NULL, 348, 6, 787, '2026-09-20', 14, 7, '2026-09-20 11:06:00'),
(318, 363, 39, NULL, 368, 23, 344, '2026-09-19', 8, 6, '2026-09-19 05:43:00'),
(319, 363, 3, NULL, 359, 11, 699, '2026-08-10', 23, 1, '2026-08-10 20:51:00'),
(320, 363, 18, NULL, 374, 25, 215, '2026-08-16', 22, 7, '2026-08-16 19:55:00'),
(321, 364, 43, NULL, 366, 10, 782, '2026-10-05', 14, 1, '2026-10-05 11:27:00'),
(322, 364, 9, NULL, 371, 14, 787, '2026-10-04', 6, 7, '2026-10-04 03:25:00'),
(323, 364, 24, NULL, 356, 21, 585, '2026-08-22', 21, 6, '2026-08-22 18:53:00'),
(324, 364, 15, NULL, 353, 21, 206, '2026-09-20', 23, 7, '2026-09-20 20:21:00'),
(325, 364, 37, NULL, 354, 21, 138, '2026-09-28', 6, 1, '2026-09-28 03:35:00'),
(326, 364, 13, NULL, 369, 16, 635, '2026-08-21', 20, 5, '2026-08-21 17:28:00'),
(327, 364, 58, NULL, 314, 8, 851, '2026-09-06', 20, 7, '2026-09-06 17:21:00'),
(328, 364, 48, NULL, 371, 10, 695, '2026-08-21', 20, 5, '2026-08-21 17:13:00'),
(329, 364, 47, NULL, 364, 11, 211, '2026-09-21', 21, 1, '2026-09-21 18:32:00'),
(330, 364, 57, NULL, 314, 13, 266, '2026-09-18', 21, 5, '2026-09-18 18:54:00'),
(331, 364, 46, NULL, 357, 25, 127, '2026-08-23', 21, 7, '2026-08-23 18:14:00'),
(332, 364, 11, NULL, 355, 23, 304, '2026-09-07', 20, 1, '2026-09-07 17:14:00'),
(333, 364, 45, NULL, 350, 13, 673, '2026-09-17', 6, 4, '2026-09-17 03:38:00'),
(334, 364, 17, NULL, 367, 18, 663, '2026-09-20', 20, 7, '2026-09-20 17:04:00'),
(335, 364, 48, NULL, 371, 24, 895, '2026-09-11', 23, 5, '2026-09-11 20:56:00'),
(336, 364, 27, NULL, 347, 17, 815, '2026-08-17', 6, 1, '2026-08-17 03:56:00'),
(337, 364, 56, NULL, 367, 14, 170, '2026-08-16', 17, 7, '2026-08-16 14:00:00'),
(338, 364, 16, NULL, 360, 25, 587, '2026-09-26', 23, 6, '2026-09-26 20:00:00'),
(339, 364, 25, NULL, 363, 17, 96, '2026-08-12', 6, 3, '2026-08-12 03:46:00'),
(340, 364, 47, NULL, 364, 18, 126, '2026-08-30', 22, 7, '2026-08-30 19:59:00'),
(341, 364, 54, NULL, 353, 10, 115, '2026-09-26', 22, 6, '2026-09-26 19:57:00'),
(342, 365, 7, NULL, 357, 21, 341, '2026-10-02', 21, 5, '2026-10-02 18:33:00'),
(343, 365, 38, NULL, 361, 10, 233, '2026-10-01', 17, 4, '2026-10-01 14:00:00'),
(344, 365, 44, NULL, 373, 8, 245, '2026-09-30', 8, 3, '2026-09-30 05:16:00'),
(345, 365, 17, NULL, 367, 4, 325, '2026-08-31', 19, 1, '2026-08-31 16:10:00'),
(346, 365, 18, NULL, 374, 23, 321, '2026-09-20', 23, 7, '2026-09-20 20:01:00'),
(347, 365, 37, NULL, 354, 23, 215, '2026-09-07', 17, 1, '2026-09-07 14:52:00'),
(348, 365, 29, NULL, 358, 6, 854, '2026-08-26', 21, 3, '2026-08-26 18:21:00'),
(349, 365, 20, NULL, 358, 11, 190, '2026-09-16', 14, 3, '2026-09-16 11:05:00'),
(350, 365, 56, NULL, 367, 15, 429, '2026-09-21', 20, 1, '2026-09-21 17:29:00'),
(351, 365, 2, NULL, 352, 13, 598, '2026-08-20', 22, 4, '2026-08-20 19:58:00'),
(352, 366, 9, NULL, 371, 6, 825, '2026-10-04', 22, 7, '2026-10-04 19:49:00'),
(353, 366, 36, NULL, 347, 18, 376, '2026-10-03', 6, 6, '2026-10-03 03:04:00'),
(354, 366, 16, NULL, 360, 5, 121, '2026-10-02', 20, 5, '2026-10-02 17:22:00'),
(355, 366, 26, NULL, 370, 4, 729, '2026-10-01', 21, 4, '2026-10-01 18:55:00'),
(356, 366, 38, NULL, 361, 8, 591, '2026-09-30', 8, 3, '2026-09-30 05:08:00'),
(357, 366, 37, NULL, 354, 19, 816, '2026-09-29', 19, 2, '2026-09-29 16:14:00'),
(358, 366, 39, NULL, 368, 8, 231, '2026-09-28', 14, 1, '2026-09-28 11:34:00'),
(359, 366, 36, NULL, 347, 10, 727, '2026-09-27', 17, 7, '2026-09-27 14:02:00'),
(360, 366, 58, NULL, 314, 5, 445, '2026-09-26', 23, 6, '2026-09-26 20:29:00'),
(361, 366, 59, NULL, 314, 10, 291, '2026-09-25', 6, 5, '2026-09-25 03:25:00'),
(362, 366, 38, NULL, 361, 22, 168, '2026-09-08', 21, 2, '2026-09-08 18:05:00'),
(363, 366, 61, NULL, 314, 11, 166, '2026-09-19', 21, 6, '2026-09-19 18:01:00'),
(364, 366, 49, NULL, 348, 4, 368, '2026-09-16', 14, 3, '2026-09-16 11:50:00'),
(365, 366, 34, NULL, 363, 10, 184, '2026-09-03', 6, 4, '2026-09-03 03:33:00'),
(366, 366, 16, NULL, 360, 21, 636, '2026-09-26', 20, 6, '2026-09-26 17:12:00'),
(367, 366, 12, NULL, 362, 9, 563, '2026-08-08', 21, 6, '2026-08-08 18:28:00'),
(368, 366, 43, NULL, 366, 14, 356, '2026-08-16', 16, 7, '2026-08-16 13:48:00'),
(369, 366, 1, NULL, 345, 25, 168, '2026-09-17', 19, 4, '2026-09-17 16:56:00'),
(370, 366, 26, NULL, 370, 4, 611, '2026-09-19', 20, 6, '2026-09-19 17:18:00'),
(371, 366, 20, NULL, 358, 21, 840, '2026-09-02', 14, 3, '2026-09-02 11:53:00'),
(372, 366, 61, NULL, 314, 17, 541, '2026-09-07', 20, 1, '2026-09-07 17:17:00'),
(373, 366, 44, NULL, 373, 20, 152, '2026-09-10', 17, 4, '2026-09-10 14:45:00'),
(374, 366, 55, NULL, 360, 6, 134, '2026-08-29', 23, 6, '2026-08-29 20:20:00'),
(375, 366, 45, NULL, 350, 8, 278, '2026-08-18', 21, 2, '2026-08-18 18:17:00'),
(376, 366, 4, NULL, 366, 5, 505, '2026-10-01', 20, 4, '2026-10-01 17:28:00'),
(377, 366, 40, NULL, 345, 9, 293, '2026-08-10', 23, 1, '2026-08-10 20:12:00'),
(378, 367, 58, NULL, 314, 19, 499, '2026-10-02', 20, 5, '2026-10-02 17:02:00'),
(379, 367, 56, NULL, 367, 10, 807, '2026-10-01', 21, 4, '2026-10-01 18:19:00'),
(380, 367, 36, NULL, 347, 21, 806, '2026-09-30', 6, 3, '2026-09-30 03:49:00'),
(381, 367, 57, NULL, 314, 7, 344, '2026-09-29', 16, 2, '2026-09-29 13:47:00'),
(382, 367, 2, NULL, 352, 11, 168, '2026-09-28', 8, 1, '2026-09-28 05:56:00'),
(383, 367, 39, NULL, 368, 22, 893, '2026-09-27', 16, 7, '2026-09-27 13:26:00'),
(384, 367, 49, NULL, 348, 17, 476, '2026-09-26', 14, 6, '2026-09-26 11:35:00'),
(385, 367, 12, NULL, 362, 22, 167, '2026-09-25', 6, 5, '2026-09-25 03:41:00'),
(386, 367, 12, NULL, 362, 22, 280, '2026-08-13', 6, 4, '2026-08-13 03:58:00'),
(387, 367, 59, NULL, 314, 12, 748, '2026-09-13', 16, 7, '2026-09-13 13:52:00'),
(388, 367, 10, NULL, 348, 7, 656, '2026-09-22', 20, 2, '2026-09-22 17:54:00'),
(389, 368, 61, NULL, 314, 6, 207, '2026-10-02', 21, 5, '2026-10-02 18:33:00'),
(390, 368, 36, NULL, 347, 8, 612, '2026-10-01', 23, 4, '2026-10-01 20:12:00'),
(391, 368, 59, NULL, 314, 6, 869, '2026-09-11', 16, 5, '2026-09-11 13:04:00'),
(392, 368, 59, NULL, 314, 12, 730, '2026-08-30', 8, 7, '2026-08-30 05:34:00'),
(393, 368, 25, NULL, 363, 24, 523, '2026-09-09', 19, 3, '2026-09-09 16:19:00'),
(394, 368, 17, NULL, 367, 5, 332, '2026-08-16', 21, 7, '2026-08-16 18:19:00'),
(395, 368, 28, NULL, 354, 10, 558, '2026-08-28', 23, 5, '2026-08-28 20:13:00'),
(396, 368, 61, NULL, 314, 12, 153, '2026-09-01', 20, 2, '2026-09-01 17:45:00'),
(397, 368, 51, NULL, 362, 20, 418, '2026-09-22', 8, 2, '2026-09-22 05:33:00'),
(398, 368, 20, NULL, 358, 15, 307, '2026-08-18', 23, 2, '2026-08-18 20:51:00'),
(399, 368, 37, NULL, 354, 16, 897, '2026-09-13', 21, 7, '2026-09-13 18:24:00'),
(400, 368, 12, NULL, 362, 17, 657, '2026-08-31', 6, 1, '2026-08-31 03:30:00'),
(401, 368, 44, NULL, 373, 18, 762, '2026-08-19', 22, 3, '2026-08-19 19:24:00'),
(402, 368, 54, NULL, 353, 7, 594, '2026-08-11', 8, 2, '2026-08-11 05:17:00'),
(403, 368, 36, NULL, 347, 12, 165, '2026-08-23', 21, 7, '2026-08-23 18:10:00'),
(404, 368, 47, NULL, 364, 18, 749, '2026-08-19', 14, 3, '2026-08-19 11:05:00'),
(405, 368, 42, NULL, 359, 9, 753, '2026-09-17', 19, 4, '2026-09-17 16:35:00'),
(406, 368, 55, NULL, 360, 24, 631, '2026-09-07', 8, 1, '2026-09-07 05:50:00'),
(407, 369, 54, NULL, 353, 18, 461, '2026-10-04', 16, 7, '2026-10-04 13:52:00'),
(408, 369, 3, NULL, 359, 20, 820, '2026-10-03', 6, 6, '2026-10-03 03:08:00'),
(409, 369, 28, NULL, 354, 6, 665, '2026-10-02', 19, 5, '2026-10-02 16:27:00'),
(410, 369, 21, NULL, 365, 9, 376, '2026-08-31', 20, 1, '2026-08-31 17:29:00'),
(411, 369, 17, NULL, 367, 24, 147, '2026-08-11', 16, 2, '2026-08-11 13:30:00'),
(412, 369, 27, NULL, 347, 13, 636, '2026-08-20', 19, 4, '2026-08-20 16:21:00'),
(413, 369, 40, NULL, 345, 7, 593, '2026-08-08', 21, 6, '2026-08-08 18:39:00'),
(414, 369, 33, NULL, 356, 25, 829, '2026-09-09', 19, 3, '2026-09-09 16:59:00'),
(415, 369, 24, NULL, 356, 25, 453, '2026-09-05', 16, 6, '2026-09-05 13:09:00'),
(416, 369, 49, NULL, 348, 19, 716, '2026-08-31', 19, 1, '2026-08-31 16:33:00'),
(417, 369, 2, NULL, 352, 15, 894, '2026-10-01', 21, 4, '2026-10-01 18:45:00'),
(418, 369, 42, NULL, 359, 21, 187, '2026-09-16', 16, 3, '2026-09-16 13:44:00'),
(419, 369, 9, NULL, 371, 17, 463, '2026-09-12', 6, 6, '2026-09-12 03:25:00'),
(420, 370, 35, NULL, 370, 11, 898, '2026-10-02', 17, 5, '2026-10-02 14:26:00'),
(421, 370, 43, NULL, 366, 6, 600, '2026-10-01', 17, 4, '2026-10-01 14:15:00'),
(422, 370, 18, NULL, 374, 25, 558, '2026-09-30', 20, 3, '2026-09-30 17:20:00'),
(423, 370, 1, NULL, 345, 16, 566, '2026-09-29', 6, 2, '2026-09-29 03:38:00'),
(424, 370, 33, NULL, 356, 20, 829, '2026-09-28', 14, 1, '2026-09-28 11:03:00'),
(425, 370, 15, NULL, 353, 15, 428, '2026-09-27', 14, 7, '2026-09-27 11:22:00'),
(426, 370, 24, NULL, 356, 11, 139, '2026-09-26', 6, 6, '2026-09-26 03:12:00'),
(427, 370, 6, NULL, 350, 23, 529, '2026-09-25', 14, 5, '2026-09-25 11:26:00'),
(428, 370, 33, NULL, 356, 24, 507, '2026-09-24', 21, 4, '2026-09-24 18:23:00'),
(429, 370, 36, NULL, 347, 17, 273, '2026-09-23', 14, 3, '2026-09-23 11:22:00'),
(430, 370, 40, NULL, 345, 25, 485, '2026-09-28', 21, 1, '2026-09-28 18:38:00'),
(431, 370, 53, NULL, 346, 20, 399, '2026-09-11', 21, 5, '2026-09-11 18:08:00'),
(432, 370, 40, NULL, 345, 23, 101, '2026-09-04', 14, 5, '2026-09-04 11:04:00'),
(433, 370, 11, NULL, 355, 25, 796, '2026-09-18', 8, 5, '2026-09-18 05:18:00'),
(434, 370, 46, NULL, 357, 19, 255, '2026-08-08', 20, 6, '2026-08-08 17:03:00'),
(435, 370, 17, NULL, 367, 18, 499, '2026-09-27', 19, 7, '2026-09-27 16:22:00'),
(436, 370, 44, NULL, 373, 16, 558, '2026-08-28', 6, 5, '2026-08-28 03:02:00'),
(437, 370, 26, NULL, 370, 13, 386, '2026-08-23', 17, 7, '2026-08-23 14:36:00'),
(438, 370, 26, NULL, 370, 16, 278, '2026-09-23', 17, 3, '2026-09-23 14:21:00'),
(439, 370, 39, NULL, 368, 17, 641, '2026-09-07', 20, 1, '2026-09-07 17:31:00'),
(440, 370, 35, NULL, 370, 5, 609, '2026-09-18', 14, 5, '2026-09-18 11:00:00'),
(441, 371, 58, NULL, 314, 17, 539, '2026-10-03', 23, 6, '2026-10-03 20:57:00'),
(442, 371, 48, NULL, 371, 21, 863, '2026-10-02', 8, 5, '2026-10-02 05:09:00'),
(443, 371, 35, NULL, 370, 25, 769, '2026-10-01', 20, 4, '2026-10-01 17:02:00'),
(444, 371, 56, NULL, 367, 12, 586, '2026-09-30', 14, 3, '2026-09-30 11:26:00'),
(445, 371, 31, NULL, 372, 20, 773, '2026-09-29', 23, 2, '2026-09-29 20:29:00'),
(446, 371, 43, NULL, 366, 12, 65, '2026-09-28', 20, 1, '2026-09-28 17:14:00'),
(447, 371, 24, NULL, 356, 21, 344, '2026-09-27', 19, 7, '2026-09-27 16:57:00'),
(448, 371, 31, NULL, 372, 24, 661, '2026-09-26', 6, 6, '2026-09-26 03:41:00'),
(449, 371, 15, NULL, 353, 11, 720, '2026-09-25', 14, 5, '2026-09-25 11:37:00'),
(450, 371, 53, NULL, 346, 9, 602, '2026-08-28', 23, 5, '2026-08-28 20:45:00'),
(451, 371, 2, NULL, 352, 14, 229, '2026-08-29', 21, 6, '2026-08-29 18:57:00'),
(452, 371, 36, NULL, 347, 15, 288, '2026-08-09', 21, 7, '2026-08-09 18:43:00'),
(453, 372, 1, NULL, 345, 21, 523, '2026-10-05', 8, 1, '2026-10-05 05:07:00'),
(454, 372, 51, NULL, 362, 20, 676, '2026-10-04', 23, 7, '2026-10-04 20:54:00'),
(455, 372, 9, NULL, 371, 16, 506, '2026-10-03', 17, 6, '2026-10-03 14:50:00'),
(456, 372, 57, NULL, 314, 5, 99, '2026-10-02', 6, 5, '2026-10-02 03:11:00'),
(457, 372, 46, NULL, 357, 7, 257, '2026-10-01', 8, 4, '2026-10-01 05:55:00'),
(458, 372, 34, NULL, 363, 22, 188, '2026-09-12', 23, 6, '2026-09-12 20:54:00'),
(459, 372, 34, NULL, 363, 4, 815, '2026-08-18', 22, 2, '2026-08-18 19:24:00'),
(460, 372, 18, NULL, 374, 6, 597, '2026-08-19', 23, 3, '2026-08-19 20:33:00'),
(461, 372, 38, NULL, 361, 10, 621, '2026-09-28', 23, 1, '2026-09-28 20:02:00'),
(462, 372, 54, NULL, 353, 13, 198, '2026-08-11', 6, 2, '2026-08-11 03:52:00'),
(463, 372, 10, NULL, 348, 7, 328, '2026-08-30', 22, 7, '2026-08-30 19:32:00'),
(464, 372, 12, NULL, 362, 13, 788, '2026-09-22', 16, 2, '2026-09-22 13:31:00'),
(465, 372, 51, NULL, 362, 11, 805, '2026-08-12', 16, 3, '2026-08-12 13:56:00'),
(466, 372, 22, NULL, 372, 5, 346, '2026-09-20', 16, 7, '2026-09-20 13:53:00'),
(467, 372, 10, NULL, 348, 14, 376, '2026-09-27', 22, 7, '2026-09-27 19:00:00'),
(468, 372, 13, NULL, 369, 4, 874, '2026-09-22', 20, 2, '2026-09-22 17:54:00'),
(469, 372, 21, NULL, 365, 12, 529, '2026-08-24', 8, 1, '2026-08-24 05:41:00'),
(470, 372, 20, NULL, 358, 6, 752, '2026-09-01', 21, 2, '2026-09-01 18:41:00'),
(471, 372, 61, NULL, 314, 18, 659, '2026-09-17', 14, 4, '2026-09-17 11:19:00'),
(472, 372, 10, NULL, 348, 5, 390, '2026-09-08', 14, 2, '2026-09-08 11:00:00'),
(473, 372, 12, NULL, 362, 9, 658, '2026-08-16', 8, 7, '2026-08-16 05:09:00'),
(474, 372, 60, NULL, 314, 10, 705, '2026-09-06', 20, 7, '2026-09-06 17:45:00'),
(475, 372, 10, NULL, 348, 25, 647, '2026-09-01', 8, 2, '2026-09-01 05:42:00'),
(476, 373, 3, NULL, 359, 8, 544, '2026-10-07', 21, 3, '2026-10-07 18:58:00'),
(477, 373, 51, NULL, 362, 23, 276, '2026-10-06', 14, 2, '2026-10-06 11:47:00'),
(478, 373, 61, NULL, 314, 16, 429, '2026-10-05', 8, 1, '2026-10-05 05:13:00'),
(479, 373, 24, NULL, 356, 18, 645, '2026-10-04', 23, 7, '2026-10-04 20:41:00'),
(480, 373, 2, NULL, 352, 9, 631, '2026-10-03', 6, 6, '2026-10-03 03:18:00'),
(481, 373, 2, NULL, 352, 24, 460, '2026-10-02', 19, 5, '2026-10-02 16:12:00'),
(482, 373, 4, NULL, 366, 21, 824, '2026-10-01', 20, 4, '2026-10-01 17:13:00'),
(483, 373, 60, NULL, 314, 7, 692, '2026-09-30', 20, 3, '2026-09-30 17:08:00'),
(484, 373, 46, NULL, 357, 11, 589, '2026-09-29', 16, 2, '2026-09-29 13:15:00'),
(485, 373, 36, NULL, 347, 18, 868, '2026-09-28', 19, 1, '2026-09-28 16:08:00'),
(486, 373, 57, NULL, 314, 8, 447, '2026-09-25', 22, 5, '2026-09-25 19:27:00'),
(487, 373, 4, NULL, 366, 22, 765, '2026-09-02', 17, 3, '2026-09-02 14:37:00'),
(488, 373, 28, NULL, 354, 11, 357, '2026-08-12', 8, 3, '2026-08-12 05:46:00'),
(489, 373, 7, NULL, 357, 16, 894, '2026-08-27', 14, 4, '2026-08-27 11:37:00'),
(490, 373, 51, NULL, 362, 25, 92, '2026-08-30', 17, 7, '2026-08-30 14:06:00'),
(491, 373, 20, NULL, 358, 9, 662, '2026-09-09', 20, 3, '2026-09-09 17:13:00'),
(492, 373, 46, NULL, 357, 4, 161, '2026-09-25', 16, 5, '2026-09-25 13:38:00'),
(493, 373, 3, NULL, 359, 14, 652, '2026-09-21', 17, 1, '2026-09-21 14:39:00'),
(494, 373, 48, NULL, 371, 21, 79, '2026-08-29', 19, 6, '2026-08-29 16:03:00'),
(495, 373, 34, NULL, 363, 21, 355, '2026-09-14', 23, 1, '2026-09-14 20:55:00'),
(496, 373, 10, NULL, 348, 23, 356, '2026-08-11', 21, 2, '2026-08-11 18:31:00'),
(497, 373, 15, NULL, 353, 4, 741, '2026-10-01', 21, 4, '2026-10-01 18:28:00'),
(498, 373, 31, NULL, 372, 22, 210, '2026-09-30', 22, 3, '2026-09-30 19:55:00'),
(499, 373, 44, NULL, 373, 20, 774, '2026-09-07', 8, 1, '2026-09-07 05:26:00'),
(500, 373, 60, NULL, 314, 11, 338, '2026-08-19', 6, 3, '2026-08-19 03:18:00'),
(501, 373, 10, NULL, 348, 22, 327, '2026-09-13', 23, 7, '2026-09-13 20:09:00'),
(502, 374, 2, NULL, 352, 20, 456, '2026-10-03', 22, 6, '2026-10-03 19:47:00'),
(503, 374, 29, NULL, 358, 24, 482, '2026-10-02', 14, 5, '2026-10-02 11:03:00'),
(504, 374, 42, NULL, 359, 13, 624, '2026-10-01', 16, 4, '2026-10-01 13:58:00'),
(505, 374, 28, NULL, 354, 15, 633, '2026-09-30', 20, 3, '2026-09-30 17:37:00'),
(506, 374, 4, NULL, 366, 17, 72, '2026-09-29', 16, 2, '2026-09-29 13:47:00'),
(507, 374, 55, NULL, 360, 5, 341, '2026-09-28', 22, 1, '2026-09-28 19:08:00'),
(508, 374, 55, NULL, 360, 5, 881, '2026-09-27', 20, 7, '2026-09-27 17:31:00'),
(509, 374, 17, NULL, 367, 14, 427, '2026-09-26', 14, 6, '2026-09-26 11:10:00'),
(510, 374, 3, NULL, 359, 7, 262, '2026-09-25', 8, 5, '2026-09-25 05:41:00'),
(511, 374, 44, NULL, 373, 19, 827, '2026-09-24', 22, 4, '2026-09-24 19:54:00'),
(512, 374, 6, NULL, 350, 8, 168, '2026-09-23', 14, 3, '2026-09-23 11:57:00'),
(513, 374, 54, NULL, 353, 15, 669, '2026-09-22', 22, 2, '2026-09-22 19:57:00'),
(514, 374, 24, NULL, 356, 7, 225, '2026-09-25', 17, 5, '2026-09-25 14:57:00'),
(515, 374, 24, NULL, 356, 22, 805, '2026-08-10', 20, 1, '2026-08-10 17:11:00'),
(516, 374, 60, NULL, 314, 6, 185, '2026-09-06', 21, 7, '2026-09-06 18:39:00'),
(517, 374, 7, NULL, 357, 8, 144, '2026-08-27', 19, 4, '2026-08-27 16:55:00'),
(518, 374, 56, NULL, 367, 15, 383, '2026-08-29', 14, 6, '2026-08-29 11:50:00'),
(519, 374, 51, NULL, 362, 18, 170, '2026-08-10', 6, 1, '2026-08-10 03:45:00'),
(520, 374, 60, NULL, 314, 14, 678, '2026-08-18', 20, 2, '2026-08-18 17:37:00'),
(521, 374, 27, NULL, 347, 18, 374, '2026-09-23', 23, 3, '2026-09-23 20:54:00'),
(522, 374, 31, NULL, 372, 22, 872, '2026-09-04', 20, 5, '2026-09-04 17:57:00'),
(523, 374, 57, NULL, 314, 4, 97, '2026-08-09', 6, 7, '2026-08-09 03:59:00'),
(524, 374, 43, NULL, 366, 4, 408, '2026-08-08', 23, 6, '2026-08-08 20:44:00'),
(525, 374, 31, NULL, 372, 18, 360, '2026-09-15', 22, 2, '2026-09-15 19:55:00'),
(526, 374, 53, NULL, 346, 6, 809, '2026-09-12', 21, 6, '2026-09-12 18:00:00'),
(527, 314, 59, NULL, 314, 8, 562, '2026-10-07', 8, 3, '2026-10-07 05:44:00'),
(528, 314, 58, NULL, 314, 18, 615, '2026-10-06', 14, 2, '2026-10-06 11:18:00'),
(529, 314, 58, NULL, 314, 22, 293, '2026-10-05', 23, 1, '2026-10-05 20:51:00'),
(530, 314, 59, NULL, 314, 23, 799, '2026-10-04', 16, 7, '2026-10-04 13:36:00'),
(531, 314, 57, NULL, 314, 25, 457, '2026-10-03', 6, 6, '2026-10-03 03:15:00'),
(532, 314, 57, NULL, 314, 5, 582, '2026-10-02', 21, 5, '2026-10-02 18:05:00'),
(533, 314, 59, NULL, 314, 7, 794, '2026-10-01', 17, 4, '2026-10-01 14:19:00'),
(534, 314, 26, NULL, 370, 5, 7, '2026-10-07', 8, 3, '2026-10-07 02:17:02'),
(535, 314, 26, NULL, 370, 5, 5, '2026-10-07', 8, 3, '2026-10-07 02:17:22');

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
(1, 345, 'Cell Biology Basics', 'Parts of the cell and what they do.', 'everyone', NULL, 'just_me', '2026-09-21 05:59:17', '2026-09-24 11:59:17', NULL),
(2, 352, 'Periodic Table: First 20 — Revision', 'Element symbols every chemistry student needs.', 'everyone', NULL, 'just_me', '2026-08-21 18:16:17', '2026-08-24 05:16:17', NULL),
(3, 359, 'Physics Formulas (Form 3)', 'Must-know formulas for the national exam.', 'everyone', NULL, 'just_me', '2026-08-29 13:22:17', '2026-08-31 11:22:17', NULL),
(4, 366, 'Somali History Key Dates (Form 4)', 'Important events every student should know.', 'everyone', NULL, 'just_me', '2026-08-22 09:03:17', '2026-08-22 20:03:17', NULL),
(5, 373, 'English Vocabulary: Exam Prep', 'Words from the Form 4 reader.', 'people_with_link', NULL, 'just_me', '2026-09-19 06:26:17', '2026-09-21 17:26:17', NULL),
(6, 350, 'Climate & Weather — Quick Review', 'Terms for the geography climate chapter.', 'everyone', NULL, 'just_me', '2026-09-25 03:51:17', '2026-09-27 04:51:17', NULL),
(7, 357, 'Algebra Rules', 'Quick rules for simplifying expressions.', 'everyone', NULL, 'just_me', '2026-09-21 22:05:17', '2026-09-24 02:05:17', NULL),
(8, 364, 'Human Body Systems — Revision', 'Organs and what they do.', 'just_me', NULL, 'just_me', '2026-08-13 09:20:17', '2026-08-16 15:20:17', NULL),
(9, 371, 'Five Pillars of Islam (Form 3)', 'The pillars and their meaning.', 'everyone', NULL, 'just_me', '2026-09-26 09:34:17', '2026-09-28 03:34:17', NULL),
(10, 348, 'Acids & Bases (Form 4)', 'Chemistry revision.', 'everyone', NULL, 'just_me', '2026-09-24 02:27:17', '2026-09-26 08:27:17', NULL),
(11, 355, 'Business Studies Terms: Exam Prep', 'Key words for the commerce paper.', 'everyone', NULL, 'just_me', '2026-08-20 03:32:17', '2026-08-23 21:32:17', NULL),
(12, 362, 'Light & Optics — Quick Review', 'Reflection, refraction and lenses.', 'everyone', NULL, 'just_me', '2026-09-21 02:44:17', '2026-09-23 15:44:17', NULL),
(13, 369, 'Arabic Basics', 'Everyday words and greetings.', 'everyone', NULL, 'just_me', '2026-09-18 20:31:17', '2026-09-20 15:31:17', NULL),
(14, 346, 'Computer Studies Intro — Revision', 'Hardware and software basics.', 'people_with_link', NULL, 'just_me', '2026-09-28 16:33:17', '2026-10-01 09:33:17', NULL),
(15, 353, 'Photosynthesis (Form 3)', 'How plants make food.', 'everyone', NULL, 'just_me', '2026-08-07 20:34:17', '2026-08-10 11:34:17', NULL),
(16, 360, 'Forces & Motion (Form 4)', 'Newton’s laws and motion terms.', 'everyone', NULL, 'just_me', '2026-09-26 05:29:17', '2026-09-28 23:29:17', NULL),
(17, 367, 'Geometry Basics: Exam Prep', 'Shapes, angles and area.', 'everyone', NULL, 'just_me', '2026-08-14 21:55:17', '2026-08-18 05:55:17', NULL),
(18, 374, 'Africa Geography — Quick Review', 'Countries, capitals and features.', 'everyone', NULL, 'just_me', '2026-09-23 15:30:17', '2026-09-26 16:30:17', NULL),
(19, 351, 'Somali Grammar (Naxwe)', 'Basic grammar terms.', 'just_me', NULL, 'just_me', '2026-08-22 22:52:17', '2026-08-26 07:52:17', NULL),
(20, 358, 'Electricity — Revision', 'Circuits and components.', 'everyone', NULL, 'just_me', '2026-09-23 16:48:17', '2026-09-24 05:48:17', NULL),
(21, 365, 'Genetics (Form 3)', 'DNA, genes and inheritance.', 'everyone', NULL, 'just_me', '2026-09-10 02:47:17', '2026-09-13 22:47:17', NULL),
(22, 372, 'Statistics Basics (Form 4)', 'Averages and data.', 'everyone', NULL, 'just_me', '2026-08-24 09:06:17', '2026-08-25 01:06:17', NULL),
(23, 349, 'World War II: Exam Prep', 'Key facts for history.', 'people_with_link', NULL, 'just_me', '2026-08-29 10:08:17', '2026-08-31 13:08:17', NULL),
(24, 356, 'Chemical Bonding — Quick Review', 'Ionic, covalent and metallic.', 'everyone', NULL, 'just_me', '2026-08-14 21:40:17', '2026-08-15 20:40:17', NULL),
(25, 363, 'Ecology', 'Living things and their environment.', 'everyone', NULL, 'just_me', '2026-08-25 00:10:17', '2026-08-27 00:10:17', NULL),
(26, 370, 'Accounting Basics — Revision', 'Terms for the accounts paper.', 'everyone', NULL, 'just_me', '2026-09-27 13:33:17', '2026-09-28 14:33:17', NULL),
(27, 347, 'English Grammar (Form 3)', 'Parts of speech and tenses.', 'everyone', NULL, 'just_me', '2026-09-18 09:28:17', '2026-09-18 14:28:17', NULL),
(28, 354, 'Seerah Highlights (Form 4)', 'Key events in the life of the Prophet ﷺ.', 'everyone', NULL, 'just_me', '2026-09-26 12:12:17', '2026-09-29 13:12:17', NULL),
(29, 358, 'Cell Biology Basics (Form 4)', 'Parts of the cell and what they do.', 'everyone', NULL, 'just_me', '2026-09-04 02:44:17', '2026-09-05 10:44:17', NULL),
(30, 365, 'Periodic Table: First 20: Exam Prep', 'Element symbols every chemistry student needs.', 'just_me', NULL, 'just_me', '2026-09-17 02:07:17', '2026-09-17 05:07:17', NULL),
(31, 372, 'Physics Formulas — Quick Review', 'Must-know formulas for the national exam.', 'everyone', NULL, 'just_me', '2026-09-30 13:15:17', '2026-10-03 20:15:17', NULL),
(32, 349, 'Somali History Key Dates', 'Important events every student should know.', 'people_with_link', NULL, 'just_me', '2026-08-11 23:03:17', '2026-08-12 21:03:17', NULL),
(33, 356, 'English Vocabulary — Revision', 'Words from the Form 4 reader.', 'everyone', NULL, 'just_me', '2026-09-24 17:30:17', '2026-09-25 08:30:17', NULL),
(34, 363, 'Climate & Weather (Form 3)', 'Terms for the geography climate chapter.', 'everyone', NULL, 'just_me', '2026-09-14 23:03:17', '2026-09-17 08:03:17', NULL),
(35, 370, 'Algebra Rules (Form 4)', 'Quick rules for simplifying expressions.', 'everyone', NULL, 'just_me', '2026-09-19 09:10:17', '2026-09-22 05:10:17', NULL),
(36, 347, 'Human Body Systems: Exam Prep', 'Organs and what they do.', 'everyone', NULL, 'just_me', '2026-08-21 02:30:17', '2026-08-24 05:30:17', NULL),
(37, 354, 'Five Pillars of Islam — Quick Review', 'The pillars and their meaning.', 'everyone', NULL, 'just_me', '2026-09-05 18:15:17', '2026-09-08 17:15:17', NULL),
(38, 361, 'Acids & Bases', 'Chemistry revision.', 'everyone', NULL, 'just_me', '2026-08-31 05:02:17', '2026-09-02 23:02:17', NULL),
(39, 368, 'Business Studies Terms — Revision', 'Key words for the commerce paper.', 'everyone', NULL, 'just_me', '2026-09-23 07:45:17', '2026-09-23 20:45:17', NULL),
(40, 345, 'Light & Optics (Form 3)', 'Reflection, refraction and lenses.', 'everyone', NULL, 'just_me', '2026-10-03 21:32:17', '2026-10-07 00:32:17', NULL),
(41, 352, 'Arabic Basics (Form 4)', 'Everyday words and greetings.', 'people_with_link', NULL, 'just_me', '2026-09-10 15:21:17', '2026-09-14 01:21:17', NULL),
(42, 359, 'Computer Studies Intro: Exam Prep', 'Hardware and software basics.', 'everyone', NULL, 'just_me', '2026-09-15 11:51:17', '2026-09-19 00:51:17', NULL),
(43, 366, 'Photosynthesis — Quick Review', 'How plants make food.', 'everyone', NULL, 'just_me', '2026-08-30 12:37:17', '2026-08-31 12:37:17', NULL),
(44, 373, 'Forces & Motion', 'Newton’s laws and motion terms.', 'everyone', NULL, 'just_me', '2026-09-01 09:02:17', '2026-09-04 19:02:17', NULL),
(45, 350, 'Geometry Basics — Revision', 'Shapes, angles and area.', 'everyone', NULL, 'just_me', '2026-08-25 00:52:17', '2026-08-27 13:52:17', NULL),
(46, 357, 'Africa Geography (Form 3)', 'Countries, capitals and features.', 'everyone', NULL, 'just_me', '2026-09-19 01:16:17', '2026-09-19 21:16:17', NULL),
(47, 364, 'Somali Grammar (Naxwe) (Form 4)', 'Basic grammar terms.', 'everyone', NULL, 'just_me', '2026-08-08 18:23:17', '2026-08-09 17:23:17', NULL),
(48, 371, 'Electricity: Exam Prep', 'Circuits and components.', 'everyone', NULL, 'just_me', '2026-09-25 19:21:17', '2026-09-28 19:21:17', NULL),
(49, 348, 'Genetics — Quick Review', 'DNA, genes and inheritance.', 'everyone', NULL, 'just_me', '2026-08-29 12:17:17', '2026-08-29 19:17:17', NULL),
(50, 355, 'Statistics Basics', 'Averages and data.', 'people_with_link', NULL, 'just_me', '2026-09-06 12:20:17', '2026-09-09 03:20:17', NULL),
(51, 362, 'World War II — Revision', 'Key facts for history.', 'everyone', NULL, 'just_me', '2026-09-21 11:47:17', '2026-09-23 04:47:17', NULL),
(52, 369, 'Chemical Bonding (Form 3)', 'Ionic, covalent and metallic.', 'just_me', NULL, 'just_me', '2026-10-01 23:31:17', '2026-10-05 01:31:17', NULL),
(53, 346, 'Ecology (Form 4)', 'Living things and their environment.', 'everyone', NULL, 'just_me', '2026-09-21 02:13:17', '2026-09-24 22:13:17', NULL),
(54, 353, 'Accounting Basics: Exam Prep', 'Terms for the accounts paper.', 'everyone', NULL, 'just_me', '2026-08-27 02:32:17', '2026-08-30 19:32:17', NULL),
(55, 360, 'English Grammar — Quick Review', 'Parts of speech and tenses.', 'everyone', NULL, 'just_me', '2026-09-18 21:02:17', '2026-09-22 03:02:17', NULL),
(56, 367, 'Seerah Highlights', 'Key events in the life of the Prophet ﷺ.', 'everyone', NULL, 'just_me', '2026-09-15 16:33:17', '2026-09-15 19:33:17', NULL),
(57, 314, 'Cell Biology Basics', 'Parts of the cell and what they do.', 'everyone', NULL, 'just_me', '2026-08-15 01:02:17', '2026-08-17 18:02:17', NULL),
(58, 314, 'Periodic Table: First 20', 'Element symbols every chemistry student needs.', 'everyone', NULL, 'just_me', '2026-09-28 00:02:17', '2026-09-29 13:02:17', NULL),
(59, 314, 'Physics Formulas', 'Must-know formulas for the national exam.', 'everyone', NULL, 'just_me', '2026-09-13 02:52:17', '2026-09-16 22:52:17', NULL),
(60, 314, 'Somali History Key Dates', 'Important events every student should know.', 'everyone', NULL, 'just_me', '2026-09-03 13:45:17', '2026-09-07 07:45:17', NULL),
(61, 314, 'English Vocabulary', 'Words from the Form 4 reader.', 'everyone', NULL, 'just_me', '2026-09-29 10:52:17', '2026-09-29 10:52:17', NULL);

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
(1, 345, 12, '2026-09-11 02:56:31', '2026-09-11 02:56:31'),
(2, 345, 53, '2026-10-05 02:56:31', '2026-10-05 02:56:31'),
(3, 345, 56, '2026-09-16 01:56:31', '2026-09-16 01:56:31'),
(4, 347, 38, '2026-09-06 02:56:31', '2026-09-06 02:56:31'),
(5, 347, 39, '2026-09-19 07:56:31', '2026-09-19 07:56:31'),
(6, 347, 45, '2026-09-28 17:56:31', '2026-09-28 17:56:31'),
(7, 348, 48, '2026-09-15 21:56:31', '2026-09-15 21:56:31'),
(8, 349, 4, '2026-09-28 02:56:31', '2026-09-28 02:56:31'),
(9, 349, 17, '2026-10-01 11:56:31', '2026-10-01 11:56:31'),
(10, 349, 25, '2026-09-14 16:56:31', '2026-09-14 16:56:31'),
(11, 349, 48, '2026-09-19 18:56:31', '2026-09-19 18:56:31'),
(12, 351, 10, '2026-09-28 10:56:31', '2026-09-28 10:56:31'),
(13, 351, 13, '2026-09-10 08:56:31', '2026-09-10 08:56:31'),
(14, 351, 20, '2026-09-13 11:56:31', '2026-09-13 11:56:31'),
(15, 352, 18, '2026-09-14 23:56:31', '2026-09-14 23:56:31'),
(16, 352, 22, '2026-10-06 13:56:31', '2026-10-06 13:56:31'),
(17, 354, 2, '2026-10-02 13:56:31', '2026-10-02 13:56:31'),
(18, 354, 4, '2026-09-16 22:56:31', '2026-09-16 22:56:31'),
(19, 354, 51, '2026-09-13 04:56:31', '2026-09-13 04:56:31'),
(20, 357, 47, '2026-09-28 07:56:31', '2026-09-28 07:56:31'),
(21, 358, 26, '2026-09-06 12:56:31', '2026-09-06 12:56:31'),
(22, 359, 4, '2026-09-17 02:56:31', '2026-09-17 02:56:31'),
(23, 359, 16, '2026-10-05 09:56:31', '2026-10-05 09:56:31'),
(24, 359, 25, '2026-09-20 09:56:31', '2026-09-20 09:56:31'),
(25, 359, 28, '2026-09-06 07:56:31', '2026-09-06 07:56:31'),
(26, 360, 15, '2026-09-21 17:56:31', '2026-09-21 17:56:31'),
(27, 360, 37, '2026-09-08 18:56:31', '2026-09-08 18:56:31'),
(28, 360, 60, '2026-09-20 20:56:31', '2026-09-20 20:56:31'),
(29, 361, 16, '2026-09-13 12:56:31', '2026-09-13 12:56:31'),
(30, 361, 24, '2026-09-23 04:56:31', '2026-09-23 04:56:31'),
(31, 361, 49, '2026-09-07 12:56:31', '2026-09-07 12:56:31'),
(32, 361, 58, '2026-09-27 12:56:31', '2026-09-27 12:56:31'),
(33, 362, 44, '2026-09-27 13:56:31', '2026-09-27 13:56:31'),
(34, 363, 12, '2026-10-01 07:56:31', '2026-10-01 07:56:31'),
(35, 363, 13, '2026-09-26 20:56:31', '2026-09-26 20:56:31'),
(36, 363, 16, '2026-09-12 01:56:31', '2026-09-12 01:56:31'),
(37, 363, 36, '2026-10-05 22:56:31', '2026-10-05 22:56:31'),
(38, 364, 12, '2026-10-05 15:56:31', '2026-10-05 15:56:31'),
(39, 365, 11, '2026-09-23 08:56:31', '2026-09-23 08:56:31'),
(40, 366, 24, '2026-09-21 23:56:31', '2026-09-21 23:56:31'),
(41, 366, 44, '2026-09-19 05:56:31', '2026-09-19 05:56:31'),
(42, 368, 1, '2026-09-27 03:56:31', '2026-09-27 03:56:31'),
(43, 368, 6, '2026-09-20 12:56:31', '2026-09-20 12:56:31'),
(44, 368, 7, '2026-09-09 08:56:31', '2026-09-09 08:56:31'),
(45, 368, 48, '2026-10-03 03:56:31', '2026-10-03 03:56:31'),
(46, 369, 1, '2026-10-05 23:56:31', '2026-10-05 23:56:31'),
(47, 369, 18, '2026-09-29 14:56:31', '2026-09-29 14:56:31'),
(48, 369, 51, '2026-09-22 19:56:31', '2026-09-22 19:56:31'),
(49, 370, 4, '2026-09-28 13:56:31', '2026-09-28 13:56:31'),
(50, 370, 44, '2026-09-16 00:56:31', '2026-09-16 00:56:31'),
(51, 370, 58, '2026-09-26 13:56:31', '2026-09-26 13:56:31'),
(52, 372, 1, '2026-10-02 13:56:31', '2026-10-02 13:56:31'),
(53, 372, 42, '2026-10-01 05:56:31', '2026-10-01 05:56:31'),
(54, 372, 45, '2026-09-30 00:56:31', '2026-09-30 00:56:31'),
(55, 373, 12, '2026-09-26 11:56:31', '2026-09-26 11:56:31'),
(56, 373, 40, '2026-09-25 17:56:31', '2026-09-25 17:56:31'),
(57, 374, 38, '2026-09-12 19:56:31', '2026-09-12 19:56:31'),
(58, 314, 1, '2026-10-02 05:56:31', '2026-10-02 05:56:31'),
(59, 314, 3, '2026-10-03 16:56:31', '2026-10-03 16:56:31'),
(60, 314, 45, '2026-10-02 15:56:31', '2026-10-02 15:56:31'),
(61, 314, 51, '2026-09-13 12:56:31', '2026-09-13 12:56:31');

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
(4, 1),
(8, 1),
(13, 1),
(60, 1),
(2, 2),
(13, 2),
(17, 2),
(18, 2),
(20, 2),
(21, 2),
(54, 2),
(23, 3),
(30, 3),
(41, 3),
(42, 3),
(48, 3),
(3, 4),
(35, 4),
(39, 4),
(43, 4),
(44, 4),
(19, 5),
(25, 5),
(29, 5),
(33, 5),
(49, 5),
(61, 5),
(3, 8),
(6, 8),
(27, 8),
(45, 8),
(47, 8),
(54, 8),
(1, 9),
(18, 9),
(27, 9),
(28, 9),
(42, 9),
(56, 9),
(57, 9),
(14, 10),
(15, 10),
(32, 10),
(40, 10),
(45, 10),
(52, 10),
(60, 10),
(6, 13),
(7, 13),
(30, 13),
(46, 13),
(47, 13),
(51, 13),
(5, 14),
(11, 14),
(21, 14),
(26, 14),
(31, 14),
(34, 14),
(12, 15),
(20, 15),
(22, 15),
(29, 15),
(50, 15),
(7, 17),
(34, 17),
(36, 17),
(38, 17),
(55, 17),
(4, 18),
(8, 18),
(12, 18),
(16, 18),
(53, 18),
(9, 21),
(19, 21),
(24, 21),
(32, 21),
(37, 21),
(56, 21),
(58, 21),
(2, 22),
(14, 22),
(52, 22),
(55, 22),
(10, 23),
(11, 23),
(17, 23),
(24, 23),
(25, 23),
(28, 23),
(40, 23),
(43, 23),
(57, 23),
(59, 23);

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
(1, 314, 'Hi this issue has happened in the next', '{\"logs\": \"14:19:26.194 I [MAIN] Firebase initialized successfully\\n14:19:26.256 I [MAIN] .env loaded\\n14:19:26.493 I [MAIN] Hive initialized\\n14:19:26.494 I [CONFIG_SERVICE] ConfigService initializing...\\n14:19:26.508 I [CONFIG_SERVICE] Loaded 6 configs from cache\\n14:19:26.510 I [CONFIG_SERVICE] Fetching config list...\\n14:19:27.090 I [CONFIG_SERVICE] Fetched 6 configs from API\\n14:19:27.092 I [CONFIG_SERVICE] ConfigService ready\\n14:19:27.786 D [APP_INITIALIZER] Checking authentication session...\\n14:19:28.291 I [APP_INITIALIZER] Valid token and Firebase user found. Fetching user profile...\\n14:19:28.531 I [APP_INITIALIZER] User data fetched (premium: false, onboarded: true).\\n14:19:28.663 I [CollectionScreen] Collection screen opened\\n14:19:28.878 I [DiscoverScreen] Loading home\\n14:19:29.150 I [RecentSetsTab] Loading recent sets\\n14:19:29.263 I [DiscoverScreen] Home sections: jump 0, studying 10, popular 10, creators 10, quiz 27, ads 2, interests 0\\n14:19:29.293 I [DiscoverScreen] Games from 3 sets: match true, quiz true, flashcards true\\n14:19:29.627 I [ApiService] POST Request: http://10.157.6.190:8000/api/v1/devices/info\\n14:19:29.663 I [PushService] Push permission: authorized\\n14:19:29.773 I [ApiService] POST Request: http://10.157.6.190:8000/api/v1/devices\\n14:19:29.777 I [NotificationService] Unread notifications: 1\\n14:19:30.028 I [DiscoverScreen] Feed loaded: 20 items, more: true\\n14:19:30.660 I [DeviceInfo] Device info sent: samsung SM-A165F, app 1.21.0 (121), 50 meta entries\\n14:19:30.664 I [PushService] Push token registered\\n14:19:30.675 I [RecentSetsTab] Loaded 0 recent sets\\n14:22:37.742 I [Achievements] Achievements: 1/100\", \"state\": {\"battery\": {\"level\": 100, \"state\": \"full\", \"save_mode\": false}, \"storage\": {\"free_mb\": 94720, \"total_mb\": 107596}, \"log_lines\": 25, \"captured_at\": \"2026-10-06T14:22:48.335277\", \"connectivity\": true}, \"device\": {\"meta\": {\"app\": {\"name\": \"ilays_flutter\", \"theme\": \"system\", \"package\": \"com.kulmis.ilays\", \"installer\": \"com.android.shell\", \"build_mode\": \"debug\", \"cache_entries\": 25, \"push_permission\": \"authorized\", \"push_enabled_in_app\": true}, \"device\": {\"abis\": [\"arm64-v8a\", \"armeabi-v7a\", \"armeabi\"], \"board\": \"a16\", \"brand\": \"samsung\", \"device\": \"a16\", \"abis_64\": [\"arm64-v8a\"], \"low_ram\": false, \"os_base\": \"samsung/a16nsxx/a16:16/BP4A.251205.006/A165FXXU9DZE7:user/release-keys\", \"product\": \"a16nsxx\", \"build_id\": \"BP4A.251205.006\", \"hardware\": \"mt6789\", \"bootloader\": \"A165FXXSBDZH6\", \"build_tags\": \"release-keys\", \"build_type\": \"user\", \"fingerprint\": \"samsung/a16nsxx/a16:16/BP4A.251205.006/A165FXXSBDZH6:user/release-keys\", \"os_codename\": \"REL\", \"preview_sdk\": 0, \"build_display\": \"BP4A.251205.006.A165FXXSBDZH6\", \"os_incremental\": \"A165FXXSBDZH6\", \"security_patch\": \"2026-08-05\"}, \"region\": {\"locales\": [\"en-GB\"], \"uses_24h\": true, \"local_time\": \"2026-10-06T14:22:48.183153\", \"system_locale\": \"en_GB\"}, \"display\": {\"safe_top\": 100, \"brightness\": \"dark\", \"text_scale\": 1, \"pixel_ratio\": 2.81, \"safe_bottom\": 135, \"refresh_rate\": 90, \"physical_width\": 1080, \"physical_height\": 2340}, \"runtime\": {\"dart\": \"3.13.2\", \"os_full\": \"BP4A.251205.006.A165FXXSBDZH6\", \"cpu_cores\": 8, \"memory_mb\": 628, \"memory_peak_mb\": 641}, \"accessibility\": {\"bold_text\": false, \"high_contrast\": false, \"invert_colors\": false, \"reduce_motion\": false, \"screen_reader\": false, \"disable_animations\": false}}, \"model\": \"SM-A165F\", \"locale\": \"en-GB\", \"screen\": \"384x832\", \"sdk_int\": 36, \"platform\": \"android\", \"timezone\": \"EAT\", \"device_uid\": \"0d719723e63bcc0e6d1cd4671a5c7ad0\", \"os_version\": \"16\", \"utc_offset\": 180, \"app_version\": \"1.21.0\", \"is_physical\": true, \"build_number\": \"121\", \"manufacturer\": \"samsung\"}}', '1.21.0', 'android', 'SM-A165F', 'resolved', NULL, '2026-10-06 08:23:10', '2026-10-06 08:25:52');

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
(23, 'Revision', 'revision', 0, 1, NULL, '2026-09-29 08:32:08', '2026-09-29 08:32:08');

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
(345, 'dummy_1', 'Hodan Abdi', 'hodan-abdi@demo.ilays', 'https://api.dicebear.com/9.x/avataaars/png?seed=hodan-abdi&size=128', 'Demo account', '1', NULL, '$2y$12$36VkOFsKNf83XeqgIzAzuexheNn3t2J8d9ozHV5iR3j7G6.wID.bq', NULL, NULL, NULL, 0, NULL, '2026-08-12 01:55:08', '2026-10-07 01:55:17', NULL, NULL, NULL, 'other', 'teach', '2026-08-12 02:00:08', NULL),
(346, 'dummy_2', 'Mahad Warsame', 'mahad-warsame@demo.ilays', 'https://api.dicebear.com/9.x/adventurer/png?seed=mahad-warsame&size=128', 'Demo account', '1', NULL, '$2y$12$YIxqY182SZlfGiO0IaFuresWYBGfiMpikBhKp25UbdJCkqwDcSnPW', NULL, NULL, NULL, 0, NULL, '2026-07-01 01:55:08', '2026-10-07 01:55:17', NULL, NULL, NULL, 'university', 'exam', '2026-07-01 01:59:08', NULL),
(347, 'dummy_3', 'Ayaan Hassan', 'ayaan-hassan@demo.ilays', 'https://api.dicebear.com/9.x/big-smile/png?seed=ayaan-hassan&size=128', 'Demo account', '1', NULL, '$2y$12$AIg0G4AdHlFWu14ypIKlDOg1jHsdhkMMMb1XdNepXDtcfX4o46Iiy', NULL, NULL, NULL, 0, NULL, '2026-08-08 01:55:09', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form4', 'revise', '2026-08-08 02:02:09', NULL),
(348, 'dummy_4', 'Liban Farah', 'liban-farah@demo.ilays', 'https://api.dicebear.com/9.x/lorelei/png?seed=liban-farah&size=128', 'Demo account', '1', NULL, '$2y$12$um9l5xcTt0VgqXiSipWhUeZyavaPMF1tlG2SzfNaxzujm9eNeftwO', NULL, NULL, NULL, 0, NULL, '2026-08-06 01:55:09', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form4', 'learn', '2026-08-06 02:00:09', NULL),
(349, 'dummy_5', 'Sagal Omar', 'sagal-omar@demo.ilays', 'https://api.dicebear.com/9.x/notionists/png?seed=sagal-omar&size=128', 'Demo account', '1', NULL, '$2y$12$guD0Avr1Oyn7C55j0T2Hke99vfpQ7JwF2XVTUZKmgPl8XEzAGTnie', NULL, NULL, NULL, 0, NULL, '2026-06-22 01:55:09', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form3', 'revise', '2026-06-22 02:03:09', NULL),
(350, 'dummy_6', 'Abdirahman Ali', 'abdirahman-ali@demo.ilays', 'https://api.dicebear.com/9.x/avataaars/png?seed=abdirahman-ali&size=128', 'Demo account', '1', NULL, '$2y$12$IXGg0644tHjgD0HLA1lr/OOiW8tM5PncgBg/lwugAmCDrWySo/xee', NULL, NULL, NULL, 0, NULL, '2026-07-11 01:55:09', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form4', 'teach', '2026-07-11 02:02:09', NULL),
(351, 'dummy_7', 'Nasra Yusuf', 'nasra-yusuf@demo.ilays', 'https://api.dicebear.com/9.x/adventurer/png?seed=nasra-yusuf&size=128', 'Demo account', '1', NULL, '$2y$12$AF32m6Hr5EKY98zGlqL1SeHFi85Lkq0PVJN2P1XwoGh3Kp8f.IQvC', NULL, NULL, NULL, 0, NULL, '2026-06-13 01:55:10', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form4', 'revise', '2026-06-13 01:57:10', NULL),
(352, 'dummy_8', 'Guled Jama', 'guled-jama@demo.ilays', 'https://api.dicebear.com/9.x/big-smile/png?seed=guled-jama&size=128', 'Demo account', '1', NULL, '$2y$12$iF/Uzt9.Eev6Z3TW8KWqTu6sSr7dbe/Vf6iAIqPNfbZYKnced21jy', NULL, NULL, NULL, 0, NULL, '2026-07-09 01:55:10', '2026-10-07 01:55:17', NULL, NULL, NULL, 'other', 'revise', '2026-07-09 01:57:10', NULL),
(353, 'dummy_9', 'Ifrah Mohamed', 'ifrah-mohamed@demo.ilays', 'https://api.dicebear.com/9.x/lorelei/png?seed=ifrah-mohamed&size=128', 'Demo account', '1', NULL, '$2y$12$aXU7aM6puoWZpsZex1OQve8bOSZPd3zW6d0UKNZoH/ezU4Cr91eiu', NULL, NULL, NULL, 0, NULL, '2026-07-07 01:55:10', '2026-10-07 01:55:17', NULL, NULL, NULL, 'university', 'teach', '2026-07-07 01:56:10', NULL),
(354, 'dummy_10', 'Khadar Nur', 'khadar-nur@demo.ilays', 'https://api.dicebear.com/9.x/notionists/png?seed=khadar-nur&size=128', 'Demo account', '1', NULL, '$2y$12$GfHHoSrC3J37WXzBagyaw.Ok3odRkq0zmQJt6zhkAsaS4Zhjruq6G', NULL, NULL, NULL, 0, NULL, '2026-08-16 01:55:11', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form3', 'exam', '2026-08-16 02:04:11', NULL),
(355, 'dummy_11', 'Hamda Ismail', 'hamda-ismail@demo.ilays', 'https://api.dicebear.com/9.x/avataaars/png?seed=hamda-ismail&size=128', 'Demo account', '1', NULL, '$2y$12$NkwhiGl0kmMQJO1cCqpJX.m/dCvUIWrudL9Ufo1aP.BoI88aDCyVC', NULL, NULL, NULL, 0, NULL, '2026-08-13 01:55:11', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form1', 'learn', '2026-08-13 01:59:11', NULL),
(356, 'dummy_12', 'Bashir Aden', 'bashir-aden@demo.ilays', 'https://api.dicebear.com/9.x/adventurer/png?seed=bashir-aden&size=128', 'Demo account', '1', NULL, '$2y$12$B1DCEvhDceqOO/zm93j22.EIIfmdr1F6/iy/QNiiF71pjq9YUDlb2', NULL, NULL, NULL, 0, NULL, '2026-07-02 01:55:11', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form1', 'teach', '2026-07-02 01:58:11', NULL),
(357, 'dummy_13', 'Fadumo Hirsi', 'fadumo-hirsi@demo.ilays', 'https://api.dicebear.com/9.x/big-smile/png?seed=fadumo-hirsi&size=128', 'Demo account', '1', NULL, '$2y$12$aaA30UFdkJtzsyW/9RJqPuiAPtWzsOneKT3fiUc3/mhws1vcuAYwm', NULL, NULL, NULL, 0, NULL, '2026-07-26 01:55:11', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form4', 'teach', '2026-07-26 01:59:11', NULL),
(358, 'dummy_14', 'Mustafe Egal', 'mustafe-egal@demo.ilays', 'https://api.dicebear.com/9.x/lorelei/png?seed=mustafe-egal&size=128', 'Demo account', '1', NULL, '$2y$12$veHnHiM.nUYyzCyMVv3ZSO4fETwwaBlhix9Io.Yx6kmSS4RHWiq6K', NULL, NULL, NULL, 0, NULL, '2026-06-11 01:55:12', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form4', 'exam', '2026-06-11 02:04:12', NULL),
(359, 'dummy_15', 'Ilhan Dahir', 'ilhan-dahir@demo.ilays', 'https://api.dicebear.com/9.x/notionists/png?seed=ilhan-dahir&size=128', 'Demo account', '1', NULL, '$2y$12$xV6ec4HyyFQV8VTGUA8p/.4Nz.mHRdP1oETy7vj6gT0YcsUFNsEiS', NULL, NULL, NULL, 0, NULL, '2026-08-13 01:55:12', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form4', 'teach', '2026-08-13 02:02:12', NULL),
(360, 'dummy_16', 'Zakariye Osman', 'zakariye-osman@demo.ilays', 'https://api.dicebear.com/9.x/avataaars/png?seed=zakariye-osman&size=128', 'Demo account', '1', NULL, '$2y$12$P98yib0UXaD/fqGDxghWEety0O3vie2mJtQEdc5zDqkqmcVlsvPem', NULL, NULL, NULL, 0, NULL, '2026-06-24 01:55:12', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form4', 'exam', '2026-06-24 01:56:12', NULL),
(361, 'dummy_17', 'Ubah Samatar', 'ubah-samatar@demo.ilays', 'https://api.dicebear.com/9.x/adventurer/png?seed=ubah-samatar&size=128', 'Demo account', '1', NULL, '$2y$12$8oE8osFHPGEcLargqFSG0uKfhvgiSOUczne8ZHbYfeTpV1kVsRZlm', NULL, NULL, NULL, 0, NULL, '2026-06-23 01:55:13', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form2', 'teach', '2026-06-23 02:04:13', NULL),
(362, 'dummy_18', 'Abdiwali Gedi', 'abdiwali-gedi@demo.ilays', 'https://api.dicebear.com/9.x/big-smile/png?seed=abdiwali-gedi&size=128', 'Demo account', '1', NULL, '$2y$12$WaDyTv3zhixlSZOcmr4G8OCGMteIAOXN.GscC5xujhuvmCMl4q40W', NULL, NULL, NULL, 0, NULL, '2026-07-08 01:55:13', '2026-10-07 01:55:17', NULL, NULL, NULL, 'university', 'learn', '2026-07-08 01:59:13', NULL),
(363, 'dummy_19', 'Amina Kahin', 'amina-kahin@demo.ilays', 'https://api.dicebear.com/9.x/lorelei/png?seed=amina-kahin&size=128', 'Demo account', '1', NULL, '$2y$12$T4ci2X1QzA0G2TOcbwsB/.mDq7y/RuwTZ4.J6sdbjJv/HPEnWNRq.', NULL, NULL, NULL, 0, NULL, '2026-08-06 01:55:13', '2026-10-07 01:55:17', NULL, NULL, NULL, 'other', 'teach', '2026-08-06 01:58:13', NULL),
(364, 'dummy_20', 'Hamza Duale', 'hamza-duale@demo.ilays', 'https://api.dicebear.com/9.x/notionists/png?seed=hamza-duale&size=128', 'Demo account', '1', NULL, '$2y$12$v6rddgUsZ4hHGwowtGsu3.HLKk5ORj69ddXjlgQnoEcmlSAkjohQq', NULL, NULL, NULL, 0, NULL, '2026-07-15 01:55:14', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form3', 'exam', '2026-07-15 02:05:14', NULL),
(365, 'dummy_21', 'Najma Barre', 'najma-barre@demo.ilays', 'https://api.dicebear.com/9.x/avataaars/png?seed=najma-barre&size=128', 'Demo account', '1', NULL, '$2y$12$hkw.C2dqw5vysD.GaSPkcOfc7G2gxFQGdJvc6uETRHUQy68ploUmu', NULL, NULL, NULL, 0, NULL, '2026-08-07 01:55:14', '2026-10-07 01:55:17', NULL, NULL, NULL, 'other', 'teach', '2026-08-07 02:02:14', NULL),
(366, 'dummy_22', 'Yahye Mire', 'yahye-mire@demo.ilays', 'https://api.dicebear.com/9.x/adventurer/png?seed=yahye-mire&size=128', 'Demo account', '1', NULL, '$2y$12$5oB/eGZwJgvKuwEBKpIIOuQGvUD7Hp/77faspthomTLlbnFosNHJi', NULL, NULL, NULL, 0, NULL, '2026-07-12 01:55:14', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form1', 'exam', '2026-07-12 02:01:14', NULL),
(367, 'dummy_23', 'Hibo Qalib', 'hibo-qalib@demo.ilays', 'https://api.dicebear.com/9.x/big-smile/png?seed=hibo-qalib&size=128', 'Demo account', '1', NULL, '$2y$12$6Bc1dw/bF6pIWHi0ZHKuOOmw1..ipe7omKES3vMX0KDkKGXCqnbRm', NULL, NULL, NULL, 0, NULL, '2026-07-30 01:55:14', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form4', 'exam', '2026-07-30 01:56:14', NULL),
(368, 'dummy_24', 'Salman Awale', 'salman-awale@demo.ilays', 'https://api.dicebear.com/9.x/lorelei/png?seed=salman-awale&size=128', 'Demo account', '1', NULL, '$2y$12$YT7FH1B/TWrRlc1iL2GolumIsB6FhNkwzyMsCQnAZFc.y0op/uYP.', NULL, NULL, NULL, 0, NULL, '2026-08-15 01:55:15', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form4', 'learn', '2026-08-15 01:56:15', NULL),
(369, 'dummy_25', 'Deeqa Muse', 'deeqa-muse@demo.ilays', 'https://api.dicebear.com/9.x/notionists/png?seed=deeqa-muse&size=128', 'Demo account', '1', NULL, '$2y$12$A3eFDjFdnD4wyQBQ1A9useO5pnmZZIMVXkyK/Zg6XLLzPcuRlJiIW', NULL, NULL, NULL, 0, NULL, '2026-06-18 01:55:15', '2026-10-07 01:55:17', NULL, NULL, NULL, 'university', 'revise', '2026-06-18 01:58:15', NULL),
(370, 'dummy_26', 'Ridwan Shire', 'ridwan-shire@demo.ilays', 'https://api.dicebear.com/9.x/avataaars/png?seed=ridwan-shire&size=128', 'Demo account', '1', NULL, '$2y$12$9MRN2vtykh3BlhsJaPDlSOm3miAGO90fmLabRY41d/2QiTcRxqhiy', NULL, NULL, NULL, 0, NULL, '2026-07-10 01:55:15', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form1', 'learn', '2026-07-10 02:04:15', NULL),
(371, 'dummy_27', 'Maryan Elmi', 'maryan-elmi@demo.ilays', 'https://api.dicebear.com/9.x/adventurer/png?seed=maryan-elmi&size=128', 'Demo account', '1', NULL, '$2y$12$g4diH.BZqlq7YEpKQM7xm.qqwqMB8RsZUPiFxhUw7rGfQPXJIcP4q', NULL, NULL, NULL, 0, NULL, '2026-08-18 01:55:15', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form4', 'learn', '2026-08-18 02:05:15', NULL),
(372, 'dummy_28', 'Anwar Bile', 'anwar-bile@demo.ilays', 'https://api.dicebear.com/9.x/big-smile/png?seed=anwar-bile&size=128', 'Demo account', '1', NULL, '$2y$12$5ixRRjk1lQxwgTHdph1dHeRYCNdPxyT4G.5.iCZ4eKtjaIARcvuJm', NULL, NULL, NULL, 0, NULL, '2026-08-14 01:55:16', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form2', 'teach', '2026-08-14 02:01:16', NULL),
(373, 'dummy_29', 'Sahra Guled', 'sahra-guled@demo.ilays', 'https://api.dicebear.com/9.x/lorelei/png?seed=sahra-guled&size=128', 'Demo account', '1', NULL, '$2y$12$xDlpVkNOyVVA9yuRxpdEJueg/KzxeLVEiET5f8PfLWzHNrs5omimq', NULL, NULL, NULL, 0, NULL, '2026-06-23 01:55:16', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form2', 'revise', '2026-06-23 02:00:16', NULL),
(374, 'dummy_30', 'Faisal Hersi', 'faisal-hersi@demo.ilays', 'https://api.dicebear.com/9.x/notionists/png?seed=faisal-hersi&size=128', 'Demo account', '1', NULL, '$2y$12$QmY81UG/SwPHbQVpdQt2TuouOc15v2/qILRvIWHYLmYTQGaE3i0Fu', NULL, NULL, NULL, 0, NULL, '2026-08-17 01:55:17', '2026-10-07 01:55:17', NULL, NULL, NULL, 'form3', 'revise', '2026-08-17 02:01:17', NULL);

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
(1, 345, 1, '2026-09-08 08:56:36'),
(2, 345, 5, '2026-09-19 07:56:36'),
(3, 345, 9, '2026-09-17 09:56:36'),
(4, 345, 13, '2026-09-30 13:56:36'),
(5, 345, 17, '2026-09-19 16:56:36'),
(6, 345, 40, '2026-10-04 02:56:36'),
(7, 345, 44, '2026-09-14 21:56:36'),
(8, 345, 45, '2026-10-05 04:56:36'),
(9, 345, 20, '2026-09-28 00:56:36'),
(10, 345, 48, '2026-09-01 19:56:36'),
(11, 345, 49, '2026-09-20 20:56:36'),
(12, 345, 50, '2026-09-25 07:56:36'),
(13, 345, 56, '2026-08-30 09:56:36'),
(14, 345, 57, '2026-09-14 12:56:36'),
(15, 345, 62, '2026-09-06 07:56:36'),
(16, 345, 63, '2026-08-28 06:56:36'),
(17, 345, 64, '2026-09-30 19:56:36'),
(18, 345, 70, '2026-09-05 16:56:36'),
(19, 345, 71, '2026-09-11 17:56:36'),
(20, 345, 76, '2026-09-14 15:56:36'),
(21, 345, 77, '2026-09-03 22:56:36'),
(22, 345, 78, '2026-10-01 18:56:36'),
(23, 345, 81, '2026-09-28 11:56:36'),
(24, 345, 82, '2026-09-11 08:56:36'),
(25, 345, 83, '2026-09-11 00:56:36'),
(26, 345, 85, '2026-09-16 23:56:36'),
(27, 345, 86, '2026-09-16 08:56:36'),
(28, 345, 87, '2026-09-12 13:56:36'),
(29, 345, 93, '2026-08-30 20:56:36'),
(30, 345, 95, '2026-10-03 20:56:36'),
(31, 345, 97, '2026-10-04 17:56:36'),
(32, 346, 1, '2026-10-05 18:56:36'),
(33, 346, 5, '2026-09-17 04:56:36'),
(34, 346, 9, '2026-09-05 20:56:36'),
(35, 346, 12, '2026-09-24 20:56:36'),
(36, 346, 31, '2026-09-27 00:56:36'),
(37, 346, 13, '2026-09-24 00:56:36'),
(38, 346, 35, '2026-09-15 23:56:36'),
(39, 346, 17, '2026-10-05 15:56:36'),
(40, 346, 40, '2026-09-29 03:56:36'),
(41, 346, 44, '2026-09-20 14:56:36'),
(42, 346, 45, '2026-09-11 05:56:36'),
(43, 346, 20, '2026-09-26 00:56:36'),
(44, 346, 48, '2026-09-20 02:56:36'),
(45, 346, 49, '2026-09-12 21:56:36'),
(46, 346, 50, '2026-09-16 04:56:36'),
(47, 346, 56, '2026-09-08 19:56:36'),
(48, 346, 57, '2026-08-29 22:56:36'),
(49, 346, 62, '2026-09-13 11:56:36'),
(50, 346, 63, '2026-10-04 13:56:36'),
(51, 346, 70, '2026-10-06 05:56:36'),
(52, 346, 71, '2026-10-04 15:56:36'),
(53, 346, 76, '2026-10-03 10:56:36'),
(54, 346, 77, '2026-09-22 20:56:36'),
(55, 346, 78, '2026-09-13 15:56:36'),
(56, 346, 81, '2026-09-12 13:56:36'),
(57, 346, 82, '2026-09-25 04:56:36'),
(58, 346, 83, '2026-09-08 19:56:36'),
(59, 346, 85, '2026-09-22 09:56:36'),
(60, 346, 86, '2026-09-12 00:56:36'),
(61, 346, 91, '2026-09-01 20:56:36'),
(62, 346, 93, '2026-09-09 00:56:36'),
(63, 346, 95, '2026-09-14 09:56:36'),
(64, 346, 97, '2026-09-28 09:56:36'),
(65, 347, 1, '2026-09-24 17:56:36'),
(66, 347, 5, '2026-09-08 10:56:36'),
(67, 347, 9, '2026-09-24 18:56:36'),
(68, 347, 13, '2026-10-06 02:56:36'),
(69, 347, 35, '2026-09-21 13:56:36'),
(70, 347, 17, '2026-10-05 10:56:36'),
(71, 347, 40, '2026-09-05 15:56:36'),
(72, 347, 44, '2026-09-16 14:56:36'),
(73, 347, 45, '2026-09-14 20:56:36'),
(74, 347, 48, '2026-09-25 09:56:36'),
(75, 347, 49, '2026-09-02 19:56:36'),
(76, 347, 50, '2026-09-10 21:56:36'),
(77, 347, 56, '2026-09-30 21:56:36'),
(78, 347, 57, '2026-09-10 11:56:36'),
(79, 347, 62, '2026-09-29 03:56:36'),
(80, 347, 63, '2026-08-31 12:56:36'),
(81, 347, 70, '2026-09-16 18:56:36'),
(82, 347, 71, '2026-09-21 16:56:36'),
(83, 347, 76, '2026-10-01 15:56:36'),
(84, 347, 77, '2026-09-09 16:56:36'),
(85, 347, 78, '2026-09-14 13:56:36'),
(86, 347, 81, '2026-08-30 15:56:36'),
(87, 347, 82, '2026-09-25 13:56:36'),
(88, 347, 83, '2026-09-21 19:56:36'),
(89, 347, 85, '2026-08-30 04:56:36'),
(90, 347, 86, '2026-09-02 23:56:36'),
(91, 347, 87, '2026-09-12 15:56:36'),
(92, 347, 91, '2026-09-20 22:56:36'),
(93, 347, 93, '2026-10-04 16:56:36'),
(94, 347, 95, '2026-09-07 20:56:36'),
(95, 347, 97, '2026-09-15 04:56:36'),
(96, 348, 1, '2026-09-11 19:56:36'),
(97, 348, 5, '2026-09-25 07:56:36'),
(98, 348, 9, '2026-09-15 09:56:36'),
(99, 348, 12, '2026-09-14 12:56:36'),
(100, 348, 31, '2026-09-04 18:56:36'),
(101, 348, 13, '2026-09-19 19:56:36'),
(102, 348, 35, '2026-09-27 07:56:36'),
(103, 348, 14, '2026-09-14 04:56:36'),
(104, 348, 36, '2026-09-12 03:56:36'),
(105, 348, 15, '2026-09-05 03:56:36'),
(106, 348, 17, '2026-09-25 10:56:36'),
(107, 348, 44, '2026-09-24 02:56:36'),
(108, 348, 45, '2026-09-25 07:56:36'),
(109, 348, 20, '2026-09-13 11:56:36'),
(110, 348, 48, '2026-09-25 01:56:36'),
(111, 348, 49, '2026-09-19 22:56:36'),
(112, 348, 50, '2026-10-01 21:56:36'),
(113, 348, 56, '2026-10-01 01:56:36'),
(114, 348, 57, '2026-09-06 21:56:36'),
(115, 348, 62, '2026-09-10 13:56:36'),
(116, 348, 63, '2026-09-22 15:56:36'),
(117, 348, 64, '2026-10-03 18:56:36'),
(118, 348, 70, '2026-09-02 07:56:36'),
(119, 348, 71, '2026-09-15 16:56:36'),
(120, 348, 76, '2026-10-02 06:56:36'),
(121, 348, 77, '2026-10-06 03:56:36'),
(122, 348, 78, '2026-09-04 15:56:36'),
(123, 348, 81, '2026-08-31 11:56:36'),
(124, 348, 82, '2026-09-24 20:56:36'),
(125, 348, 83, '2026-10-04 23:56:36'),
(126, 348, 85, '2026-09-17 09:56:36'),
(127, 348, 86, '2026-09-16 00:56:36'),
(128, 348, 87, '2026-09-18 05:56:36'),
(129, 348, 91, '2026-09-12 20:56:36'),
(130, 348, 93, '2026-09-18 21:56:36'),
(131, 348, 95, '2026-10-03 13:56:36'),
(132, 348, 97, '2026-09-05 06:56:36'),
(133, 349, 1, '2026-09-11 11:56:36'),
(134, 349, 9, '2026-09-10 15:56:36'),
(135, 349, 13, '2026-09-03 01:56:36'),
(136, 349, 17, '2026-09-28 03:56:36'),
(137, 349, 40, '2026-09-23 05:56:36'),
(138, 349, 44, '2026-09-22 10:56:36'),
(139, 349, 45, '2026-09-12 15:56:36'),
(140, 349, 48, '2026-09-20 00:56:36'),
(141, 349, 49, '2026-09-06 08:56:36'),
(142, 349, 50, '2026-10-04 10:56:36'),
(143, 349, 56, '2026-09-02 11:56:36'),
(144, 349, 57, '2026-09-23 16:56:36'),
(145, 349, 62, '2026-09-14 18:56:36'),
(146, 349, 70, '2026-10-06 04:56:36'),
(147, 349, 71, '2026-09-17 23:56:36'),
(148, 349, 76, '2026-09-05 07:56:36'),
(149, 349, 77, '2026-08-28 16:56:36'),
(150, 349, 78, '2026-08-28 00:56:36'),
(151, 349, 81, '2026-09-06 02:56:36'),
(152, 349, 82, '2026-09-04 21:56:36'),
(153, 349, 83, '2026-09-04 17:56:36'),
(154, 349, 91, '2026-10-06 14:56:36'),
(155, 349, 93, '2026-10-03 09:56:36'),
(156, 349, 97, '2026-09-27 00:56:36'),
(157, 349, 98, '2026-09-27 18:56:36'),
(158, 350, 1, '2026-10-05 09:56:36'),
(159, 350, 5, '2026-08-30 20:56:36'),
(160, 350, 9, '2026-09-28 17:56:36'),
(161, 350, 12, '2026-09-19 19:56:36'),
(162, 350, 13, '2026-09-23 06:56:36'),
(163, 350, 17, '2026-09-21 07:56:36'),
(164, 350, 40, '2026-09-15 08:56:36'),
(165, 350, 44, '2026-09-02 22:56:36'),
(166, 350, 45, '2026-09-14 10:56:36'),
(167, 350, 48, '2026-10-01 07:56:36'),
(168, 350, 49, '2026-08-30 17:56:36'),
(169, 350, 50, '2026-08-28 14:56:36'),
(170, 350, 56, '2026-09-23 03:56:36'),
(171, 350, 57, '2026-09-16 01:56:36'),
(172, 350, 62, '2026-09-25 23:56:36'),
(173, 350, 63, '2026-08-31 22:56:36'),
(174, 350, 64, '2026-10-06 07:56:36'),
(175, 350, 70, '2026-09-10 11:56:36'),
(176, 350, 71, '2026-09-19 14:56:36'),
(177, 350, 76, '2026-10-06 03:56:36'),
(178, 350, 77, '2026-09-21 04:56:36'),
(179, 350, 78, '2026-09-04 19:56:36'),
(180, 350, 81, '2026-08-27 05:56:36'),
(181, 350, 82, '2026-10-05 01:56:36'),
(182, 350, 83, '2026-09-12 23:56:37'),
(183, 350, 85, '2026-09-17 21:56:37'),
(184, 350, 86, '2026-08-29 00:56:37'),
(185, 350, 87, '2026-09-12 08:56:37'),
(186, 350, 91, '2026-09-02 18:56:37'),
(187, 350, 93, '2026-09-07 10:56:37'),
(188, 350, 95, '2026-09-13 01:56:37'),
(189, 350, 97, '2026-09-10 16:56:37'),
(190, 351, 1, '2026-09-30 16:56:37'),
(191, 351, 9, '2026-09-21 04:56:37'),
(192, 351, 12, '2026-09-11 23:56:37'),
(193, 351, 13, '2026-09-27 18:56:37'),
(194, 351, 35, '2026-10-04 09:56:37'),
(195, 351, 14, '2026-09-28 15:56:37'),
(196, 351, 17, '2026-08-29 06:56:37'),
(197, 351, 44, '2026-09-27 12:56:37'),
(198, 351, 45, '2026-09-12 04:56:37'),
(199, 351, 48, '2026-10-02 16:56:37'),
(200, 351, 49, '2026-09-28 01:56:37'),
(201, 351, 50, '2026-10-04 06:56:37'),
(202, 351, 56, '2026-09-12 06:56:37'),
(203, 351, 57, '2026-08-30 07:56:37'),
(204, 351, 62, '2026-09-11 22:56:37'),
(205, 351, 63, '2026-09-28 06:56:37'),
(206, 351, 64, '2026-10-06 11:56:37'),
(207, 351, 70, '2026-09-19 17:56:37'),
(208, 351, 71, '2026-09-24 17:56:37'),
(209, 351, 76, '2026-09-21 18:56:37'),
(210, 351, 77, '2026-09-19 23:56:37'),
(211, 351, 78, '2026-09-04 09:56:37'),
(212, 351, 81, '2026-10-05 00:56:37'),
(213, 351, 82, '2026-09-23 08:56:37'),
(214, 351, 83, '2026-09-01 14:56:37'),
(215, 351, 91, '2026-09-23 18:56:37'),
(216, 351, 93, '2026-09-20 09:56:37'),
(217, 351, 95, '2026-09-09 01:56:37'),
(218, 351, 97, '2026-09-18 22:56:37'),
(219, 351, 98, '2026-08-28 17:56:37'),
(220, 352, 1, '2026-09-29 08:56:37'),
(221, 352, 5, '2026-08-30 04:56:37'),
(222, 352, 9, '2026-09-10 14:56:37'),
(223, 352, 12, '2026-09-20 10:56:37'),
(224, 352, 13, '2026-09-17 17:56:37'),
(225, 352, 35, '2026-08-27 14:56:37'),
(226, 352, 17, '2026-09-16 06:56:37'),
(227, 352, 40, '2026-09-04 06:56:37'),
(228, 352, 44, '2026-09-09 05:56:37'),
(229, 352, 45, '2026-09-18 18:56:37'),
(230, 352, 20, '2026-10-03 21:56:37'),
(231, 352, 48, '2026-09-20 10:56:37'),
(232, 352, 49, '2026-09-25 11:56:37'),
(233, 352, 50, '2026-09-27 18:56:37'),
(234, 352, 56, '2026-09-22 10:56:37'),
(235, 352, 57, '2026-10-04 16:56:37'),
(236, 352, 62, '2026-09-06 09:56:37'),
(237, 352, 63, '2026-08-29 16:56:37'),
(238, 352, 64, '2026-09-01 01:56:37'),
(239, 352, 70, '2026-09-13 07:56:37'),
(240, 352, 71, '2026-09-16 02:56:37'),
(241, 352, 76, '2026-10-06 01:56:37'),
(242, 352, 77, '2026-09-01 14:56:37'),
(243, 352, 78, '2026-10-01 13:56:37'),
(244, 352, 81, '2026-09-22 09:56:37'),
(245, 352, 82, '2026-09-12 06:56:37'),
(246, 352, 83, '2026-09-03 17:56:37'),
(247, 352, 85, '2026-08-27 13:56:37'),
(248, 352, 86, '2026-09-29 17:56:37'),
(249, 352, 87, '2026-09-21 15:56:37'),
(250, 352, 93, '2026-09-13 07:56:37'),
(251, 352, 95, '2026-09-29 17:56:37'),
(252, 352, 97, '2026-09-06 09:56:37'),
(253, 353, 1, '2026-09-29 08:56:37'),
(254, 353, 9, '2026-08-28 03:56:37'),
(255, 353, 13, '2026-09-18 14:56:37'),
(256, 353, 35, '2026-10-03 17:56:37'),
(257, 353, 14, '2026-09-11 16:56:37'),
(258, 353, 17, '2026-09-29 09:56:37'),
(259, 353, 40, '2026-08-28 12:56:37'),
(260, 353, 44, '2026-09-18 11:56:37'),
(261, 353, 45, '2026-08-31 05:56:37'),
(262, 353, 48, '2026-09-04 07:56:37'),
(263, 353, 49, '2026-09-02 15:56:37'),
(264, 353, 50, '2026-08-27 20:56:37'),
(265, 353, 56, '2026-08-31 00:56:37'),
(266, 353, 57, '2026-09-08 01:56:37'),
(267, 353, 62, '2026-09-18 04:56:37'),
(268, 353, 63, '2026-09-06 19:56:37'),
(269, 353, 70, '2026-08-28 00:56:37'),
(270, 353, 71, '2026-09-20 18:56:37'),
(271, 353, 76, '2026-09-30 04:56:37'),
(272, 353, 77, '2026-09-10 23:56:37'),
(273, 353, 78, '2026-09-12 12:56:37'),
(274, 353, 81, '2026-09-26 18:56:37'),
(275, 353, 82, '2026-09-16 06:56:37'),
(276, 353, 83, '2026-09-01 08:56:37'),
(277, 353, 85, '2026-09-25 20:56:37'),
(278, 353, 86, '2026-09-22 22:56:37'),
(279, 353, 87, '2026-09-22 21:56:37'),
(280, 353, 91, '2026-10-02 21:56:37'),
(281, 353, 93, '2026-09-17 15:56:37'),
(282, 353, 95, '2026-09-16 02:56:37'),
(283, 353, 97, '2026-09-27 15:56:37'),
(284, 354, 1, '2026-09-19 07:56:37'),
(285, 354, 9, '2026-09-12 12:56:37'),
(286, 354, 12, '2026-09-01 20:56:37'),
(287, 354, 13, '2026-09-01 03:56:37'),
(288, 354, 17, '2026-09-22 05:56:37'),
(289, 354, 44, '2026-10-04 15:56:37'),
(290, 354, 45, '2026-09-02 13:56:37'),
(291, 354, 20, '2026-10-06 06:56:37'),
(292, 354, 48, '2026-09-27 02:56:37'),
(293, 354, 49, '2026-09-05 18:56:37'),
(294, 354, 50, '2026-09-21 15:56:37'),
(295, 354, 56, '2026-09-18 23:56:37'),
(296, 354, 57, '2026-09-30 23:56:37'),
(297, 354, 62, '2026-08-29 03:56:37'),
(298, 354, 63, '2026-09-08 11:56:37'),
(299, 354, 64, '2026-09-02 04:56:37'),
(300, 354, 70, '2026-10-04 21:56:37'),
(301, 354, 71, '2026-09-08 14:56:37'),
(302, 354, 76, '2026-09-28 16:56:37'),
(303, 354, 77, '2026-08-29 12:56:37'),
(304, 354, 81, '2026-09-06 15:56:37'),
(305, 354, 82, '2026-09-29 09:56:37'),
(306, 354, 85, '2026-09-12 21:56:37'),
(307, 354, 86, '2026-09-06 03:56:37'),
(308, 354, 87, '2026-08-29 14:56:37'),
(309, 354, 91, '2026-08-27 02:56:37'),
(310, 354, 93, '2026-09-09 20:56:37'),
(311, 354, 95, '2026-09-09 09:56:37'),
(312, 354, 97, '2026-08-29 21:56:37'),
(313, 355, 1, '2026-10-03 06:56:37'),
(314, 355, 5, '2026-09-11 14:56:37'),
(315, 355, 9, '2026-09-07 15:56:37'),
(316, 355, 13, '2026-09-08 23:56:37'),
(317, 355, 35, '2026-09-18 15:56:37'),
(318, 355, 17, '2026-09-21 21:56:37'),
(319, 355, 40, '2026-10-01 19:56:37'),
(320, 355, 44, '2026-09-08 23:56:37'),
(321, 355, 45, '2026-09-08 02:56:37'),
(322, 355, 20, '2026-09-11 04:56:37'),
(323, 355, 48, '2026-09-20 10:56:37'),
(324, 355, 49, '2026-09-10 16:56:37'),
(325, 355, 56, '2026-08-27 05:56:37'),
(326, 355, 57, '2026-09-05 11:56:37'),
(327, 355, 70, '2026-09-12 11:56:37'),
(328, 355, 76, '2026-09-02 11:56:37'),
(329, 355, 77, '2026-09-12 21:56:37'),
(330, 355, 81, '2026-09-01 14:56:37'),
(331, 355, 82, '2026-09-24 11:56:37'),
(332, 355, 85, '2026-09-05 10:56:37'),
(333, 355, 86, '2026-09-01 09:56:37'),
(334, 355, 91, '2026-09-27 18:56:37'),
(335, 355, 97, '2026-09-27 06:56:37'),
(336, 356, 1, '2026-09-28 03:56:37'),
(337, 356, 5, '2026-09-21 09:56:37'),
(338, 356, 9, '2026-09-16 23:56:37'),
(339, 356, 12, '2026-09-10 14:56:37'),
(340, 356, 31, '2026-08-28 02:56:37'),
(341, 356, 13, '2026-09-27 17:56:37'),
(342, 356, 35, '2026-09-15 21:56:37'),
(343, 356, 17, '2026-09-04 05:56:37'),
(344, 356, 40, '2026-09-21 00:56:37'),
(345, 356, 44, '2026-09-15 13:56:37'),
(346, 356, 45, '2026-09-13 23:56:37'),
(347, 356, 48, '2026-10-06 22:56:37'),
(348, 356, 49, '2026-09-06 22:56:37'),
(349, 356, 50, '2026-08-28 03:56:37'),
(350, 356, 56, '2026-09-04 06:56:37'),
(351, 356, 57, '2026-09-18 23:56:37'),
(352, 356, 62, '2026-10-03 23:56:37'),
(353, 356, 63, '2026-09-14 05:56:37'),
(354, 356, 70, '2026-10-02 05:56:37'),
(355, 356, 71, '2026-10-05 17:56:37'),
(356, 356, 76, '2026-10-05 02:56:37'),
(357, 356, 77, '2026-09-13 13:56:37'),
(358, 356, 78, '2026-10-05 16:56:37'),
(359, 356, 81, '2026-09-28 14:56:37'),
(360, 356, 82, '2026-09-09 11:56:37'),
(361, 356, 83, '2026-09-19 02:56:37'),
(362, 356, 85, '2026-09-06 00:56:37'),
(363, 356, 86, '2026-09-19 05:56:37'),
(364, 356, 87, '2026-09-06 23:56:37'),
(365, 356, 91, '2026-08-30 16:56:37'),
(366, 356, 93, '2026-10-01 02:56:37'),
(367, 356, 95, '2026-09-27 13:56:37'),
(368, 356, 97, '2026-09-24 03:56:37'),
(369, 357, 1, '2026-09-09 09:56:37'),
(370, 357, 5, '2026-09-10 16:56:37'),
(371, 357, 9, '2026-09-09 13:56:37'),
(372, 357, 13, '2026-10-04 09:56:37'),
(373, 357, 35, '2026-09-07 01:56:37'),
(374, 357, 14, '2026-09-10 06:56:37'),
(375, 357, 17, '2026-09-25 19:56:37'),
(376, 357, 44, '2026-08-30 07:56:37'),
(377, 357, 45, '2026-09-15 18:56:37'),
(378, 357, 48, '2026-09-10 10:56:37'),
(379, 357, 49, '2026-09-21 05:56:37'),
(380, 357, 50, '2026-09-02 04:56:37'),
(381, 357, 56, '2026-09-21 23:56:37'),
(382, 357, 57, '2026-10-01 12:56:37'),
(383, 357, 62, '2026-09-03 18:56:37'),
(384, 357, 63, '2026-09-06 12:56:37'),
(385, 357, 64, '2026-09-04 21:56:37'),
(386, 357, 70, '2026-10-05 20:56:37'),
(387, 357, 71, '2026-09-15 16:56:37'),
(388, 357, 76, '2026-09-29 17:56:37'),
(389, 357, 77, '2026-09-14 09:56:37'),
(390, 357, 78, '2026-09-30 16:56:37'),
(391, 357, 81, '2026-10-04 11:56:37'),
(392, 357, 82, '2026-09-14 02:56:37'),
(393, 357, 83, '2026-08-31 08:56:37'),
(394, 357, 85, '2026-09-25 12:56:37'),
(395, 357, 86, '2026-09-24 21:56:37'),
(396, 357, 87, '2026-09-04 12:56:37'),
(397, 357, 93, '2026-10-03 18:56:37'),
(398, 357, 95, '2026-09-07 16:56:37'),
(399, 357, 97, '2026-09-12 14:56:37'),
(400, 358, 1, '2026-09-27 17:56:37'),
(401, 358, 5, '2026-09-26 19:56:37'),
(402, 358, 9, '2026-09-05 04:56:37'),
(403, 358, 12, '2026-09-02 08:56:37'),
(404, 358, 13, '2026-10-06 12:56:37'),
(405, 358, 35, '2026-08-30 02:56:37'),
(406, 358, 17, '2026-10-03 11:56:37'),
(407, 358, 44, '2026-08-27 03:56:37'),
(408, 358, 45, '2026-09-27 20:56:37'),
(409, 358, 48, '2026-09-24 02:56:37'),
(410, 358, 49, '2026-08-27 10:56:37'),
(411, 358, 50, '2026-09-10 12:56:37'),
(412, 358, 56, '2026-08-30 13:56:37'),
(413, 358, 57, '2026-10-06 00:56:37'),
(414, 358, 62, '2026-09-20 22:56:37'),
(415, 358, 63, '2026-09-03 02:56:37'),
(416, 358, 64, '2026-10-01 10:56:37'),
(417, 358, 70, '2026-08-31 02:56:37'),
(418, 358, 71, '2026-10-06 10:56:37'),
(419, 358, 76, '2026-10-06 23:56:37'),
(420, 358, 77, '2026-09-19 17:56:37'),
(421, 358, 78, '2026-10-04 17:56:37'),
(422, 358, 81, '2026-09-12 06:56:37'),
(423, 358, 82, '2026-09-01 06:56:37'),
(424, 358, 83, '2026-08-30 21:56:37'),
(425, 358, 85, '2026-08-31 05:56:37'),
(426, 358, 86, '2026-09-27 18:56:37'),
(427, 358, 87, '2026-09-23 12:56:37'),
(428, 358, 91, '2026-10-05 18:56:37'),
(429, 358, 93, '2026-08-31 18:56:37'),
(430, 358, 95, '2026-09-17 18:56:37'),
(431, 358, 97, '2026-08-28 10:56:37'),
(432, 358, 98, '2026-09-13 00:56:37'),
(433, 359, 1, '2026-08-31 19:56:37'),
(434, 359, 5, '2026-10-02 05:56:37'),
(435, 359, 9, '2026-09-17 06:56:37'),
(436, 359, 12, '2026-09-08 03:56:37'),
(437, 359, 13, '2026-09-01 15:56:37'),
(438, 359, 35, '2026-08-30 14:56:37'),
(439, 359, 14, '2026-09-23 01:56:37'),
(440, 359, 36, '2026-08-30 13:56:37'),
(441, 359, 17, '2026-10-01 05:56:37'),
(442, 359, 40, '2026-09-08 08:56:37'),
(443, 359, 44, '2026-09-14 06:56:37'),
(444, 359, 45, '2026-09-11 02:56:37'),
(445, 359, 48, '2026-08-30 06:56:37'),
(446, 359, 49, '2026-09-24 18:56:37'),
(447, 359, 50, '2026-09-16 06:56:37'),
(448, 359, 56, '2026-09-25 14:56:37'),
(449, 359, 57, '2026-09-30 01:56:37'),
(450, 359, 62, '2026-10-05 07:56:37'),
(451, 359, 63, '2026-09-24 03:56:37'),
(452, 359, 70, '2026-10-01 22:56:37'),
(453, 359, 71, '2026-10-05 16:56:37'),
(454, 359, 76, '2026-09-30 14:56:37'),
(455, 359, 77, '2026-09-05 05:56:37'),
(456, 359, 78, '2026-09-12 03:56:37'),
(457, 359, 81, '2026-09-29 03:56:37'),
(458, 359, 82, '2026-09-01 16:56:37'),
(459, 359, 83, '2026-09-05 10:56:37'),
(460, 359, 85, '2026-09-05 10:56:37'),
(461, 359, 86, '2026-09-13 08:56:37'),
(462, 359, 87, '2026-09-15 05:56:37'),
(463, 359, 91, '2026-09-29 04:56:37'),
(464, 359, 95, '2026-09-23 18:56:37'),
(465, 359, 97, '2026-09-09 07:56:37'),
(466, 360, 1, '2026-09-08 09:56:37'),
(467, 360, 5, '2026-09-13 13:56:37'),
(468, 360, 9, '2026-08-28 05:56:37'),
(469, 360, 12, '2026-09-21 20:56:37'),
(470, 360, 13, '2026-09-19 20:56:37'),
(471, 360, 35, '2026-09-14 17:56:37'),
(472, 360, 17, '2026-09-21 12:56:37'),
(473, 360, 40, '2026-10-06 20:56:37'),
(474, 360, 44, '2026-08-30 22:56:37'),
(475, 360, 45, '2026-08-27 10:56:37'),
(476, 360, 20, '2026-09-24 04:56:37'),
(477, 360, 48, '2026-09-22 09:56:37'),
(478, 360, 49, '2026-09-06 10:56:37'),
(479, 360, 50, '2026-08-31 04:56:37'),
(480, 360, 56, '2026-09-30 03:56:37'),
(481, 360, 57, '2026-09-04 05:56:37'),
(482, 360, 62, '2026-09-24 16:56:37'),
(483, 360, 63, '2026-09-11 07:56:37'),
(484, 360, 70, '2026-08-28 15:56:37'),
(485, 360, 71, '2026-09-28 05:56:37'),
(486, 360, 76, '2026-09-07 08:56:37'),
(487, 360, 77, '2026-09-01 00:56:37'),
(488, 360, 78, '2026-09-10 04:56:37'),
(489, 360, 81, '2026-09-06 22:56:37'),
(490, 360, 82, '2026-09-15 19:56:37'),
(491, 360, 83, '2026-09-17 08:56:37'),
(492, 360, 85, '2026-09-05 04:56:37'),
(493, 360, 86, '2026-09-12 17:56:37'),
(494, 360, 91, '2026-09-26 08:56:37'),
(495, 360, 93, '2026-10-02 22:56:37'),
(496, 360, 95, '2026-09-27 21:56:37'),
(497, 360, 97, '2026-10-01 07:56:37'),
(498, 360, 98, '2026-10-04 17:56:37'),
(499, 361, 1, '2026-09-23 21:56:37'),
(500, 361, 9, '2026-09-02 02:56:37'),
(501, 361, 17, '2026-09-14 09:56:37'),
(502, 361, 40, '2026-09-16 19:56:37'),
(503, 361, 44, '2026-08-30 05:56:37'),
(504, 361, 48, '2026-10-03 03:56:37'),
(505, 361, 49, '2026-09-15 09:56:37'),
(506, 361, 50, '2026-08-27 13:56:37'),
(507, 361, 56, '2026-09-24 12:56:37'),
(508, 361, 57, '2026-10-05 05:56:37'),
(509, 361, 62, '2026-09-10 08:56:37'),
(510, 361, 63, '2026-09-03 14:56:37'),
(511, 361, 70, '2026-09-25 14:56:37'),
(512, 361, 71, '2026-08-31 23:56:37'),
(513, 361, 76, '2026-09-14 09:56:37'),
(514, 361, 77, '2026-09-26 17:56:37'),
(515, 361, 81, '2026-09-14 22:56:37'),
(516, 361, 82, '2026-08-28 11:56:37'),
(517, 361, 85, '2026-09-30 20:56:37'),
(518, 361, 86, '2026-09-18 20:56:37'),
(519, 361, 91, '2026-09-21 04:56:37'),
(520, 361, 95, '2026-09-23 19:56:37'),
(521, 361, 97, '2026-09-03 22:56:37'),
(522, 361, 98, '2026-09-02 17:56:37'),
(523, 362, 1, '2026-09-06 05:56:38'),
(524, 362, 5, '2026-09-04 18:56:38'),
(525, 362, 9, '2026-08-28 22:56:38'),
(526, 362, 12, '2026-09-24 01:56:38'),
(527, 362, 13, '2026-08-31 08:56:38'),
(528, 362, 35, '2026-09-30 07:56:38'),
(529, 362, 14, '2026-10-04 08:56:38'),
(530, 362, 17, '2026-09-09 11:56:38'),
(531, 362, 40, '2026-09-20 14:56:38'),
(532, 362, 44, '2026-09-08 02:56:38'),
(533, 362, 45, '2026-09-21 19:56:38'),
(534, 362, 20, '2026-08-28 16:56:38'),
(535, 362, 48, '2026-08-27 03:56:38'),
(536, 362, 49, '2026-09-06 10:56:38'),
(537, 362, 50, '2026-09-13 14:56:38'),
(538, 362, 56, '2026-09-28 02:56:38'),
(539, 362, 57, '2026-09-08 23:56:38'),
(540, 362, 62, '2026-09-25 02:56:38'),
(541, 362, 63, '2026-09-16 01:56:38'),
(542, 362, 64, '2026-09-29 09:56:38'),
(543, 362, 70, '2026-10-06 16:56:38'),
(544, 362, 71, '2026-09-27 17:56:38'),
(545, 362, 76, '2026-09-22 00:56:38'),
(546, 362, 77, '2026-09-12 06:56:38'),
(547, 362, 78, '2026-08-27 21:56:38'),
(548, 362, 81, '2026-09-18 14:56:38'),
(549, 362, 82, '2026-09-08 01:56:38'),
(550, 362, 83, '2026-09-08 14:56:38'),
(551, 362, 85, '2026-09-08 22:56:38'),
(552, 362, 86, '2026-09-15 02:56:38'),
(553, 362, 87, '2026-08-27 18:56:38'),
(554, 362, 93, '2026-10-05 16:56:38'),
(555, 362, 95, '2026-09-14 11:56:38'),
(556, 362, 97, '2026-10-01 21:56:38'),
(557, 363, 1, '2026-10-06 06:56:38'),
(558, 363, 5, '2026-09-03 11:56:38'),
(559, 363, 9, '2026-09-14 10:56:38'),
(560, 363, 13, '2026-10-02 02:56:38'),
(561, 363, 35, '2026-08-29 11:56:38'),
(562, 363, 14, '2026-10-05 22:56:38'),
(563, 363, 17, '2026-09-15 22:56:38'),
(564, 363, 44, '2026-09-26 03:56:38'),
(565, 363, 45, '2026-09-21 08:56:38'),
(566, 363, 48, '2026-09-07 10:56:38'),
(567, 363, 49, '2026-09-03 11:56:38'),
(568, 363, 50, '2026-08-29 04:56:38'),
(569, 363, 51, '2026-08-30 19:56:38'),
(570, 363, 56, '2026-09-17 12:56:38'),
(571, 363, 57, '2026-10-01 03:56:38'),
(572, 363, 62, '2026-09-21 16:56:38'),
(573, 363, 63, '2026-09-08 23:56:38'),
(574, 363, 64, '2026-09-03 17:56:38'),
(575, 363, 70, '2026-09-22 11:56:38'),
(576, 363, 71, '2026-09-18 12:56:38'),
(577, 363, 76, '2026-08-30 08:56:38'),
(578, 363, 77, '2026-09-19 05:56:38'),
(579, 363, 78, '2026-09-26 07:56:38'),
(580, 363, 81, '2026-10-05 06:56:38'),
(581, 363, 82, '2026-09-04 03:56:38'),
(582, 363, 83, '2026-09-04 17:56:38'),
(583, 363, 85, '2026-10-02 00:56:38'),
(584, 363, 86, '2026-08-27 04:56:38'),
(585, 363, 87, '2026-09-08 03:56:38'),
(586, 363, 91, '2026-10-02 23:56:38'),
(587, 363, 95, '2026-09-23 08:56:38'),
(588, 363, 97, '2026-09-27 09:56:38'),
(589, 364, 1, '2026-09-16 08:56:38'),
(590, 364, 5, '2026-09-07 13:56:38'),
(591, 364, 9, '2026-09-20 02:56:38'),
(592, 364, 12, '2026-08-27 03:56:38'),
(593, 364, 17, '2026-08-31 07:56:38'),
(594, 364, 44, '2026-10-04 20:56:38'),
(595, 364, 45, '2026-10-04 00:56:38'),
(596, 364, 20, '2026-09-14 06:56:38'),
(597, 364, 48, '2026-09-03 10:56:38'),
(598, 364, 49, '2026-09-09 08:56:38'),
(599, 364, 50, '2026-09-09 12:56:38'),
(600, 364, 56, '2026-09-17 21:56:38'),
(601, 364, 57, '2026-09-01 09:56:38'),
(602, 364, 62, '2026-09-10 15:56:38'),
(603, 364, 63, '2026-09-10 08:56:38'),
(604, 364, 70, '2026-09-26 22:56:38'),
(605, 364, 71, '2026-10-04 09:56:38'),
(606, 364, 76, '2026-09-25 12:56:38'),
(607, 364, 77, '2026-09-01 08:56:38'),
(608, 364, 78, '2026-09-02 02:56:38'),
(609, 364, 81, '2026-10-04 09:56:38'),
(610, 364, 82, '2026-09-06 02:56:38'),
(611, 364, 83, '2026-09-01 11:56:38'),
(612, 364, 85, '2026-09-29 04:56:38'),
(613, 364, 86, '2026-09-05 22:56:38'),
(614, 364, 91, '2026-09-17 08:56:38'),
(615, 364, 93, '2026-10-05 18:56:38'),
(616, 364, 95, '2026-10-02 12:56:38'),
(617, 364, 97, '2026-10-05 07:56:38'),
(618, 365, 1, '2026-10-04 10:56:38'),
(619, 365, 5, '2026-09-02 05:56:38'),
(620, 365, 9, '2026-09-22 08:56:38'),
(621, 365, 13, '2026-09-18 01:56:38'),
(622, 365, 35, '2026-09-18 05:56:38'),
(623, 365, 17, '2026-09-12 03:56:38'),
(624, 365, 40, '2026-10-01 11:56:38'),
(625, 365, 44, '2026-09-23 12:56:38'),
(626, 365, 45, '2026-09-02 12:56:38'),
(627, 365, 20, '2026-10-01 08:56:38'),
(628, 365, 48, '2026-09-15 15:56:38'),
(629, 365, 49, '2026-09-07 05:56:38'),
(630, 365, 50, '2026-09-19 00:56:38'),
(631, 365, 56, '2026-09-29 06:56:38'),
(632, 365, 57, '2026-10-03 14:56:38'),
(633, 365, 62, '2026-09-16 01:56:38'),
(634, 365, 63, '2026-09-04 08:56:38'),
(635, 365, 70, '2026-09-16 07:56:38'),
(636, 365, 71, '2026-09-13 08:56:38'),
(637, 365, 76, '2026-09-18 10:56:38'),
(638, 365, 77, '2026-09-06 01:56:38'),
(639, 365, 78, '2026-09-15 15:56:38'),
(640, 365, 81, '2026-09-15 23:56:38'),
(641, 365, 82, '2026-08-28 18:56:38'),
(642, 365, 83, '2026-09-11 06:56:38'),
(643, 365, 85, '2026-10-04 04:56:38'),
(644, 365, 86, '2026-09-28 04:56:38'),
(645, 365, 91, '2026-09-06 04:56:38'),
(646, 365, 95, '2026-09-06 02:56:38'),
(647, 365, 97, '2026-10-06 10:56:38'),
(648, 366, 1, '2026-09-11 11:56:38'),
(649, 366, 5, '2026-08-29 22:56:38'),
(650, 366, 9, '2026-09-25 16:56:38'),
(651, 366, 12, '2026-09-23 22:56:38'),
(652, 366, 13, '2026-10-04 21:56:38'),
(653, 366, 17, '2026-09-06 22:56:38'),
(654, 366, 44, '2026-10-06 06:56:38'),
(655, 366, 45, '2026-08-29 19:56:38'),
(656, 366, 20, '2026-08-29 01:56:38'),
(657, 366, 48, '2026-09-24 11:56:38'),
(658, 366, 49, '2026-10-01 12:56:38'),
(659, 366, 50, '2026-09-13 03:56:38'),
(660, 366, 51, '2026-09-17 18:56:38'),
(661, 366, 56, '2026-09-02 00:56:38'),
(662, 366, 57, '2026-09-15 14:56:38'),
(663, 366, 62, '2026-09-11 10:56:38'),
(664, 366, 63, '2026-09-17 14:56:38'),
(665, 366, 64, '2026-09-03 22:56:38'),
(666, 366, 70, '2026-08-28 13:56:38'),
(667, 366, 71, '2026-09-25 14:56:38'),
(668, 366, 76, '2026-09-17 10:56:38'),
(669, 366, 77, '2026-10-06 04:56:38'),
(670, 366, 78, '2026-10-04 07:56:38'),
(671, 366, 81, '2026-09-25 19:56:38'),
(672, 366, 82, '2026-09-28 14:56:38'),
(673, 366, 83, '2026-09-14 19:56:38'),
(674, 366, 85, '2026-09-08 05:56:38'),
(675, 366, 86, '2026-09-09 07:56:38'),
(676, 366, 87, '2026-09-24 19:56:38'),
(677, 366, 91, '2026-09-15 17:56:38'),
(678, 366, 93, '2026-09-13 10:56:38'),
(679, 366, 95, '2026-09-20 14:56:38'),
(680, 366, 97, '2026-09-22 10:56:38'),
(681, 367, 1, '2026-09-10 09:56:38'),
(682, 367, 5, '2026-10-01 00:56:38'),
(683, 367, 9, '2026-08-27 11:56:38'),
(684, 367, 12, '2026-08-30 15:56:38'),
(685, 367, 13, '2026-09-30 22:56:38'),
(686, 367, 35, '2026-09-30 15:56:38'),
(687, 367, 14, '2026-09-01 18:56:38'),
(688, 367, 17, '2026-09-19 07:56:38'),
(689, 367, 40, '2026-09-10 10:56:38'),
(690, 367, 44, '2026-09-20 06:56:38'),
(691, 367, 45, '2026-09-27 06:56:38'),
(692, 367, 20, '2026-09-12 22:56:38'),
(693, 367, 48, '2026-09-04 01:56:38'),
(694, 367, 49, '2026-09-01 05:56:38'),
(695, 367, 50, '2026-08-31 13:56:38'),
(696, 367, 56, '2026-09-28 12:56:38'),
(697, 367, 57, '2026-10-03 15:56:38'),
(698, 367, 62, '2026-09-29 08:56:38'),
(699, 367, 63, '2026-09-13 03:56:38'),
(700, 367, 64, '2026-09-09 03:56:38'),
(701, 367, 70, '2026-08-28 18:56:38'),
(702, 367, 71, '2026-09-14 04:56:38'),
(703, 367, 76, '2026-09-07 06:56:38'),
(704, 367, 77, '2026-09-11 02:56:38'),
(705, 367, 78, '2026-09-24 10:56:38'),
(706, 367, 81, '2026-09-10 19:56:38'),
(707, 367, 82, '2026-09-10 18:56:38'),
(708, 367, 85, '2026-08-31 16:56:38'),
(709, 367, 86, '2026-09-17 18:56:38'),
(710, 367, 87, '2026-09-17 23:56:38'),
(711, 367, 93, '2026-09-02 04:56:38'),
(712, 367, 95, '2026-09-05 01:56:38'),
(713, 367, 97, '2026-09-15 23:56:38'),
(714, 368, 1, '2026-09-10 11:56:38'),
(715, 368, 9, '2026-09-29 08:56:38'),
(716, 368, 12, '2026-09-13 11:56:38'),
(717, 368, 13, '2026-09-20 08:56:38'),
(718, 368, 35, '2026-09-24 03:56:38'),
(719, 368, 17, '2026-09-10 12:56:38'),
(720, 368, 40, '2026-09-13 16:56:38'),
(721, 368, 44, '2026-09-06 20:56:38'),
(722, 368, 48, '2026-08-31 03:56:38'),
(723, 368, 49, '2026-09-06 23:56:38'),
(724, 368, 50, '2026-09-11 00:56:38'),
(725, 368, 56, '2026-08-30 11:56:38'),
(726, 368, 57, '2026-09-03 05:56:38'),
(727, 368, 62, '2026-09-15 10:56:38'),
(728, 368, 63, '2026-09-26 15:56:38'),
(729, 368, 70, '2026-09-25 14:56:38'),
(730, 368, 71, '2026-08-30 02:56:38'),
(731, 368, 76, '2026-09-26 16:56:38'),
(732, 368, 77, '2026-09-19 12:56:38'),
(733, 368, 78, '2026-09-09 22:56:38'),
(734, 368, 81, '2026-09-14 12:56:38'),
(735, 368, 82, '2026-09-21 20:56:38'),
(736, 368, 83, '2026-09-23 09:56:38'),
(737, 368, 85, '2026-09-14 11:56:38'),
(738, 368, 86, '2026-09-06 22:56:38'),
(739, 368, 91, '2026-09-02 07:56:38'),
(740, 368, 93, '2026-09-05 18:56:38'),
(741, 368, 95, '2026-10-03 22:56:38'),
(742, 368, 97, '2026-09-22 01:56:38'),
(743, 369, 1, '2026-10-03 02:56:38'),
(744, 369, 5, '2026-09-13 07:56:38'),
(745, 369, 9, '2026-10-02 19:56:38'),
(746, 369, 13, '2026-09-19 11:56:38'),
(747, 369, 35, '2026-09-22 07:56:38'),
(748, 369, 14, '2026-08-27 11:56:38'),
(749, 369, 17, '2026-08-29 01:56:38'),
(750, 369, 40, '2026-09-02 04:56:38'),
(751, 369, 44, '2026-09-05 14:56:38'),
(752, 369, 45, '2026-09-30 20:56:38'),
(753, 369, 20, '2026-09-21 22:56:38'),
(754, 369, 48, '2026-09-30 18:56:38'),
(755, 369, 49, '2026-09-22 16:56:38'),
(756, 369, 50, '2026-10-04 20:56:38'),
(757, 369, 56, '2026-09-13 10:56:38'),
(758, 369, 57, '2026-09-21 22:56:38'),
(759, 369, 62, '2026-09-03 16:56:38'),
(760, 369, 63, '2026-09-20 03:56:38'),
(761, 369, 70, '2026-09-13 22:56:38'),
(762, 369, 71, '2026-09-11 02:56:38'),
(763, 369, 76, '2026-09-28 13:56:38'),
(764, 369, 77, '2026-09-17 05:56:38'),
(765, 369, 78, '2026-09-28 14:56:38'),
(766, 369, 81, '2026-09-05 07:56:38'),
(767, 369, 82, '2026-09-03 22:56:38'),
(768, 369, 83, '2026-08-31 19:56:38'),
(769, 369, 85, '2026-10-01 20:56:38'),
(770, 369, 86, '2026-09-11 16:56:38'),
(771, 369, 93, '2026-09-04 21:56:38'),
(772, 369, 95, '2026-09-01 23:56:38'),
(773, 369, 97, '2026-09-18 14:56:38'),
(774, 369, 98, '2026-10-02 08:56:38'),
(775, 370, 1, '2026-09-09 01:56:38'),
(776, 370, 9, '2026-09-02 15:56:38'),
(777, 370, 12, '2026-09-15 10:56:38'),
(778, 370, 13, '2026-09-24 20:56:38'),
(779, 370, 35, '2026-09-01 05:56:38'),
(780, 370, 14, '2026-09-14 19:56:38'),
(781, 370, 17, '2026-10-05 03:56:38'),
(782, 370, 40, '2026-09-24 11:56:38'),
(783, 370, 44, '2026-08-27 21:56:38'),
(784, 370, 45, '2026-09-26 01:56:38'),
(785, 370, 48, '2026-09-20 08:56:38'),
(786, 370, 49, '2026-09-10 03:56:38'),
(787, 370, 50, '2026-09-26 15:56:38'),
(788, 370, 56, '2026-09-14 02:56:38'),
(789, 370, 57, '2026-10-05 12:56:38'),
(790, 370, 62, '2026-09-01 18:56:38'),
(791, 370, 63, '2026-10-02 19:56:38'),
(792, 370, 64, '2026-09-08 08:56:38'),
(793, 370, 70, '2026-09-27 14:56:38'),
(794, 370, 71, '2026-09-06 15:56:38'),
(795, 370, 76, '2026-10-06 01:56:38'),
(796, 370, 77, '2026-10-02 22:56:38'),
(797, 370, 78, '2026-10-03 14:56:38'),
(798, 370, 81, '2026-09-07 21:56:38'),
(799, 370, 82, '2026-08-30 00:56:38'),
(800, 370, 83, '2026-09-13 11:56:38'),
(801, 370, 85, '2026-09-09 08:56:38'),
(802, 370, 86, '2026-09-30 11:56:38'),
(803, 370, 87, '2026-09-13 14:56:38'),
(804, 370, 93, '2026-09-04 14:56:38'),
(805, 370, 95, '2026-09-21 12:56:38'),
(806, 370, 97, '2026-09-18 02:56:38'),
(807, 371, 1, '2026-09-16 14:56:38'),
(808, 371, 9, '2026-09-30 07:56:38'),
(809, 371, 13, '2026-09-04 10:56:38'),
(810, 371, 35, '2026-09-04 21:56:38'),
(811, 371, 17, '2026-09-29 13:56:38'),
(812, 371, 44, '2026-09-16 07:56:38'),
(813, 371, 45, '2026-09-18 13:56:38'),
(814, 371, 48, '2026-09-07 04:56:38'),
(815, 371, 49, '2026-09-16 17:56:38'),
(816, 371, 50, '2026-09-15 23:56:38'),
(817, 371, 56, '2026-10-01 22:56:38'),
(818, 371, 57, '2026-09-01 20:56:38'),
(819, 371, 62, '2026-10-05 06:56:38'),
(820, 371, 63, '2026-09-25 03:56:38'),
(821, 371, 64, '2026-10-05 07:56:38'),
(822, 371, 70, '2026-09-26 07:56:38'),
(823, 371, 71, '2026-08-29 08:56:38'),
(824, 371, 76, '2026-09-16 12:56:38'),
(825, 371, 77, '2026-09-30 15:56:38'),
(826, 371, 78, '2026-08-27 14:56:38'),
(827, 371, 81, '2026-09-20 17:56:38'),
(828, 371, 82, '2026-09-28 07:56:38'),
(829, 371, 83, '2026-10-03 15:56:38'),
(830, 371, 85, '2026-09-25 01:56:38'),
(831, 371, 86, '2026-09-11 03:56:38'),
(832, 371, 87, '2026-08-31 23:56:38'),
(833, 371, 91, '2026-08-29 04:56:38'),
(834, 371, 93, '2026-09-19 17:56:38'),
(835, 371, 95, '2026-08-30 22:56:38'),
(836, 371, 97, '2026-10-01 07:56:38'),
(837, 372, 1, '2026-10-03 14:56:38'),
(838, 372, 5, '2026-09-24 21:56:38'),
(839, 372, 9, '2026-09-27 19:56:38'),
(840, 372, 12, '2026-09-26 10:56:38'),
(841, 372, 13, '2026-09-23 18:56:38'),
(842, 372, 35, '2026-09-28 22:56:38'),
(843, 372, 17, '2026-09-15 13:56:38'),
(844, 372, 40, '2026-09-29 12:56:38'),
(845, 372, 44, '2026-09-02 17:56:38'),
(846, 372, 48, '2026-09-08 21:56:38'),
(847, 372, 49, '2026-09-15 07:56:38'),
(848, 372, 50, '2026-10-02 09:56:38'),
(849, 372, 56, '2026-09-22 17:56:38'),
(850, 372, 57, '2026-09-14 16:56:38'),
(851, 372, 62, '2026-10-05 14:56:38'),
(852, 372, 63, '2026-09-20 14:56:38'),
(853, 372, 70, '2026-09-27 23:56:38'),
(854, 372, 71, '2026-09-19 13:56:38'),
(855, 372, 76, '2026-09-10 23:56:38'),
(856, 372, 77, '2026-09-26 17:56:38'),
(857, 372, 78, '2026-09-11 05:56:38'),
(858, 372, 81, '2026-09-08 18:56:38'),
(859, 372, 82, '2026-08-31 16:56:38'),
(860, 372, 83, '2026-09-05 05:56:38'),
(861, 372, 85, '2026-08-27 16:56:38'),
(862, 372, 86, '2026-09-09 11:56:38'),
(863, 372, 87, '2026-09-24 21:56:39'),
(864, 372, 91, '2026-09-09 18:56:39'),
(865, 372, 93, '2026-09-22 12:56:39'),
(866, 372, 95, '2026-09-10 13:56:39'),
(867, 372, 97, '2026-09-05 01:56:39'),
(868, 373, 1, '2026-09-05 20:56:39'),
(869, 373, 5, '2026-10-05 16:56:39'),
(870, 373, 9, '2026-09-29 05:56:39'),
(871, 373, 13, '2026-09-27 23:56:39'),
(872, 373, 17, '2026-08-27 13:56:39'),
(873, 373, 40, '2026-09-19 23:56:39'),
(874, 373, 44, '2026-09-06 12:56:39'),
(875, 373, 48, '2026-09-06 19:56:39'),
(876, 373, 49, '2026-09-04 15:56:39'),
(877, 373, 50, '2026-09-12 04:56:39'),
(878, 373, 51, '2026-09-17 23:56:39'),
(879, 373, 56, '2026-09-11 08:56:39'),
(880, 373, 57, '2026-09-26 22:56:39'),
(881, 373, 62, '2026-09-12 06:56:39'),
(882, 373, 63, '2026-10-04 00:56:39'),
(883, 373, 64, '2026-09-22 09:56:39'),
(884, 373, 70, '2026-09-16 18:56:39'),
(885, 373, 71, '2026-09-16 17:56:39'),
(886, 373, 76, '2026-09-06 09:56:39'),
(887, 373, 77, '2026-10-03 02:56:39'),
(888, 373, 78, '2026-09-12 06:56:39'),
(889, 373, 81, '2026-09-04 02:56:39'),
(890, 373, 82, '2026-09-23 18:56:39'),
(891, 373, 83, '2026-09-07 06:56:39'),
(892, 373, 85, '2026-09-22 17:56:39'),
(893, 373, 86, '2026-09-02 04:56:39'),
(894, 373, 87, '2026-10-02 23:56:39'),
(895, 373, 91, '2026-10-05 23:56:39'),
(896, 373, 93, '2026-09-02 17:56:39'),
(897, 373, 95, '2026-09-25 12:56:39'),
(898, 373, 97, '2026-09-18 02:56:39'),
(899, 373, 98, '2026-10-03 14:56:39'),
(900, 374, 1, '2026-09-21 00:56:39'),
(901, 374, 9, '2026-10-06 02:56:39'),
(902, 374, 12, '2026-09-20 13:56:39'),
(903, 374, 31, '2026-09-24 05:56:39'),
(904, 374, 13, '2026-09-13 18:56:39'),
(905, 374, 35, '2026-09-07 13:56:39'),
(906, 374, 14, '2026-09-14 18:56:39'),
(907, 374, 17, '2026-09-19 09:56:39'),
(908, 374, 44, '2026-09-07 11:56:39'),
(909, 374, 45, '2026-08-28 22:56:39'),
(910, 374, 48, '2026-08-29 09:56:39'),
(911, 374, 49, '2026-09-09 20:56:39'),
(912, 374, 50, '2026-08-29 10:56:39'),
(913, 374, 51, '2026-09-01 06:56:39'),
(914, 374, 56, '2026-08-28 03:56:39'),
(915, 374, 57, '2026-09-15 20:56:39'),
(916, 374, 62, '2026-10-05 00:56:39'),
(917, 374, 63, '2026-09-21 21:56:39'),
(918, 374, 64, '2026-09-11 22:56:39'),
(919, 374, 70, '2026-09-22 04:56:39'),
(920, 374, 71, '2026-09-21 13:56:39'),
(921, 374, 76, '2026-09-08 11:56:39'),
(922, 374, 77, '2026-09-06 12:56:39'),
(923, 374, 78, '2026-09-23 04:56:39'),
(924, 374, 81, '2026-09-20 17:56:39'),
(925, 374, 82, '2026-09-20 10:56:39'),
(926, 374, 83, '2026-09-15 10:56:39'),
(927, 374, 85, '2026-09-03 03:56:39'),
(928, 374, 86, '2026-09-13 01:56:39'),
(929, 374, 87, '2026-09-25 06:56:39'),
(930, 374, 91, '2026-10-05 17:56:39'),
(931, 374, 93, '2026-09-06 07:56:39'),
(932, 374, 95, '2026-09-23 16:56:39'),
(933, 374, 97, '2026-09-07 13:56:39'),
(934, 314, 1, '2026-09-17 05:56:39'),
(935, 314, 21, '2026-10-06 23:56:39'),
(936, 314, 2, '2026-09-01 09:56:39'),
(937, 314, 5, '2026-09-10 04:56:39'),
(938, 314, 24, '2026-09-21 22:56:39'),
(939, 314, 9, '2026-09-29 21:56:39'),
(940, 314, 13, '2026-10-03 04:56:39'),
(941, 314, 35, '2026-08-30 02:56:39'),
(942, 314, 14, '2026-09-28 03:56:39'),
(943, 314, 36, '2026-09-12 21:56:39'),
(944, 314, 44, '2026-09-13 21:56:39'),
(945, 314, 45, '2026-09-28 10:56:39'),
(946, 314, 20, '2026-09-23 18:56:39'),
(947, 314, 48, '2026-09-08 12:56:39'),
(948, 314, 49, '2026-10-03 07:56:39'),
(949, 314, 56, '2026-09-16 16:56:39'),
(950, 314, 57, '2026-09-05 06:56:39'),
(951, 314, 62, '2026-08-28 04:56:39'),
(952, 314, 63, '2026-10-06 03:56:39'),
(953, 314, 64, '2026-08-29 00:56:39'),
(954, 314, 70, '2026-09-04 00:56:39'),
(955, 314, 76, '2026-09-13 03:56:39'),
(956, 314, 85, '2026-09-01 09:56:39'),
(957, 314, 86, '2026-10-03 17:56:39'),
(958, 314, 87, '2026-09-24 04:56:39'),
(959, 314, 88, '2026-09-28 17:56:39'),
(960, 314, 91, '2026-08-29 17:56:39'),
(961, 314, 93, '2026-08-27 12:56:39'),
(962, 314, 95, '2026-10-02 01:56:39'),
(963, 314, 81, '2026-10-07 02:17:02');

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
(5, 314, '675e5a0057824c2ea8f96baa09cd883d', 'android', 'samsung', 'SM-A165F', '16', 36, 1, '384x832', '1.72.0', '172', 'en-GB', 'EAT', 180, NULL, '{\"app\": {\"name\": \"QalinUp\", \"theme\": \"system\", \"package\": \"com.kulmis.ilays\", \"installer\": \"com.android.shell\", \"build_mode\": \"release\", \"cache_entries\": 9, \"push_permission\": \"authorized\", \"push_enabled_in_app\": true}, \"device\": {\"abis\": [\"arm64-v8a\", \"armeabi-v7a\", \"armeabi\"], \"board\": \"a16\", \"brand\": \"samsung\", \"device\": \"a16\", \"abis_64\": [\"arm64-v8a\"], \"low_ram\": false, \"os_base\": \"samsung/a16nsxx/a16:16/BP4A.251205.006/A165FXXU9DZE7:user/release-keys\", \"product\": \"a16nsxx\", \"build_id\": \"BP4A.251205.006\", \"hardware\": \"mt6789\", \"bootloader\": \"A165FXXSBDZH6\", \"build_tags\": \"release-keys\", \"build_type\": \"user\", \"fingerprint\": \"samsung/a16nsxx/a16:16/BP4A.251205.006/A165FXXSBDZH6:user/release-keys\", \"os_codename\": \"REL\", \"preview_sdk\": 0, \"build_display\": \"BP4A.251205.006.A165FXXSBDZH6\", \"os_incremental\": \"A165FXXSBDZH6\", \"security_patch\": \"2026-08-05\"}, \"region\": {\"locales\": [\"en-GB\"], \"uses_24h\": true, \"local_time\": \"2026-10-10T08:23:14.707833\", \"system_locale\": \"en_GB\"}, \"display\": {\"safe_top\": 100, \"brightness\": \"dark\", \"text_scale\": 1, \"pixel_ratio\": 2.81, \"safe_bottom\": 135, \"refresh_rate\": 90, \"physical_width\": 1080, \"physical_height\": 2340}, \"runtime\": {\"dart\": \"3.13.2\", \"os_full\": \"BP4A.251205.006.A165FXXSBDZH6\", \"cpu_cores\": 8, \"memory_mb\": 251, \"memory_peak_mb\": 253}, \"accessibility\": {\"bold_text\": false, \"high_contrast\": false, \"invert_colors\": false, \"reduce_motion\": false, \"screen_reader\": false, \"disable_animations\": false}}', '2026-10-10 02:23:07', '2026-10-10 02:23:18', '2026-10-10 02:23:07', '2026-10-10 02:23:18');

-- --------------------------------------------------------

--
-- Table structure for table `user_notifications`
--

CREATE TABLE `user_notifications` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `actor_id` bigint UNSIGNED DEFAULT NULL,
  `type` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL,
  `post_id` bigint UNSIGNED DEFAULT NULL,
  `achievement_id` bigint UNSIGNED DEFAULT NULL,
  `read_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `user_notifications`
--

INSERT INTO `user_notifications` (`id`, `user_id`, `actor_id`, `type`, `post_id`, `achievement_id`, `read_at`, `created_at`, `updated_at`) VALUES
(1, 348, 349, 'post_like', 1, NULL, '2026-08-29 17:24:17', '2026-08-29 16:24:17', '2026-08-29 16:24:17'),
(2, 348, 361, 'post_like', 1, NULL, '2026-08-29 19:21:17', '2026-08-29 18:21:17', '2026-08-29 18:21:17'),
(3, 348, 363, 'post_like', 1, NULL, '2026-08-29 10:29:17', '2026-08-29 09:29:17', '2026-08-29 09:29:17'),
(4, 348, 370, 'post_like', 1, NULL, '2026-08-30 09:09:17', '2026-08-30 08:09:17', '2026-08-30 08:09:17'),
(5, 348, 350, 'post_like', 1, NULL, '2026-08-29 14:52:17', '2026-08-29 13:52:17', '2026-08-29 13:52:17'),
(6, 348, 365, 'post_like', 1, NULL, '2026-08-29 06:30:17', '2026-08-29 05:30:17', '2026-08-29 05:30:17'),
(7, 355, 354, 'post_like', 2, NULL, NULL, '2026-10-06 18:16:21', '2026-10-06 18:16:21'),
(8, 355, 362, 'post_like', 2, NULL, NULL, '2026-10-07 01:56:30', '2026-10-07 01:56:30'),
(9, 355, 372, 'post_like', 2, NULL, NULL, '2026-10-07 01:56:30', '2026-10-07 01:56:30'),
(10, 355, 353, 'post_like', 2, NULL, NULL, '2026-10-07 01:56:30', '2026-10-07 01:56:30'),
(11, 355, 371, 'post_like', 2, NULL, NULL, '2026-10-06 07:12:21', '2026-10-06 07:12:21'),
(12, 362, 356, 'post_like', 3, NULL, '2026-09-09 06:38:21', '2026-09-09 05:38:21', '2026-09-09 05:38:21'),
(13, 362, 346, 'post_like', 3, NULL, '2026-09-10 18:52:21', '2026-09-10 17:52:21', '2026-09-10 17:52:21'),
(14, 362, 366, 'post_like', 3, NULL, '2026-09-10 16:37:21', '2026-09-10 15:37:21', '2026-09-10 15:37:21'),
(15, 362, 359, 'post_like', 3, NULL, '2026-09-09 13:26:21', '2026-09-09 12:26:21', '2026-09-09 12:26:21'),
(16, 362, 352, 'post_like', 3, NULL, '2026-09-10 01:28:21', '2026-09-10 00:28:21', '2026-09-10 00:28:21'),
(17, 362, 353, 'post_like', 3, NULL, '2026-09-10 18:48:21', '2026-09-10 17:48:21', '2026-09-10 17:48:21'),
(18, 362, 373, 'post_like', 3, NULL, '2026-09-10 15:04:21', '2026-09-10 14:04:21', '2026-09-10 14:04:21'),
(19, 362, 360, 'post_like', 3, NULL, '2026-09-10 09:51:21', '2026-09-10 08:51:21', '2026-09-10 08:51:21'),
(20, 362, 368, 'post_like', 3, NULL, '2026-09-09 14:24:21', '2026-09-09 13:24:21', '2026-09-09 13:24:21'),
(21, 362, 347, 'post_like', 3, NULL, '2026-09-09 00:54:21', '2026-09-08 23:54:21', '2026-09-08 23:54:21'),
(22, 362, 365, 'post_like', 3, NULL, '2026-09-09 21:25:21', '2026-09-09 20:25:21', '2026-09-09 20:25:21'),
(23, 362, 349, 'post_like', 3, NULL, '2026-09-10 16:21:21', '2026-09-10 15:21:21', '2026-09-10 15:21:21'),
(24, 362, 358, 'post_like', 3, NULL, '2026-09-10 16:35:21', '2026-09-10 15:35:21', '2026-09-10 15:35:21'),
(25, 362, 370, 'post_like', 3, NULL, '2026-09-09 02:06:21', '2026-09-09 01:06:21', '2026-09-09 01:06:21'),
(26, 362, 354, 'post_like', 3, NULL, '2026-09-09 02:51:21', '2026-09-09 01:51:21', '2026-09-09 01:51:21'),
(27, 362, 350, 'post_like', 3, NULL, '2026-09-09 20:25:21', '2026-09-09 19:25:21', '2026-09-09 19:25:21'),
(28, 362, 372, 'post_like', 3, NULL, '2026-09-10 15:06:21', '2026-09-10 14:06:21', '2026-09-10 14:06:21'),
(29, 362, 364, 'post_like', 3, NULL, '2026-09-09 23:51:21', '2026-09-09 22:51:21', '2026-09-09 22:51:21'),
(30, 362, 345, 'post_like', 3, NULL, '2026-09-10 13:13:21', '2026-09-10 12:13:21', '2026-09-10 12:13:21'),
(31, 362, 369, 'post_like', 3, NULL, '2026-09-09 20:10:21', '2026-09-09 19:10:21', '2026-09-09 19:10:21'),
(32, 362, 363, 'post_like', 3, NULL, '2026-09-09 14:49:21', '2026-09-09 13:49:21', '2026-09-09 13:49:21'),
(33, 362, 361, 'post_like', 3, NULL, '2026-09-09 17:32:21', '2026-09-09 16:32:21', '2026-09-09 16:32:21'),
(34, 362, 348, 'post_like', 3, NULL, '2026-09-10 21:38:21', '2026-09-10 20:38:21', '2026-09-10 20:38:21'),
(35, 369, 361, 'post_like', 4, NULL, '2026-09-11 09:27:23', '2026-09-11 08:27:23', '2026-09-11 08:27:23'),
(36, 369, 362, 'post_like', 4, NULL, '2026-09-11 14:22:23', '2026-09-11 13:22:23', '2026-09-11 13:22:23'),
(37, 369, 352, 'post_like', 4, NULL, '2026-09-11 04:15:23', '2026-09-11 03:15:23', '2026-09-11 03:15:23'),
(38, 369, 367, 'post_like', 4, NULL, '2026-09-12 03:28:23', '2026-09-12 02:28:23', '2026-09-12 02:28:23'),
(39, 369, 371, 'post_like', 4, NULL, '2026-09-11 22:07:23', '2026-09-11 21:07:23', '2026-09-11 21:07:23'),
(40, 346, 356, 'post_like', 5, NULL, '2026-09-06 04:09:23', '2026-09-06 03:09:23', '2026-09-06 03:09:23'),
(41, 346, 368, 'post_like', 5, NULL, '2026-09-07 07:26:23', '2026-09-07 06:26:23', '2026-09-07 06:26:23'),
(42, 346, 373, 'post_like', 5, NULL, '2026-09-07 03:09:23', '2026-09-07 02:09:23', '2026-09-07 02:09:23'),
(43, 346, 348, 'post_like', 5, NULL, '2026-09-07 08:21:23', '2026-09-07 07:21:23', '2026-09-07 07:21:23'),
(44, 346, 347, 'post_like', 5, NULL, '2026-09-07 04:15:23', '2026-09-07 03:15:23', '2026-09-07 03:15:23'),
(45, 346, 362, 'post_like', 5, NULL, '2026-09-06 17:41:23', '2026-09-06 16:41:23', '2026-09-06 16:41:23'),
(46, 346, 359, 'post_like', 5, NULL, '2026-09-06 22:57:23', '2026-09-06 21:57:23', '2026-09-06 21:57:23'),
(47, 346, 349, 'post_like', 5, NULL, '2026-09-06 13:30:23', '2026-09-06 12:30:23', '2026-09-06 12:30:23'),
(48, 353, 374, 'post_like', 6, NULL, '2026-09-21 08:11:25', '2026-09-21 07:11:25', '2026-09-21 07:11:25'),
(49, 353, 370, 'post_like', 6, NULL, '2026-09-21 07:02:25', '2026-09-21 06:02:25', '2026-09-21 06:02:25'),
(50, 353, 355, 'post_like', 6, NULL, '2026-09-20 06:14:25', '2026-09-20 05:14:25', '2026-09-20 05:14:25'),
(51, 353, 369, 'post_like', 6, NULL, '2026-09-20 00:42:25', '2026-09-19 23:42:25', '2026-09-19 23:42:25'),
(52, 367, 370, 'post_like', 8, NULL, '2026-09-30 01:10:26', '2026-09-30 00:10:26', '2026-09-30 00:10:26'),
(53, 367, 369, 'post_like', 8, NULL, '2026-09-28 08:11:26', '2026-09-28 07:11:26', '2026-09-28 07:11:26'),
(54, 367, 352, 'post_like', 8, NULL, '2026-09-28 09:51:26', '2026-09-28 08:51:26', '2026-09-28 08:51:26'),
(55, 367, 373, 'post_like', 8, NULL, '2026-09-28 08:00:26', '2026-09-28 07:00:26', '2026-09-28 07:00:26'),
(56, 367, 360, 'post_like', 8, NULL, '2026-09-28 11:31:26', '2026-09-28 10:31:26', '2026-09-28 10:31:26'),
(57, 367, 362, 'post_like', 8, NULL, '2026-09-28 07:44:26', '2026-09-28 06:44:26', '2026-09-28 06:44:26'),
(58, 367, 372, 'post_like', 8, NULL, '2026-09-28 15:07:26', '2026-09-28 14:07:26', '2026-09-28 14:07:26'),
(59, 367, 364, 'post_like', 8, NULL, '2026-09-29 04:14:26', '2026-09-29 03:14:26', '2026-09-29 03:14:26'),
(60, 367, 368, 'post_like', 8, NULL, '2026-09-28 04:09:26', '2026-09-28 03:09:26', '2026-09-28 03:09:26'),
(61, 367, 374, 'post_like', 8, NULL, '2026-09-29 16:08:26', '2026-09-29 15:08:26', '2026-09-29 15:08:26'),
(62, 367, 356, 'post_like', 8, NULL, '2026-09-29 07:26:26', '2026-09-29 06:26:26', '2026-09-29 06:26:26'),
(63, 367, 349, 'post_like', 8, NULL, '2026-09-29 19:35:26', '2026-09-29 18:35:26', '2026-09-29 18:35:26'),
(64, 367, 348, 'post_like', 8, NULL, '2026-09-29 04:53:26', '2026-09-29 03:53:26', '2026-09-29 03:53:26'),
(65, 367, 357, 'post_like', 8, NULL, '2026-09-30 00:43:26', '2026-09-29 23:43:26', '2026-09-29 23:43:26'),
(66, 367, 353, 'post_like', 8, NULL, '2026-09-29 01:32:26', '2026-09-29 00:32:26', '2026-09-29 00:32:26'),
(67, 374, 359, 'post_like', 9, NULL, '2026-08-24 14:48:26', '2026-08-24 13:48:26', '2026-08-24 13:48:26'),
(68, 374, 368, 'post_like', 9, NULL, '2026-08-25 00:38:26', '2026-08-24 23:38:26', '2026-08-24 23:38:26'),
(69, 374, 347, 'post_like', 9, NULL, '2026-08-24 13:50:26', '2026-08-24 12:50:26', '2026-08-24 12:50:26'),
(70, 374, 345, 'post_like', 9, NULL, '2026-08-25 01:29:26', '2026-08-25 00:29:26', '2026-08-25 00:29:26'),
(71, 374, 346, 'post_like', 9, NULL, '2026-08-25 09:54:26', '2026-08-25 08:54:26', '2026-08-25 08:54:26'),
(72, 374, 350, 'post_like', 9, NULL, '2026-08-24 12:22:26', '2026-08-24 11:22:26', '2026-08-24 11:22:26'),
(73, 374, 360, 'post_like', 9, NULL, '2026-08-24 12:14:26', '2026-08-24 11:14:26', '2026-08-24 11:14:26'),
(74, 374, 372, 'post_like', 9, NULL, '2026-08-23 13:58:26', '2026-08-23 12:58:26', '2026-08-23 12:58:26'),
(75, 351, 355, 'post_like', 10, NULL, '2026-09-21 10:26:29', '2026-09-21 09:26:29', '2026-09-21 09:26:29'),
(76, 351, 352, 'post_like', 10, NULL, '2026-09-21 12:38:29', '2026-09-21 11:38:29', '2026-09-21 11:38:29'),
(77, 351, 362, 'post_like', 10, NULL, '2026-09-21 17:10:29', '2026-09-21 16:10:29', '2026-09-21 16:10:29'),
(78, 351, 360, 'post_like', 10, NULL, '2026-09-20 20:48:29', '2026-09-20 19:48:29', '2026-09-20 19:48:29'),
(79, 351, 354, 'post_like', 10, NULL, '2026-09-21 09:43:29', '2026-09-21 08:43:29', '2026-09-21 08:43:29'),
(80, 351, 346, 'post_like', 10, NULL, '2026-09-20 14:57:29', '2026-09-20 13:57:29', '2026-09-20 13:57:29'),
(81, 351, 350, 'post_like', 10, NULL, '2026-09-21 11:14:29', '2026-09-21 10:14:29', '2026-09-21 10:14:29'),
(82, 358, 350, 'post_like', 11, NULL, '2026-09-22 23:11:29', '2026-09-22 22:11:29', '2026-09-22 22:11:29'),
(83, 358, 355, 'post_like', 11, NULL, '2026-09-23 03:33:29', '2026-09-23 02:33:29', '2026-09-23 02:33:29'),
(84, 358, 372, 'post_like', 11, NULL, '2026-09-22 01:25:29', '2026-09-22 00:25:29', '2026-09-22 00:25:29'),
(85, 358, 347, 'post_like', 11, NULL, '2026-09-22 00:52:29', '2026-09-21 23:52:29', '2026-09-21 23:52:29'),
(86, 358, 354, 'post_like', 11, NULL, '2026-09-23 07:56:29', '2026-09-23 06:56:29', '2026-09-23 06:56:29'),
(87, 365, 349, 'post_like', 12, NULL, '2026-08-27 15:58:32', '2026-08-27 14:58:32', '2026-08-27 14:58:32'),
(88, 365, 357, 'post_like', 12, NULL, '2026-08-27 22:02:32', '2026-08-27 21:02:32', '2026-08-27 21:02:32'),
(89, 365, 360, 'post_like', 12, NULL, '2026-08-28 09:04:32', '2026-08-28 08:04:32', '2026-08-28 08:04:32'),
(90, 365, 362, 'post_like', 12, NULL, '2026-08-27 17:41:32', '2026-08-27 16:41:32', '2026-08-27 16:41:32'),
(91, 365, 345, 'post_like', 12, NULL, '2026-08-28 19:28:32', '2026-08-28 18:28:32', '2026-08-28 18:28:32'),
(92, 365, 355, 'post_like', 12, NULL, '2026-08-28 19:01:32', '2026-08-28 18:01:32', '2026-08-28 18:01:32'),
(93, 365, 367, 'post_like', 12, NULL, '2026-08-27 18:34:32', '2026-08-27 17:34:32', '2026-08-27 17:34:32'),
(94, 365, 347, 'post_like', 12, NULL, '2026-08-27 18:57:32', '2026-08-27 17:57:32', '2026-08-27 17:57:32'),
(95, 372, 348, 'post_like', 13, NULL, '2026-09-17 23:01:32', '2026-09-17 22:01:32', '2026-09-17 22:01:32'),
(96, 372, 367, 'post_like', 13, NULL, '2026-09-18 11:47:32', '2026-09-18 10:47:32', '2026-09-18 10:47:32'),
(97, 372, 360, 'post_like', 13, NULL, '2026-09-16 14:08:32', '2026-09-16 13:08:32', '2026-09-16 13:08:32'),
(98, 372, 349, 'post_like', 13, NULL, '2026-09-16 22:33:32', '2026-09-16 21:33:32', '2026-09-16 21:33:32'),
(99, 372, 347, 'post_like', 13, NULL, '2026-09-16 15:37:32', '2026-09-16 14:37:32', '2026-09-16 14:37:32'),
(100, 372, 368, 'post_like', 13, NULL, '2026-09-16 16:19:32', '2026-09-16 15:19:32', '2026-09-16 15:19:32'),
(101, 349, 370, 'post_like', 14, NULL, NULL, '2026-10-06 09:19:33', '2026-10-06 09:19:33'),
(102, 356, 369, 'post_like', 15, NULL, '2026-09-15 19:27:33', '2026-09-15 18:27:33', '2026-09-15 18:27:33'),
(103, 356, 373, 'post_like', 15, NULL, '2026-09-17 02:06:33', '2026-09-17 01:06:33', '2026-09-17 01:06:33'),
(104, 356, 370, 'post_like', 15, NULL, '2026-09-15 22:28:33', '2026-09-15 21:28:33', '2026-09-15 21:28:33'),
(105, 356, 362, 'post_like', 15, NULL, '2026-09-17 02:39:33', '2026-09-17 01:39:33', '2026-09-17 01:39:33'),
(106, 356, 357, 'post_like', 15, NULL, '2026-09-17 10:35:33', '2026-09-17 09:35:33', '2026-09-17 09:35:33'),
(107, 356, 372, 'post_like', 15, NULL, '2026-09-16 22:35:33', '2026-09-16 21:35:33', '2026-09-16 21:35:33'),
(108, 363, 354, 'post_like', 16, NULL, '2026-09-01 21:39:36', '2026-09-01 20:39:36', '2026-09-01 20:39:36'),
(109, 363, 370, 'post_like', 16, NULL, '2026-09-01 16:14:36', '2026-09-01 15:14:36', '2026-09-01 15:14:36'),
(110, 363, 345, 'post_like', 16, NULL, '2026-09-01 23:47:36', '2026-09-01 22:47:36', '2026-09-01 22:47:36'),
(111, 363, 351, 'post_like', 16, NULL, '2026-09-01 20:23:36', '2026-09-01 19:23:36', '2026-09-01 19:23:36'),
(112, 363, 353, 'post_like', 16, NULL, '2026-09-01 10:19:36', '2026-09-01 09:19:36', '2026-09-01 09:19:36'),
(113, 363, 369, 'post_like', 16, NULL, '2026-09-01 17:17:36', '2026-09-01 16:17:36', '2026-09-01 16:17:36'),
(114, 363, 361, 'post_like', 16, NULL, '2026-09-01 03:36:36', '2026-09-01 02:36:36', '2026-09-01 02:36:36'),
(115, 363, 356, 'post_like', 16, NULL, '2026-09-01 07:14:36', '2026-09-01 06:14:36', '2026-09-01 06:14:36'),
(116, 363, 365, 'post_like', 16, NULL, '2026-09-02 00:30:36', '2026-09-01 23:30:36', '2026-09-01 23:30:36'),
(117, 363, 372, 'post_like', 16, NULL, '2026-09-01 22:00:36', '2026-09-01 21:00:36', '2026-09-01 21:00:36'),
(118, 363, 367, 'post_like', 16, NULL, '2026-09-01 11:28:36', '2026-09-01 10:28:36', '2026-09-01 10:28:36'),
(119, 363, 359, 'post_like', 16, NULL, '2026-08-31 22:41:36', '2026-08-31 21:41:36', '2026-08-31 21:41:36'),
(120, 363, 350, 'post_like', 16, NULL, '2026-09-01 08:25:36', '2026-09-01 07:25:36', '2026-09-01 07:25:36'),
(121, 363, 347, 'post_like', 16, NULL, '2026-09-01 05:24:36', '2026-09-01 04:24:36', '2026-09-01 04:24:36'),
(122, 370, 352, 'post_like', 17, NULL, '2026-10-03 05:55:36', '2026-10-03 04:55:36', '2026-10-03 04:55:36'),
(123, 370, 360, 'post_like', 17, NULL, '2026-10-03 14:47:36', '2026-10-03 13:47:36', '2026-10-03 13:47:36'),
(124, 370, 345, 'post_like', 17, NULL, '2026-10-04 15:26:36', '2026-10-04 14:26:36', '2026-10-04 14:26:36'),
(125, 370, 355, 'post_like', 17, NULL, '2026-10-04 22:09:36', '2026-10-04 21:09:36', '2026-10-04 21:09:36'),
(126, 370, 367, 'post_like', 17, NULL, NULL, '2026-10-05 02:10:36', '2026-10-05 02:10:36'),
(127, 370, 356, 'post_like', 17, NULL, '2026-10-03 20:15:36', '2026-10-03 19:15:36', '2026-10-03 19:15:36'),
(128, 370, 372, 'post_like', 17, NULL, '2026-10-04 05:48:36', '2026-10-04 04:48:36', '2026-10-04 04:48:36'),
(129, 347, 372, 'post_like', 18, NULL, '2026-08-28 17:03:37', '2026-08-28 16:03:37', '2026-08-28 16:03:37'),
(130, 347, 349, 'post_like', 18, NULL, '2026-08-27 19:44:37', '2026-08-27 18:44:37', '2026-08-27 18:44:37'),
(131, 347, 365, 'post_like', 18, NULL, '2026-08-27 19:35:37', '2026-08-27 18:35:37', '2026-08-27 18:35:37'),
(132, 347, 371, 'post_like', 18, NULL, '2026-08-28 00:39:37', '2026-08-27 23:39:37', '2026-08-27 23:39:37'),
(133, 347, 354, 'post_like', 18, NULL, '2026-08-28 16:41:37', '2026-08-28 15:41:37', '2026-08-28 15:41:37'),
(134, 347, 350, 'post_like', 18, NULL, '2026-08-27 23:53:37', '2026-08-27 22:53:37', '2026-08-27 22:53:37'),
(135, 347, 352, 'post_like', 18, NULL, '2026-08-28 07:42:37', '2026-08-28 06:42:37', '2026-08-28 06:42:37'),
(136, 347, 361, 'post_like', 18, NULL, '2026-08-27 08:22:37', '2026-08-27 07:22:37', '2026-08-27 07:22:37'),
(137, 354, 355, 'post_like', 19, NULL, '2026-09-20 23:50:37', '2026-09-20 22:50:37', '2026-09-20 22:50:37'),
(138, 354, 367, 'post_like', 19, NULL, '2026-09-19 10:30:37', '2026-09-19 09:30:37', '2026-09-19 09:30:37'),
(139, 354, 370, 'post_like', 19, NULL, '2026-09-21 01:31:37', '2026-09-21 00:31:37', '2026-09-21 00:31:37'),
(140, 354, 360, 'post_like', 19, NULL, '2026-09-21 03:48:37', '2026-09-21 02:48:37', '2026-09-21 02:48:37'),
(141, 368, 363, 'post_like', 21, NULL, '2026-09-20 19:14:41', '2026-09-20 18:14:41', '2026-09-20 18:14:41'),
(142, 368, 353, 'post_like', 21, NULL, '2026-09-20 08:56:41', '2026-09-20 07:56:41', '2026-09-20 07:56:41'),
(143, 368, 364, 'post_like', 21, NULL, '2026-09-20 20:28:41', '2026-09-20 19:28:41', '2026-09-20 19:28:41'),
(144, 368, 347, 'post_like', 21, NULL, '2026-09-20 19:16:41', '2026-09-20 18:16:41', '2026-09-20 18:16:41'),
(145, 368, 348, 'post_like', 21, NULL, '2026-09-21 02:20:41', '2026-09-21 01:20:41', '2026-09-21 01:20:41'),
(146, 368, 374, 'post_like', 21, NULL, '2026-09-20 05:08:41', '2026-09-20 04:08:41', '2026-09-20 04:08:41'),
(147, 368, 359, 'post_like', 21, NULL, '2026-09-21 12:34:41', '2026-09-21 11:34:41', '2026-09-21 11:34:41'),
(148, 345, 347, 'post_like', 22, NULL, '2026-09-21 17:08:43', '2026-09-21 16:08:43', '2026-09-21 16:08:43'),
(149, 345, 349, 'post_like', 22, NULL, '2026-09-21 13:17:43', '2026-09-21 12:17:43', '2026-09-21 12:17:43'),
(150, 345, 365, 'post_like', 22, NULL, '2026-09-21 06:59:43', '2026-09-21 05:59:43', '2026-09-21 05:59:43'),
(151, 345, 359, 'post_like', 22, NULL, '2026-09-22 08:32:43', '2026-09-22 07:32:43', '2026-09-22 07:32:43'),
(152, 352, 355, 'post_like', 23, NULL, '2026-09-02 09:24:43', '2026-09-02 08:24:43', '2026-09-02 08:24:43'),
(153, 352, 369, 'post_like', 23, NULL, '2026-09-01 06:24:43', '2026-09-01 05:24:43', '2026-09-01 05:24:43'),
(154, 352, 351, 'post_like', 23, NULL, '2026-09-01 05:01:43', '2026-09-01 04:01:43', '2026-09-01 04:01:43'),
(155, 352, 365, 'post_like', 23, NULL, '2026-09-01 05:15:43', '2026-09-01 04:15:43', '2026-09-01 04:15:43'),
(156, 352, 350, 'post_like', 23, NULL, '2026-09-01 06:39:43', '2026-09-01 05:39:43', '2026-09-01 05:39:43'),
(157, 352, 367, 'post_like', 23, NULL, '2026-08-31 17:22:43', '2026-08-31 16:22:43', '2026-08-31 16:22:43'),
(158, 352, 358, 'post_like', 23, NULL, '2026-09-01 21:18:43', '2026-09-01 20:18:43', '2026-09-01 20:18:43'),
(159, 359, 352, 'post_like', 24, NULL, '2026-09-24 06:06:44', '2026-09-24 05:06:44', '2026-09-24 05:06:44'),
(160, 359, 366, 'post_like', 24, NULL, '2026-09-24 09:30:44', '2026-09-24 08:30:44', '2026-09-24 08:30:44'),
(161, 359, 345, 'post_like', 24, NULL, '2026-09-24 17:44:44', '2026-09-24 16:44:44', '2026-09-24 16:44:44'),
(162, 359, 349, 'post_like', 24, NULL, '2026-09-24 23:02:44', '2026-09-24 22:02:44', '2026-09-24 22:02:44'),
(163, 366, 346, 'post_like', 25, NULL, '2026-09-01 04:44:44', '2026-09-01 03:44:44', '2026-09-01 03:44:44'),
(164, 366, 345, 'post_like', 25, NULL, '2026-09-01 21:00:44', '2026-09-01 20:00:44', '2026-09-01 20:00:44'),
(165, 373, 348, 'post_like', 26, NULL, '2026-08-30 23:23:45', '2026-08-30 22:23:45', '2026-08-30 22:23:45'),
(166, 373, 352, 'post_like', 26, NULL, '2026-08-30 12:05:45', '2026-08-30 11:05:45', '2026-08-30 11:05:45'),
(167, 350, 366, 'post_like', 27, NULL, '2026-09-24 00:12:45', '2026-09-23 23:12:45', '2026-09-23 23:12:45'),
(168, 357, 366, 'post_like', 28, NULL, '2026-08-26 21:34:49', '2026-08-26 20:34:49', '2026-08-26 20:34:49'),
(169, 357, 348, 'post_like', 28, NULL, '2026-08-26 02:10:49', '2026-08-26 01:10:49', '2026-08-26 01:10:49'),
(170, 357, 370, 'post_like', 28, NULL, '2026-08-27 01:52:49', '2026-08-27 00:52:49', '2026-08-27 00:52:49'),
(171, 357, 361, 'post_like', 28, NULL, '2026-08-26 13:47:49', '2026-08-26 12:47:49', '2026-08-26 12:47:49'),
(172, 357, 374, 'post_like', 28, NULL, '2026-08-26 12:17:49', '2026-08-26 11:17:49', '2026-08-26 11:17:49'),
(173, 357, 350, 'post_like', 28, NULL, '2026-08-26 12:27:49', '2026-08-26 11:27:49', '2026-08-26 11:27:49'),
(174, 357, 345, 'post_like', 28, NULL, '2026-08-25 14:20:49', '2026-08-25 13:20:49', '2026-08-25 13:20:49'),
(175, 357, 365, 'post_like', 28, NULL, '2026-08-25 23:41:49', '2026-08-25 22:41:49', '2026-08-25 22:41:49'),
(176, 357, 352, 'post_like', 28, NULL, '2026-08-25 12:18:49', '2026-08-25 11:18:49', '2026-08-25 11:18:49'),
(177, 357, 346, 'post_like', 28, NULL, '2026-08-27 01:06:49', '2026-08-27 00:06:49', '2026-08-27 00:06:49'),
(178, 357, 355, 'post_like', 28, NULL, '2026-08-26 21:54:49', '2026-08-26 20:54:49', '2026-08-26 20:54:49'),
(179, 357, 359, 'post_like', 28, NULL, '2026-08-25 21:23:49', '2026-08-25 20:23:49', '2026-08-25 20:23:49'),
(180, 357, 362, 'post_like', 28, NULL, '2026-08-26 11:38:49', '2026-08-26 10:38:49', '2026-08-26 10:38:49'),
(181, 357, 369, 'post_like', 28, NULL, '2026-08-26 05:56:49', '2026-08-26 04:56:49', '2026-08-26 04:56:49'),
(182, 371, 345, 'post_like', 30, NULL, '2026-09-29 14:50:53', '2026-09-29 13:50:53', '2026-09-29 13:50:53'),
(183, 371, 348, 'post_like', 30, NULL, '2026-09-30 08:37:53', '2026-09-30 07:37:53', '2026-09-30 07:37:53'),
(184, 371, 365, 'post_like', 30, NULL, '2026-09-29 05:09:53', '2026-09-29 04:09:53', '2026-09-29 04:09:53'),
(185, 371, 372, 'post_like', 30, NULL, '2026-09-30 05:39:53', '2026-09-30 04:39:53', '2026-09-30 04:39:53'),
(186, 371, 346, 'post_like', 30, NULL, '2026-09-30 12:30:53', '2026-09-30 11:30:53', '2026-09-30 11:30:53'),
(187, 371, 350, 'post_like', 30, NULL, '2026-09-28 21:28:53', '2026-09-28 20:28:53', '2026-09-28 20:28:53'),
(188, 348, 369, 'post_like', 31, NULL, '2026-08-24 02:34:53', '2026-08-24 01:34:53', '2026-08-24 01:34:53'),
(189, 348, 347, 'post_like', 31, NULL, '2026-08-23 22:01:53', '2026-08-23 21:01:53', '2026-08-23 21:01:53'),
(190, 348, 351, 'post_like', 31, NULL, '2026-08-24 20:52:53', '2026-08-24 19:52:53', '2026-08-24 19:52:53'),
(191, 348, 366, 'post_like', 31, NULL, '2026-08-24 16:48:53', '2026-08-24 15:48:53', '2026-08-24 15:48:53'),
(192, 348, 358, 'post_like', 31, NULL, '2026-08-24 11:41:53', '2026-08-24 10:41:53', '2026-08-24 10:41:53'),
(193, 348, 363, 'post_like', 31, NULL, '2026-08-24 23:06:53', '2026-08-24 22:06:53', '2026-08-24 22:06:53'),
(194, 348, 353, 'post_like', 31, NULL, '2026-08-24 05:59:53', '2026-08-24 04:59:53', '2026-08-24 04:59:53'),
(195, 348, 345, 'post_like', 31, NULL, '2026-08-24 17:27:53', '2026-08-24 16:27:53', '2026-08-24 16:27:53'),
(196, 348, 371, 'post_like', 31, NULL, '2026-08-25 10:00:53', '2026-08-25 09:00:53', '2026-08-25 09:00:53'),
(197, 348, 362, 'post_like', 31, NULL, '2026-08-24 02:33:53', '2026-08-24 01:33:53', '2026-08-24 01:33:53'),
(198, 348, 355, 'post_like', 31, NULL, '2026-08-25 11:20:53', '2026-08-25 10:20:53', '2026-08-25 10:20:53'),
(199, 348, 364, 'post_like', 31, NULL, '2026-08-24 01:52:53', '2026-08-24 00:52:53', '2026-08-24 00:52:53'),
(200, 348, 357, 'post_like', 31, NULL, '2026-08-24 10:02:53', '2026-08-24 09:02:53', '2026-08-24 09:02:53'),
(201, 348, 352, 'post_like', 31, NULL, '2026-08-23 22:35:53', '2026-08-23 21:35:53', '2026-08-23 21:35:53'),
(202, 348, 359, 'post_like', 31, NULL, '2026-08-25 10:46:53', '2026-08-25 09:46:53', '2026-08-25 09:46:53'),
(203, 348, 354, 'post_like', 31, NULL, '2026-08-24 00:40:53', '2026-08-23 23:40:53', '2026-08-23 23:40:53'),
(204, 348, 370, 'post_like', 31, NULL, '2026-08-25 04:19:53', '2026-08-25 03:19:53', '2026-08-25 03:19:53'),
(205, 348, 360, 'post_like', 31, NULL, '2026-08-25 09:19:53', '2026-08-25 08:19:53', '2026-08-25 08:19:53'),
(206, 348, 356, 'post_like', 31, NULL, '2026-08-24 14:45:53', '2026-08-24 13:45:53', '2026-08-24 13:45:53'),
(207, 348, 367, 'post_like', 31, NULL, '2026-08-25 18:03:53', '2026-08-25 17:03:53', '2026-08-25 17:03:53'),
(208, 348, 350, 'post_like', 31, NULL, '2026-08-25 14:26:53', '2026-08-25 13:26:53', '2026-08-25 13:26:53'),
(209, 348, 361, 'post_like', 31, NULL, '2026-08-25 11:21:53', '2026-08-25 10:21:53', '2026-08-25 10:21:53'),
(210, 348, 368, 'post_like', 31, NULL, '2026-08-24 15:00:53', '2026-08-24 14:00:53', '2026-08-24 14:00:53'),
(211, 369, 347, 'post_like', 34, NULL, '2026-09-15 03:50:00', '2026-09-15 02:50:00', '2026-09-15 02:50:00'),
(212, 369, 353, 'post_like', 34, NULL, '2026-09-15 15:15:00', '2026-09-15 14:15:00', '2026-09-15 14:15:00'),
(213, 369, 371, 'post_like', 34, NULL, '2026-09-16 15:34:00', '2026-09-16 14:34:00', '2026-09-16 14:34:00'),
(214, 369, 368, 'post_like', 34, NULL, '2026-09-14 22:09:00', '2026-09-14 21:09:00', '2026-09-14 21:09:00'),
(215, 369, 373, 'post_like', 34, NULL, '2026-09-15 05:52:00', '2026-09-15 04:52:00', '2026-09-15 04:52:00'),
(216, 346, 370, 'post_like', 35, NULL, '2026-09-12 09:54:00', '2026-09-12 08:54:00', '2026-09-12 08:54:00'),
(217, 353, 374, 'post_like', 36, NULL, '2026-09-02 08:16:04', '2026-09-02 07:16:04', '2026-09-02 07:16:04'),
(218, 353, 363, 'post_like', 36, NULL, '2026-09-02 16:23:04', '2026-09-02 15:23:04', '2026-09-02 15:23:04'),
(219, 353, 360, 'post_like', 36, NULL, '2026-09-02 03:47:04', '2026-09-02 02:47:04', '2026-09-02 02:47:04'),
(220, 353, 347, 'post_like', 36, NULL, '2026-09-03 13:47:04', '2026-09-03 12:47:04', '2026-09-03 12:47:04'),
(221, 353, 350, 'post_like', 36, NULL, '2026-09-03 10:09:04', '2026-09-03 09:09:04', '2026-09-03 09:09:04'),
(222, 353, 369, 'post_like', 36, NULL, '2026-09-02 08:08:04', '2026-09-02 07:08:04', '2026-09-02 07:08:04'),
(223, 353, 352, 'post_like', 36, NULL, '2026-09-03 15:43:04', '2026-09-03 14:43:04', '2026-09-03 14:43:04'),
(224, 353, 373, 'post_like', 36, NULL, '2026-09-02 17:31:04', '2026-09-02 16:31:04', '2026-09-02 16:31:04'),
(225, 353, 351, 'post_like', 36, NULL, '2026-09-03 08:28:04', '2026-09-03 07:28:04', '2026-09-03 07:28:04'),
(226, 353, 368, 'post_like', 36, NULL, '2026-09-02 03:44:04', '2026-09-02 02:44:04', '2026-09-02 02:44:04'),
(227, 353, 364, 'post_like', 36, NULL, '2026-09-02 07:58:04', '2026-09-02 06:58:04', '2026-09-02 06:58:04'),
(228, 353, 365, 'post_like', 36, NULL, '2026-09-03 16:13:04', '2026-09-03 15:13:04', '2026-09-03 15:13:04'),
(229, 360, 355, 'post_like', 37, NULL, NULL, '2026-10-05 22:15:04', '2026-10-05 22:15:04'),
(230, 360, 345, 'post_like', 37, NULL, NULL, '2026-10-05 23:00:04', '2026-10-05 23:00:04'),
(231, 360, 349, 'post_like', 37, NULL, NULL, '2026-10-05 18:42:04', '2026-10-05 18:42:04'),
(232, 360, 353, 'post_like', 37, NULL, NULL, '2026-10-05 08:35:04', '2026-10-05 08:35:04'),
(233, 360, 365, 'post_like', 37, NULL, NULL, '2026-10-06 00:05:04', '2026-10-06 00:05:04'),
(234, 360, 364, 'post_like', 37, NULL, NULL, '2026-10-06 04:00:04', '2026-10-06 04:00:04'),
(235, 360, 356, 'post_like', 37, NULL, NULL, '2026-10-05 08:17:04', '2026-10-05 08:17:04'),
(236, 360, 373, 'post_like', 37, NULL, NULL, '2026-10-06 12:11:04', '2026-10-06 12:11:04'),
(237, 367, 359, 'post_like', 38, NULL, NULL, '2026-10-06 07:24:07', '2026-10-06 07:24:07'),
(238, 367, 373, 'post_like', 38, NULL, NULL, '2026-10-07 01:56:31', '2026-10-07 01:56:31'),
(239, 374, 357, 'post_like', 39, NULL, '2026-09-13 09:58:07', '2026-09-13 08:58:07', '2026-09-13 08:58:07'),
(240, 374, 361, 'post_like', 39, NULL, '2026-09-13 03:16:07', '2026-09-13 02:16:07', '2026-09-13 02:16:07'),
(241, 374, 365, 'post_like', 39, NULL, '2026-09-12 09:12:07', '2026-09-12 08:12:07', '2026-09-12 08:12:07'),
(242, 351, 367, 'post_like', 40, NULL, '2026-10-01 16:38:11', '2026-10-01 15:38:11', '2026-10-01 15:38:11'),
(243, 351, 346, 'post_like', 40, NULL, '2026-10-01 08:26:11', '2026-10-01 07:26:11', '2026-10-01 07:26:11'),
(244, 351, 355, 'post_like', 40, NULL, '2026-10-01 19:54:11', '2026-10-01 18:54:11', '2026-10-01 18:54:11'),
(245, 351, 369, 'post_like', 40, NULL, '2026-09-30 18:02:11', '2026-09-30 17:02:11', '2026-09-30 17:02:11'),
(246, 351, 347, 'post_like', 40, NULL, '2026-09-30 15:16:11', '2026-09-30 14:16:11', '2026-09-30 14:16:11'),
(247, 351, 356, 'post_like', 40, NULL, '2026-10-01 13:28:11', '2026-10-01 12:28:11', '2026-10-01 12:28:11'),
(248, 351, 353, 'post_like', 40, NULL, '2026-10-01 08:10:11', '2026-10-01 07:10:11', '2026-10-01 07:10:11'),
(249, 356, 357, 'post_like', 41, NULL, '2026-09-16 04:29:15', '2026-09-16 03:29:15', '2026-09-16 03:29:15'),
(250, 348, 353, 'post_like', 43, NULL, '2026-10-02 12:32:19', '2026-10-02 11:32:19', '2026-10-02 11:32:19'),
(251, 348, 371, 'post_like', 43, NULL, '2026-10-03 06:38:19', '2026-10-03 05:38:19', '2026-10-03 05:38:19'),
(252, 348, 370, 'post_like', 43, NULL, '2026-10-02 02:53:19', '2026-10-02 01:53:19', '2026-10-02 01:53:19'),
(253, 348, 367, 'post_like', 43, NULL, '2026-10-02 02:34:19', '2026-10-02 01:34:19', '2026-10-02 01:34:19'),
(254, 348, 363, 'post_like', 43, NULL, '2026-10-02 19:32:19', '2026-10-02 18:32:19', '2026-10-02 18:32:19'),
(255, 348, 369, 'post_like', 43, NULL, '2026-10-02 21:07:19', '2026-10-02 20:07:19', '2026-10-02 20:07:19'),
(256, 348, 373, 'post_like', 43, NULL, '2026-10-03 09:30:19', '2026-10-03 08:30:19', '2026-10-03 08:30:19'),
(257, 348, 356, 'post_like', 43, NULL, '2026-10-02 04:42:19', '2026-10-02 03:42:19', '2026-10-02 03:42:19'),
(258, 348, 352, 'post_like', 43, NULL, '2026-10-03 00:27:19', '2026-10-02 23:27:19', '2026-10-02 23:27:19'),
(259, 348, 359, 'post_like', 43, NULL, '2026-10-03 22:23:19', '2026-10-03 21:23:19', '2026-10-03 21:23:19'),
(260, 348, 345, 'post_like', 43, NULL, '2026-10-03 18:00:19', '2026-10-03 17:00:19', '2026-10-03 17:00:19'),
(261, 348, 347, 'post_like', 43, NULL, '2026-10-03 15:31:19', '2026-10-03 14:31:19', '2026-10-03 14:31:19'),
(262, 348, 361, 'post_like', 43, NULL, '2026-10-02 19:29:19', '2026-10-02 18:29:19', '2026-10-02 18:29:19'),
(263, 348, 366, 'post_like', 43, NULL, '2026-10-03 00:12:19', '2026-10-02 23:12:19', '2026-10-02 23:12:19'),
(264, 348, 368, 'post_like', 43, NULL, '2026-10-03 03:03:19', '2026-10-03 02:03:19', '2026-10-03 02:03:19'),
(265, 348, 360, 'post_like', 43, NULL, '2026-10-03 12:25:19', '2026-10-03 11:25:19', '2026-10-03 11:25:19'),
(266, 348, 355, 'post_like', 43, NULL, '2026-10-03 19:08:19', '2026-10-03 18:08:19', '2026-10-03 18:08:19'),
(267, 348, 349, 'post_like', 43, NULL, '2026-10-02 05:39:19', '2026-10-02 04:39:19', '2026-10-02 04:39:19'),
(268, 348, 358, 'post_like', 43, NULL, '2026-10-03 16:44:19', '2026-10-03 15:44:19', '2026-10-03 15:44:19'),
(269, 348, 362, 'post_like', 43, NULL, '2026-10-03 05:20:19', '2026-10-03 04:20:19', '2026-10-03 04:20:19'),
(270, 348, 350, 'post_like', 43, NULL, '2026-10-03 10:07:19', '2026-10-03 09:07:19', '2026-10-03 09:07:19'),
(271, 348, 364, 'post_like', 43, NULL, '2026-10-02 10:07:19', '2026-10-02 09:07:19', '2026-10-02 09:07:19'),
(272, 348, 346, 'post_like', 43, NULL, '2026-10-03 11:28:19', '2026-10-03 10:28:19', '2026-10-03 10:28:19'),
(273, 348, 365, 'post_like', 43, NULL, '2026-10-02 22:59:19', '2026-10-02 21:59:19', '2026-10-02 21:59:19'),
(274, 348, 374, 'post_like', 43, NULL, '2026-10-02 04:18:19', '2026-10-02 03:18:19', '2026-10-02 03:18:19'),
(275, 359, 345, 'post_like', 44, NULL, '2026-09-06 14:16:24', '2026-09-06 13:16:24', '2026-09-06 13:16:24'),
(276, 359, 351, 'post_like', 44, NULL, '2026-09-07 07:40:24', '2026-09-07 06:40:24', '2026-09-07 06:40:24'),
(277, 359, 363, 'post_like', 44, NULL, '2026-09-07 21:18:24', '2026-09-07 20:18:24', '2026-09-07 20:18:24'),
(278, 359, 370, 'post_like', 44, NULL, '2026-09-07 18:53:24', '2026-09-07 17:53:24', '2026-09-07 17:53:24'),
(279, 359, 367, 'post_like', 44, NULL, '2026-09-07 02:18:24', '2026-09-07 01:18:24', '2026-09-07 01:18:24'),
(280, 359, 356, 'post_like', 44, NULL, '2026-09-07 07:19:24', '2026-09-07 06:19:24', '2026-09-07 06:19:24'),
(281, 359, 373, 'post_like', 44, NULL, '2026-09-07 11:22:24', '2026-09-07 10:22:24', '2026-09-07 10:22:24'),
(282, 359, 350, 'post_like', 44, NULL, '2026-09-06 21:15:24', '2026-09-06 20:15:24', '2026-09-06 20:15:24'),
(283, 359, 358, 'post_like', 44, NULL, '2026-09-07 19:29:24', '2026-09-07 18:29:24', '2026-09-07 18:29:24'),
(284, 359, 355, 'post_like', 44, NULL, '2026-09-06 18:33:24', '2026-09-06 17:33:24', '2026-09-06 17:33:24'),
(285, 359, 347, 'post_like', 44, NULL, '2026-09-07 23:10:24', '2026-09-07 22:10:24', '2026-09-07 22:10:24'),
(286, 359, 364, 'post_like', 44, NULL, '2026-09-07 15:17:24', '2026-09-07 14:17:24', '2026-09-07 14:17:24'),
(287, 359, 371, 'post_like', 44, NULL, '2026-09-07 18:29:24', '2026-09-07 17:29:24', '2026-09-07 17:29:24'),
(288, 359, 349, 'post_like', 44, NULL, '2026-09-08 01:11:24', '2026-09-08 00:11:24', '2026-09-08 00:11:24'),
(289, 359, 366, 'post_like', 44, NULL, '2026-09-07 14:04:24', '2026-09-07 13:04:24', '2026-09-07 13:04:24'),
(290, 359, 362, 'post_like', 44, NULL, '2026-09-06 18:51:24', '2026-09-06 17:51:24', '2026-09-06 17:51:24'),
(291, 359, 361, 'post_like', 44, NULL, '2026-09-07 13:47:24', '2026-09-07 12:47:24', '2026-09-07 12:47:24'),
(292, 359, 354, 'post_like', 44, NULL, '2026-09-07 17:35:24', '2026-09-07 16:35:24', '2026-09-07 16:35:24'),
(293, 359, 372, 'post_like', 44, NULL, '2026-09-06 17:58:24', '2026-09-06 16:58:24', '2026-09-06 16:58:24'),
(294, 359, 352, 'post_like', 44, NULL, '2026-09-06 22:45:24', '2026-09-06 21:45:24', '2026-09-06 21:45:24'),
(295, 359, 353, 'post_like', 44, NULL, '2026-09-07 23:03:24', '2026-09-07 22:03:24', '2026-09-07 22:03:24'),
(296, 359, 360, 'post_like', 44, NULL, '2026-09-08 03:09:24', '2026-09-08 02:09:24', '2026-09-08 02:09:24'),
(297, 359, 374, 'post_like', 44, NULL, '2026-09-07 08:44:24', '2026-09-07 07:44:24', '2026-09-07 07:44:24'),
(298, 359, 369, 'post_like', 44, NULL, '2026-09-06 18:33:24', '2026-09-06 17:33:24', '2026-09-06 17:33:24'),
(299, 359, 346, 'post_like', 44, NULL, '2026-09-07 14:30:24', '2026-09-07 13:30:24', '2026-09-07 13:30:24'),
(300, 370, 356, 'post_like', 45, NULL, '2026-09-21 17:16:27', '2026-09-21 16:16:27', '2026-09-21 16:16:27'),
(301, 370, 345, 'post_like', 45, NULL, '2026-09-21 01:07:27', '2026-09-21 00:07:27', '2026-09-21 00:07:27'),
(302, 370, 346, 'post_like', 45, NULL, '2026-09-21 07:16:27', '2026-09-21 06:16:27', '2026-09-21 06:16:27'),
(303, 370, 373, 'post_like', 45, NULL, '2026-09-22 07:17:27', '2026-09-22 06:17:27', '2026-09-22 06:17:27'),
(304, 370, 349, 'post_like', 45, NULL, '2026-09-20 21:42:27', '2026-09-20 20:42:27', '2026-09-20 20:42:27'),
(305, 370, 362, 'post_like', 45, NULL, '2026-09-22 04:35:27', '2026-09-22 03:35:27', '2026-09-22 03:35:27'),
(306, 351, 353, 'post_like', 46, NULL, '2026-09-14 19:19:30', '2026-09-14 18:19:30', '2026-09-14 18:19:30'),
(307, 351, 370, 'post_like', 46, NULL, '2026-09-14 14:37:30', '2026-09-14 13:37:30', '2026-09-14 13:37:30'),
(308, 351, 373, 'post_like', 46, NULL, '2026-09-14 15:52:30', '2026-09-14 14:52:30', '2026-09-14 14:52:30'),
(309, 351, 365, 'post_like', 46, NULL, '2026-09-15 21:45:30', '2026-09-15 20:45:30', '2026-09-15 20:45:30'),
(310, 351, 363, 'post_like', 46, NULL, '2026-09-15 19:51:30', '2026-09-15 18:51:30', '2026-09-15 18:51:30'),
(311, 351, 368, 'post_like', 46, NULL, '2026-09-15 01:25:30', '2026-09-15 00:25:30', '2026-09-15 00:25:30'),
(312, 314, 345, 'post_like', 47, NULL, '2026-10-04 02:16:31', '2026-10-04 01:16:31', '2026-10-04 01:16:31'),
(313, 314, 370, 'post_like', 47, NULL, '2026-10-04 19:32:31', '2026-10-04 18:32:31', '2026-10-04 18:32:31'),
(314, 314, 359, 'post_like', 47, NULL, '2026-10-03 21:52:31', '2026-10-03 20:52:31', '2026-10-03 20:52:31'),
(315, 314, 346, 'post_like', 47, NULL, '2026-10-05 00:32:31', '2026-10-04 23:32:31', '2026-10-04 23:32:31'),
(316, 314, 347, 'post_like', 47, NULL, '2026-10-04 06:33:31', '2026-10-04 05:33:31', '2026-10-04 05:33:31'),
(317, 314, 355, 'post_like', 47, NULL, '2026-10-04 23:28:31', '2026-10-04 22:28:31', '2026-10-04 22:28:31'),
(318, 314, 359, 'post_like', 48, NULL, NULL, '2026-10-05 11:01:31', '2026-10-05 11:01:31'),
(319, 314, 351, 'post_like', 48, NULL, NULL, '2026-10-05 14:43:31', '2026-10-05 14:43:31'),
(320, 314, 372, 'post_like', 48, NULL, NULL, '2026-10-05 04:11:31', '2026-10-05 04:11:31'),
(321, 314, 357, 'post_like', 48, NULL, NULL, '2026-10-05 05:21:31', '2026-10-05 05:21:31'),
(322, 314, 365, 'post_like', 48, NULL, NULL, '2026-10-06 02:42:31', '2026-10-06 02:42:31'),
(323, 314, 363, 'post_like', 48, NULL, NULL, '2026-10-05 04:09:31', '2026-10-05 04:09:31'),
(324, 314, 356, 'post_like', 48, NULL, NULL, '2026-10-06 01:17:31', '2026-10-06 01:17:31'),
(325, 314, 345, 'post_like', 48, NULL, NULL, '2026-10-05 22:55:31', '2026-10-05 22:55:31'),
(326, 314, 353, 'post_like', 48, NULL, NULL, '2026-10-06 00:15:31', '2026-10-06 00:15:31'),
(327, 314, 346, 'post_like', 48, NULL, NULL, '2026-10-05 08:07:31', '2026-10-05 08:07:31'),
(328, 314, 369, 'post_like', 49, NULL, NULL, '2026-10-06 03:29:31', '2026-10-06 03:29:31'),
(329, 314, 350, 'post_like', 49, NULL, NULL, '2026-10-06 13:56:31', '2026-10-06 13:56:31'),
(330, 314, 368, 'post_like', 49, NULL, NULL, '2026-10-06 11:47:31', '2026-10-06 11:47:31'),
(331, 314, 354, 'post_like', 49, NULL, NULL, '2026-10-06 18:19:31', '2026-10-06 18:19:31'),
(332, 314, 348, 'post_like', 49, NULL, NULL, '2026-10-07 01:56:31', '2026-10-07 01:56:31'),
(333, 314, 374, 'post_like', 49, NULL, NULL, '2026-10-07 01:56:31', '2026-10-07 01:56:31'),
(334, 314, 364, 'post_like', 49, NULL, NULL, '2026-10-07 01:09:31', '2026-10-07 01:09:31'),
(335, 314, 349, 'post_like', 49, NULL, NULL, '2026-10-06 11:31:31', '2026-10-06 11:31:31'),
(336, 314, 373, 'post_like', 49, NULL, NULL, '2026-10-06 21:40:31', '2026-10-06 21:40:31'),
(337, 314, 372, 'post_like', 49, NULL, NULL, '2026-10-06 16:17:31', '2026-10-06 16:17:31'),
(338, 314, 345, 'post_like', 49, NULL, NULL, '2026-10-06 08:20:31', '2026-10-06 08:20:31'),
(339, 314, 371, 'post_like', 49, NULL, NULL, '2026-10-06 04:16:31', '2026-10-06 04:16:31'),
(340, 314, NULL, 'achievement', NULL, 21, NULL, '2026-10-06 23:56:39', '2026-10-06 23:56:39'),
(341, 314, NULL, 'achievement', NULL, 63, NULL, '2026-10-06 03:56:39', '2026-10-06 03:56:39'),
(342, 314, NULL, 'achievement', NULL, 86, NULL, '2026-10-03 17:56:39', '2026-10-03 17:56:39'),
(343, 314, NULL, 'achievement', NULL, 81, NULL, '2026-10-07 02:17:02', '2026-10-07 02:17:02'),
(344, 314, NULL, 'achievement', NULL, 8, NULL, '2026-10-10 04:29:42', '2026-10-10 04:29:42'),
(345, 314, NULL, 'achievement', NULL, 68, NULL, '2026-10-10 04:30:43', '2026-10-10 04:30:43'),
(346, 314, NULL, 'achievement', NULL, 68, NULL, '2026-10-10 04:31:26', '2026-10-10 04:31:26');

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
(17, 345, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(18, 345, 14, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(19, 345, 17, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(20, 346, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(21, 346, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(22, 346, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(23, 346, 18, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(24, 347, 10, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(25, 347, 17, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(26, 348, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(27, 348, 13, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(28, 348, 17, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(29, 348, 18, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(30, 349, 8, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(31, 349, 13, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(32, 349, 14, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(33, 350, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(34, 350, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(35, 350, 8, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(36, 351, 10, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(37, 351, 15, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(38, 352, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(39, 352, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(40, 352, 22, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(41, 353, 10, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(42, 353, 13, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(43, 353, 15, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(44, 354, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(45, 354, 14, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(46, 354, 17, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(47, 355, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(48, 355, 14, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(49, 356, 18, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(50, 356, 15, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(51, 357, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(52, 357, 13, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(53, 357, 22, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(54, 357, 23, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(55, 358, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(56, 358, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(57, 358, 17, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(58, 359, 18, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(59, 359, 15, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(60, 360, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(61, 360, 18, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(62, 361, 10, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(63, 361, 14, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(64, 361, 17, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(65, 361, 15, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(66, 362, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(67, 362, 17, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(68, 363, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(69, 363, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(70, 363, 4, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(71, 363, 17, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(72, 364, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(73, 364, 10, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(74, 364, 13, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(75, 364, 22, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(76, 365, 10, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(77, 365, 14, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(78, 365, 21, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(79, 366, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(80, 366, 23, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(81, 367, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(82, 367, 22, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(83, 368, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(84, 368, 14, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(85, 369, 3, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(86, 369, 21, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(87, 370, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(88, 370, 5, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(89, 371, 1, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(90, 371, 14, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(91, 371, 22, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(92, 372, 2, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(93, 372, 13, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(94, 372, 23, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(95, 373, 14, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(96, 373, 22, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(97, 374, 10, '2026-10-07 01:55:17', '2026-10-07 01:55:17'),
(98, 374, 22, '2026-10-07 01:55:17', '2026-10-07 01:55:17');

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
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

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
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=270;

--
-- AUTO_INCREMENT for table `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `match_scores`
--
ALTER TABLE `match_scores`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=50;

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
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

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
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=60;

--
-- AUTO_INCREMENT for table `post_likes`
--
ALTER TABLE `post_likes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=340;

--
-- AUTO_INCREMENT for table `questions`
--
ALTER TABLE `questions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `reports`
--
ALTER TABLE `reports`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `speed_round_scores`
--
ALTER TABLE `speed_round_scores`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `sponsored_ads`
--
ALTER TABLE `sponsored_ads`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `study_sessions`
--
ALTER TABLE `study_sessions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=536;

--
-- AUTO_INCREMENT for table `study_sets`
--
ALTER TABLE `study_sets`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=62;

--
-- AUTO_INCREMENT for table `study_set_bookmarks`
--
ALTER TABLE `study_set_bookmarks`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=62;

--
-- AUTO_INCREMENT for table `subscriptions`
--
ALTER TABLE `subscriptions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `support_reports`
--
ALTER TABLE `support_reports`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `topics`
--
ALTER TABLE `topics`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=24;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=375;

--
-- AUTO_INCREMENT for table `user_achievements`
--
ALTER TABLE `user_achievements`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=964;

--
-- AUTO_INCREMENT for table `user_devices`
--
ALTER TABLE `user_devices`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `user_notifications`
--
ALTER TABLE `user_notifications`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=347;

--
-- AUTO_INCREMENT for table `user_topic`
--
ALTER TABLE `user_topic`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=99;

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
