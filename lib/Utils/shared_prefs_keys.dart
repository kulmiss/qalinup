class SharedPrefsKeys {
  // Use private constructors to prevent instantiation
  SharedPrefsKeys._();

  // Premium & Purchase Keys
  static const String isPremium = 'is_premium';
  static const String isTrial = 'is_trail';
  static const String purchaseDate = 'purchase_date';
  static const String welcomeOfferShown = 'welcome_offer_shown';
  static const String claimTrialShown = 'claim_trial_shown';


  // App Config & UI Keys
  static const String themeMode = 'theme_mode';
  static const String firstTimeUser = 'is_first_time';
  static const String lastSyncDate = 'last_config_sync';

  // User Preferences
  static const String languageCode = 'language_code';
  static const String notificationsEnabled = 'notifications_enabled';

  // Collected by the onboarding walkthrough, and refreshed from the
  // `onboarding` block of `user/me` on every cold start -- so a reinstall
  // restores them instead of asking again.
  static const String gradeId = 'grade_id';
  static const String subjectId = 'subject_id';
  static const String schoolName = 'school_name';

  /// Region NAME, not an id -- `user_apps.region` is a varchar, so a name is
  /// all the server ever returns.
  ///
  /// REPLACES the old `regionId` key. That key was read with getInt() in
  /// several places while both the walkthrough and the profile fetch wrote a
  /// String to it, so whichever wrote last decided the stored type and every
  /// getInt() call site threw an uncaught zone error on the loser. Deleting
  /// the constant is deliberate: the compiler now points at each call site
  /// that has to change.
  static const String userRegion = 'user_region';

  static const String cachedConfig = "cached_config";

  /// Whether the walkthrough is complete for THIS account. Written from
  /// `onboarding.completed` in `user/me`, which reads the user_apps row -- so
  /// it is per-account, not per-device: a reinstall or a second phone must not
  /// re-run the flow, an account switch must.
  static const String onboardingDone = 'onboarding_done';

  /// ISO-8601 stamp of when onboarding was completed, from the server.
  /// Diagnostic only -- nothing branches on it. Lets "never onboarded" be told
  /// apart from "row was reset".
  static const String onboardedAt = 'onboarded_at';

  static const String newlyFromOnboarding = 'newly_from_onboarding';
  static const String unreadNotifications = 'unread_notifications';

  static const String userName = 'user_name';
  static const String userEmail = 'user_email';
  static const String userPhone = 'user_phone';
  static const String userPhoto = 'user_photo';
  static const String userUid = 'user_uid';
  static const String userId = 'user_id';
  static const String userDescription = 'user_description';
  static const String userStatus = 'user_status';
  static const String appName = 'app_name';

  // Streak Keys
  static const String currentStreak = 'current_streak';
  static const String longestStreak = 'longest_streak';
  static const String lastActivityDate = 'last_activity_date';

  // Rank & Leaderboard Keys
  static const String userTotalPoints = 'total_points';
  static const String rankXp = 'rank';
  static const String rankStreak = 'rank_streak';
  static const String rankWins = 'rank_wins';
  static const String totalActiveUsers = 'total_active_users';
  static const String topPercentage = 'top_percentage';

  // Battle Stats Keys
  static const String battleTotalPlayed = 'battle_total_played';
  static const String battlePrivateCount = 'battle_private_count';
  static const String battleWinsCount = 'battle_wins_count';
  static const String battleLossesCount = 'battle_losses_count';
  static const String battleWinRate = 'battle_win_rate';

  // Quiz Count Keys
  static const String dailyCount = 'daily_count';
  static const String regularCount = 'regular_count';

  static const String appAccent = "app_accent";
  static const String hasSeenWelcome = "has_seen_welcome";

  static const String firstTimeFlashcards = 'first_time_flashcards';

  static const String lastFlashcardSubjectId = 'last_flashcard_subject_id';
  static const String keyLastCardIndex = 'last_flashcard_card_index';

  static const String lastTrialCheck = 'last_trial_check';

  static const String authToken = "auth_token";

  static const String userCreatedAt = 'user_created_at';
  static const String userLastActiveAt = 'user_last_active_at';

  static const String daysRemaining = "days_remaining";


  /// The retired `region_id` key. Not for writing -- only so a cleanup pass
  /// can drop the value left on devices that shipped before the rename, where
  /// it holds a region name under a name that says id.
  static const String legacyRegionIdKey = 'region_id';

  /// Everything that describes a person rather than the device. Wiped on
  /// logout and on account switch -- device-scoped settings (theme, accent,
  /// language, welcome flag, cached config) deliberately stay put.
  ///
  /// CHANGED: the onboarding flags and the two profile dates were missing.
  /// [onboardingDone] surviving a wipe meant a second account on the same
  /// phone skipped the walkthrough and inherited the first account's grade,
  /// which then filtered its content; the dates meant it showed the previous
  /// user's "member since". Nothing is lost in the normal case -- the next
  /// user/me rewrites all of them, so a returning user still lands on Home.
  static const List<String> userScoped = [
    userName,
    userEmail,
    userPhone,
    userPhoto,
    userId,
    userUid,
    userDescription,
    userStatus,
    userCreatedAt,
    userLastActiveAt,
    currentStreak,
    longestStreak,
    lastActivityDate,
    userTotalPoints,
    rankXp,
    rankStreak,
    rankWins,
    totalActiveUsers,
    topPercentage,
    battleTotalPlayed,
    battlePrivateCount,
    battleWinsCount,
    battleLossesCount,
    battleWinRate,
    dailyCount,
    regularCount,
    unreadNotifications,
    isPremium,
    isTrial,
    daysRemaining,
    purchaseDate,
    lastTrialCheck,
    lastFlashcardSubjectId,
    keyLastCardIndex,
    firstTimeFlashcards,
    onboardingDone,
    onboardedAt,
    newlyFromOnboarding,
    gradeId,
    subjectId,
    userRegion,
    schoolName,
    legacyRegionIdKey,
  ];
}