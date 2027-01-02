class SharedPrefsKeys {
  // Prevent instantiation.
  SharedPrefsKeys._();

  // ===================================================================
  // User profile
  // ===================================================================
  static const String userId = 'user_id';
  static const String userUid = 'user_uid';
  static const String userName = 'user_name';
  static const String userEmail = 'user_email';
  static const String userPhone = 'user_phone';
  static const String userPhoto = 'user_photo';
  static const String userDescription = 'user_description';
  static const String userStatus = 'user_status';
  static const String userCreatedAt = 'user_created_at';
  static const String userLastActiveAt = 'user_last_active_at';
  static const String userNameLocked = 'user_name_locked';

  // ===================================================================
  // Auth
  // ===================================================================
  static const String authToken = 'auth_token';

  /// A study round that is still open (see OfflineQueue.keepRound).
  static const String openRound = 'open_study_round';

  // ===================================================================
  // Premium & purchases
  // ===================================================================
  /// ISO-8601 end of premium, from `user/me` → subscription.premium_until.
  static const String userPremiumUntil = 'user_premium_until';

  static const String isPremium = 'is_premium';
  static const String isTrial = 'is_trail';
  static const String purchaseDate = 'purchase_date';
  static const String daysRemaining = 'days_remaining';
  static const String lastTrialCheck = 'last_trial_check';
  static const String welcomeOfferShown = 'welcome_offer_shown';
  static const String claimTrialShown = 'claim_trial_shown';

  // ===================================================================
  // Onboarding
  // Collected by the walkthrough and refreshed from the `onboarding`
  // block of `user/me` on every cold start, so a reinstall restores them.
  // ===================================================================

  /// Walkthrough done for THIS account (per-account, not per-device).
  static const String onboardingDone = 'onboarding_done';

  /// When onboarding was completed, from the server. Diagnostic only.
  static const String onboardedAt = 'onboarded_at';

  static const String newlyFromOnboarding = 'newly_from_onboarding';
  static const String gradeId = 'grade_id';
  static const String subjectId = 'subject_id';
  static const String schoolName = 'school_name';

  /// Region NAME, not an id (`user_apps.region` is a varchar).
  /// Replaces the old `regionId` key, which caused getInt/getString
  /// type clashes.
  static const String userRegion = 'user_region';

  /// Retired `region_id` key. Not for writing: only so cleanup can
  /// remove the value left on older installs.
  static const String legacyRegionIdKey = 'region_id';

  // ===================================================================
  // Notifications
  // ===================================================================
  static const String unreadNotifications = 'unread_notifications';
  static const String notificationsEnabled = 'notifications_enabled';

  // ===================================================================
  // Streaks
  // ===================================================================
  static const String currentStreak = 'current_streak';
  static const String longestStreak = 'longest_streak';
  static const String lastActivityDate = 'last_activity_date';

  // ===================================================================
  // Rank & leaderboard
  // ===================================================================
  static const String userTotalPoints = 'total_points';
  static const String rankXp = 'rank';
  static const String rankStreak = 'rank_streak';
  static const String rankWins = 'rank_wins';
  static const String totalActiveUsers = 'total_active_users';
  static const String topPercentage = 'top_percentage';

  // ===================================================================
  // Battle stats
  // ===================================================================
  static const String battleTotalPlayed = 'battle_total_played';
  static const String battlePrivateCount = 'battle_private_count';
  static const String battleWinsCount = 'battle_wins_count';
  static const String battleLossesCount = 'battle_losses_count';
  static const String battleWinRate = 'battle_win_rate';

  // ===================================================================
  // Quiz counts
  // ===================================================================
  static const String dailyCount = 'daily_count';
  static const String regularCount = 'regular_count';

  // ===================================================================
  // Flashcards
  // ===================================================================
  static const String firstTimeFlashcards = 'first_time_flashcards';
  static const String lastFlashcardSubjectId = 'last_flashcard_subject_id';
  static const String keyLastCardIndex = 'last_flashcard_card_index';

  /// Cards a day (0 = no goal).
  static const String userDailyGoal = 'user_daily_goal';

  /// Study results waiting to be sent (OfflineQueue). Each one knows whose
  /// it is; cleared on logout, kept when only the session expired.
  static const String offlineQueue = 'offline_queue';

  /// Unfinished sets and posts: draft_new_set, draft_set_12, draft_new_post…
  static const String draftPrefix = 'draft_';

  /// Who wrote the drafts on this phone, saved when they log out. They stay
  /// for that person and are removed when somebody else logs in.
  static const String draftsOwner = 'drafts_owner';

  // ===================================================================
  // App config & UI (device-scoped: survive logout)
  // ===================================================================
  static const String appName = 'app_name';
  static const String appAccent = 'app_accent';
  static const String themeMode = 'theme_mode';
  static const String languageCode = 'language_code';
  static const String firstTimeUser = 'is_first_time';
  static const String hasSeenWelcome = 'has_seen_welcome';
  static const String cachedConfig = 'cached_config';
  static const String lastSyncDate = 'last_config_sync';

  /// Random id for this install, so the server can tell phones apart.
  /// Never wiped on logout.
  static const String deviceUid = 'device_uid';

  // ===================================================================
  // Wiped on logout / account switch
  // Everything about a person, not the device. Device settings (theme,
  // accent, language, welcome flag, cached config, device uid) stay.
  // The next `user/me` rewrites these, so a returning user loses nothing.
  // ===================================================================
  static const List<String> userScoped = [
    // Profile
    userId,
    userUid,
    userName,
    userEmail,
    userPhone,
    userPhoto,
    userDescription,
    userStatus,
    userCreatedAt,
    userLastActiveAt,
    userNameLocked,

    // Premium
    userPremiumUntil,
    isPremium,
    isTrial,
    purchaseDate,
    daysRemaining,
    lastTrialCheck,

    // Onboarding
    onboardingDone,
    onboardedAt,
    newlyFromOnboarding,
    gradeId,
    subjectId,
    schoolName,
    userRegion,
    legacyRegionIdKey,

    // Activity
    userDailyGoal,
    unreadNotifications,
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

    // Flashcards
    firstTimeFlashcards,
    lastFlashcardSubjectId,
    keyLastCardIndex,
  ];
}
