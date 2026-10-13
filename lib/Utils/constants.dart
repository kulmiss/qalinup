import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class Constants {
  // ------ 1. CORE APP & IDENTITY ------
  static String appName = dotenv.get('APP_NAME', fallback: 'Ilays');
  static String appNameStill = dotenv.get('APP_NAME', fallback: 'Ilays');
  static int gradeId = int.tryParse(dotenv.get('GRADE_ID', fallback: '0')) ?? 0;
  static String packageName = "";
  static String firebaseTopic = "ilays_topics";
  static String currentVersion = "1.0.0";

  // ------ 2. NETWORK & API ------
  static final String appId = dotenv.get('APP_ID', fallback: '0');
  static final String key = dotenv.get('APP_SECRET_KEY', fallback: '0000');
  static final String baseUrl = dotenv.get(
    'BASE_URL',
    fallback: 'http://localhost:8000',
  );


  static String get subjectWithPdfsApi => "$baseUrl/api/v1/subjects-with-pdfs";
  static String hiveApiCache = "api_cache";
  static String hiveAuth = "auth_box";
  static String hivePdf = 'pdf_cache';
  static String hiveFlashcards = 'flashcard_box';
  static String hivePendingSync = "pending_sync";
  static bool isCaching = true;

  // ------ 3. FEATURE TOGGLES (Remote Configurable) ------
  static bool showAd = true;
  static bool showLottie = false;
  static bool showAdvertisement = false;
  static bool showBanners = true;
  static bool showCredits = true;
  static bool unlockAllContents = false;
  static bool allowDarkMode = true;

  static bool enableFlashcard = true;
  static bool enableQuizzes = true;
  static bool enableRemoveAds = true;
  static bool enableLessons = true;
  static bool enableMoreApps = false;
  static bool enablePdfs = true;
  static bool enableDailyQuiz = true;

  // ------ 4. MAINTENANCE & UPDATES ------
  static bool forceUpdate = false;
  static bool maintenanceMode = false;
  static String maintenanceMessage = "";
  static String lottiePath = "";

  // ------ 5. STORE & BILLING ------
  static String removeAdsId = dotenv.get('REMOVE_ADS_ID', fallback: '0');
  static String playStoreLink =
      "https://play.google.com/store/apps/details?id=$packageName";
  static String appleStoreLink = "https://apps.apple.com/app/id123456789";

  // ------ 6. DESIGN & THEME ------
  static Color appAccent = Color(0xFF4255FF);
  static const Color aiColor = Color(0xFF4255FF);
  static const Color isSelected = Color(0xFF4255FF);
  static const Color premiumColor = Color(0xC3FFA807);

  // ------ 7. QUIZ & APP BEHAVIOR ------
  static bool shuffle = true;
  static Duration delay = const Duration(seconds: 1);
  static Duration delayBetweenQuestions = const Duration(seconds: 2);

  // ------ 8. GLOBAL KEYS ------
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static bool checkTrialEverytime = true;

  static String admobBanner = "ca-app-pub-4808719630246480/3746550613";
  static String admobInterstitial = "ca-app-pub-4808719630246480/5998267291";

  /// Entry stake per player, from config `pvp_entry_fee`. Held as a String
  /// because that is how it arrives in the config payload.
  static String pvpFee = '0';
  static String pvpPracticeReward = '0';

  static Color  cardDarkColor = Color(0xFF201F3E); // dark cards
  static Color  bgColor = Color(0xFF0A092D); // dark background

  static int get pvpPracticeRewardValue =>
      int.tryParse(pvpPracticeReward) ?? 0;

  /// Numeric form of [pvpFee], for arithmetic.
  static int get pvpFeeValue => int.tryParse(pvpFee) ?? 0;

  /// What the winner takes: both stakes. Under the pot model this IS the
  /// prize -- pvp_match_victory no longer exists as a config key.
  static int get pvpPot => pvpFeeValue * 2;



  static double get paymentAmount =>
      double.tryParse(dotenv.env['PAYMENT_AMOUNT'] ?? '0.99') ?? 0.99;

}
