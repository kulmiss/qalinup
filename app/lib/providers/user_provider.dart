import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';
import 'package:ilays_flutter/Utils/constants.dart';
import 'package:ilays_flutter/Utils/shared_prefs_keys.dart';
import 'package:ilays_flutter/Utils/shared_prefs_manager.dart';
import 'package:ilays_flutter/services/device_info_service.dart';
import 'package:ilays_flutter/services/ai_cards_service.dart';
import 'package:ilays_flutter/services/offline_queue.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider extends ChangeNotifier {
  static const _secureStorage = FlutterSecureStorage();

  int _id = 0;

  /// Goes up when the person changes something here or logs out, so an
  /// older answer from the server can't undo it.
  int get version => _version;
  int _version = 0;

  String _name = '';
  String _email = '';
  String _uid = '';
  String _photo = '';
  String _phone = '';
  String _description = '';
  String _status = '';

  /// False once the user has used their one name change.
  bool _canChangeName = true;

  /// Cards a day they want to study, null = no goal.
  int? _dailyGoal;

  // Subscription
  DateTime? _premiumUntil;

  // Onboarding
  bool _onboardingDone = false;
  String _level = '';
  String _goal = '';
  String _country = '';

  // Getters
  /// Database id (used for the /u/{id} profile link). 0 = unknown.
  int get id => _id;

  String get name => _name;

  String get email => _email;

  String get uid => _uid;

  String get photo => _photo;

  String get phone => _phone;

  String get description => _description;

  String get status => _status;

  bool get canChangeName => _canChangeName;

  int? get dailyGoal => _dailyGoal;

  DateTime? get premiumUntil => _premiumUntil;

  bool get onboardingDone => _onboardingDone;

  String get level => _level;

  String get goal => _goal;

  /// ISO code (SO, KE…) or 'other'. Empty if not chosen yet.
  String get country => _country;

  /// First word of the name, for greetings.
  String get firstName => _name.trim().split(' ').first;

  /// True while premium_until is in the future (also expires offline).
  bool get isPremium =>
      _premiumUntil != null && _premiumUntil!.isAfter(DateTime.now());

  /// True when a user is loaded.
  bool get isLoggedIn => _uid.isNotEmpty;

  /// Load user details from SharedPreferences into memory
  Future<void> loadUserData() async {
    await SharedPrefsManager.init();

    _id = int.tryParse(SharedPrefsManager.getString(SharedPrefsKeys.userId)) ?? 0;
    _name = SharedPrefsManager.getString(SharedPrefsKeys.userName);
    _email = SharedPrefsManager.getString(SharedPrefsKeys.userEmail);
    _uid = SharedPrefsManager.getString(SharedPrefsKeys.userUid);
    _photo = SharedPrefsManager.getString(SharedPrefsKeys.userPhoto);
    _phone = SharedPrefsManager.getString(SharedPrefsKeys.userPhone);
    _description = SharedPrefsManager.getString(
      SharedPrefsKeys.userDescription,
    );
    _status = SharedPrefsManager.getString(SharedPrefsKeys.userStatus);
    _canChangeName =
        SharedPrefsManager.getString(SharedPrefsKeys.userNameLocked) != 'true';
    _premiumUntil = DateTime.tryParse(
      SharedPrefsManager.getString(SharedPrefsKeys.userPremiumUntil),
    );
    final goal = SharedPrefsManager.getInt(SharedPrefsKeys.userDailyGoal);
    _dailyGoal = goal > 0 ? goal : null;
    _onboardingDone = SharedPrefsManager.getBool(
      SharedPrefsKeys.onboardingDone,
    );

    notifyListeners();
  }

  /// Store user data (from /user/me "data") into SharedPreferences and update state
  Future<void> setUserData(Map<String, dynamic> userData) async {
    await SharedPrefsManager.init();

    _id = int.tryParse(_clean(userData['id'])) ?? _id;
    _email = _clean(userData['email']);
    _name = _clean(userData['name']);
    _uid = _clean(userData['uid']);
    _photo = _clean(userData['photo']);
    _phone = _clean(userData['phone']);
    _description = _clean(userData['description']);
    _status = _clean(userData['status']);
    _canChangeName = userData['can_change_name'] != false;

    if (_id > 0) {
      await _dropDraftsOfOthers('$_id');
      await SharedPrefsManager.saveString(SharedPrefsKeys.userId, '$_id');
    }
    if (_email.isNotEmpty) {
      await SharedPrefsManager.saveString(SharedPrefsKeys.userEmail, _email);
    }
    if (_name.isNotEmpty) {
      await SharedPrefsManager.saveString(SharedPrefsKeys.userName, _name);
    }
    if (_uid.isNotEmpty) {
      await SharedPrefsManager.saveString(SharedPrefsKeys.userUid, _uid);
    }
    if (_photo.isNotEmpty) {
      await SharedPrefsManager.saveString(SharedPrefsKeys.userPhoto, _photo);
    }
    await SharedPrefsManager.saveString(SharedPrefsKeys.userPhone, _phone);
    await SharedPrefsManager.saveString(
      SharedPrefsKeys.userDescription,
      _description,
    );
    if (_status.isNotEmpty) {
      await SharedPrefsManager.saveString(SharedPrefsKeys.userStatus, _status);
    }
    await SharedPrefsManager.saveString(
      SharedPrefsKeys.userNameLocked,
      _canChangeName ? 'false' : 'true',
    );

    await _storeDailyGoal(int.tryParse(_clean(userData['daily_goal'])));

    // Onboarding: the server is the source of truth, so a reinstall or a
    // second phone never shows the walkthrough again.
    final onboarding = userData['onboarding'];
    if (onboarding is Map) {
      await setOnboarding(Map<String, dynamic>.from(onboarding));
    } else {
      // Server without the onboarding block yet: don't block the user.
      _onboardingDone = true;
      await SharedPrefsManager.saveBool(SharedPrefsKeys.onboardingDone, true);
    }

    final subscription = userData['subscription'];
    if (subscription is Map) {
      await setSubscription(Map<String, dynamic>.from(subscription));
    } else {
      notifyListeners();
    }
  }

  /// Update onboarding from user/me "onboarding" or the POST /onboarding response.
  Future<void> setOnboarding(Map<String, dynamic> onboarding) async {
    _onboardingDone = onboarding['done'] == true;
    _level = _clean(onboarding['level']);
    _goal = _clean(onboarding['goal']);
    _country = _clean(onboarding['country']);

    await SharedPrefsManager.saveBool(
      SharedPrefsKeys.onboardingDone,
      _onboardingDone,
    );

    notifyListeners();
  }

  /// Update premium state from a subscription object:
  /// /user/me "subscription", or the response of /subscription, /subscribe.
  Future<void> setSubscription(Map<String, dynamic> subscription) async {
    _premiumUntil = DateTime.tryParse(
      subscription['premium_until']?.toString() ?? '',
    )?.toLocal();

    await SharedPrefsManager.saveString(
      SharedPrefsKeys.userPremiumUntil,
      _premiumUntil?.toIso8601String() ?? '',
    );

    notifyListeners();
  }

  /// Save the phone once it's linked to the account (Settings or payment).
  Future<void> setPhone(String phone) async {
    _version++;
    _phone = phone;
    await SharedPrefsManager.saveString(SharedPrefsKeys.userPhone, phone);
    notifyListeners();
  }

  /// After picking a daily goal (null = no goal).
  Future<void> setDailyGoal(int? cards) async {
    _version++;
    await _storeDailyGoal(cards);
    notifyListeners();
  }

  Future<void> _storeDailyGoal(int? cards) async {
    _dailyGoal = (cards ?? 0) > 0 ? cards : null;
    await SharedPrefsManager.saveInt(
      SharedPrefsKeys.userDailyGoal,
      _dailyGoal ?? 0,
    );
  }

  /// New profile picture (DiceBear avatar URL).
  Future<void> setPhoto(String photo) async {
    _version++;
    _photo = photo;
    await SharedPrefsManager.saveString(SharedPrefsKeys.userPhoto, photo);
    notifyListeners();
  }

  /// Save the new name after the one-time change; locks further changes.
  Future<void> setName(String name) async {
    _version++;
    _name = name;
    _canChangeName = false;
    await SharedPrefsManager.saveString(SharedPrefsKeys.userName, name);
    await SharedPrefsManager.saveString(SharedPrefsKeys.userNameLocked, 'true');
    notifyListeners();
  }

  /// Logout: clears the token, the API cache and every user-scoped pref.
  /// Device settings (theme, language, cached config) are kept.
  ///
  /// [keepUnsentStudy]: the session ended by itself (not a logout). Results
  /// studied offline wait for the same person to log in again.
  Future<void> clearUserData({bool keepUnsentStudy = false}) async {
    _version++;
    if (!keepUnsentStudy) await OfflineQueue.clear();
    AiCardsService.usage.value = null;

    _id = 0;
    _name = '';
    _email = '';
    _uid = '';
    _photo = '';
    _phone = '';
    _description = '';
    _status = '';
    _canChangeName = true;
    _dailyGoal = null;
    _premiumUntil = null;
    _onboardingDone = false;
    _level = '';
    _goal = '';
    _country = '';

    // Auth token (secure storage)
    await _secureStorage.delete(key: SharedPrefsKeys.authToken);

    // Cached API responses, so the next account doesn't see this one's data
    try {
      await Hive.box(Constants.hiveApiCache).clear();
    } catch (_) {}

    // Everything about the person (includes onboardingDone)
    await SharedPrefsManager.init();
    final me = SharedPrefsManager.getString(SharedPrefsKeys.userId);
    if (me.isNotEmpty) {
      await SharedPrefsManager.saveString(SharedPrefsKeys.draftsOwner, me);
    }
    for (final key in SharedPrefsKeys.userScoped) {
      await SharedPrefsManager.remove(key);
    }

    // The next account sends its own device check-in.
    DeviceInfoService.reset();

    notifyListeners();
  }

  /// Somebody else logged in on this phone: the unfinished sets and posts
  /// of the last account are not theirs to see.
  static Future<void> _dropDraftsOfOthers(String me) async {
    final owner = SharedPrefsManager.getString(SharedPrefsKeys.draftsOwner);
    if (owner.isEmpty || owner == me) return;
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys().toList()) {
      if (key.startsWith(SharedPrefsKeys.draftPrefix)) await prefs.remove(key);
    }
    await prefs.remove(SharedPrefsKeys.draftsOwner);
  }

  /// null and "null" become ''.
  static String _clean(dynamic value) {
    final s = value?.toString() ?? '';
    return s.toLowerCase() == 'null' ? '' : s;
  }
}
