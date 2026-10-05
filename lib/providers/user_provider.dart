import 'package:flutter/foundation.dart';
import 'package:ilays_flutter/Utils/shared_prefs_keys.dart';
import 'package:ilays_flutter/Utils/shared_prefs_manager.dart';

class UserProvider extends ChangeNotifier {
  String _name = '';
  String _email = '';
  String _uid = '';
  String _photo = '';
  String _phone = '';
  String _description = '';
  String _status = '';

  /// False once the user has used their one name change.
  bool _canChangeName = true;

  // Subscription
  DateTime? _premiumUntil;
  bool _trialAvailable = false;

  // Getters
  String get name => _name;

  String get email => _email;

  String get uid => _uid;

  String get photo => _photo;

  String get phone => _phone;

  String get description => _description;

  String get status => _status;

  bool get canChangeName => _canChangeName;

  DateTime? get premiumUntil => _premiumUntil;

  bool get trialAvailable => _trialAvailable;

  /// True while premium_until is in the future (also expires offline).
  bool get isPremium =>
      _premiumUntil != null && _premiumUntil!.isAfter(DateTime.now());

  /// Load user details from SharedPreferences into memory
  Future<void> loadUserData() async {
    await SharedPrefsManager.init();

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

    notifyListeners();
  }

  /// Store user data (from /user/me "data") into SharedPreferences and update state
  Future<void> setUserData(Map<String, dynamic> userData) async {
    await SharedPrefsManager.init();

    _email = _clean(userData['email']);
    _name = _clean(userData['name']);
    _uid = _clean(userData['uid']);
    _photo = _clean(userData['photo']);
    _phone = _clean(userData['phone']);
    _description = _clean(userData['description']);
    _status = _clean(userData['status']);
    _canChangeName = userData['can_change_name'] != false;

    // Persist to local storage
    if (_email.isNotEmpty)
      await SharedPrefsManager.saveString(SharedPrefsKeys.userEmail, _email);
    if (_name.isNotEmpty)
      await SharedPrefsManager.saveString(SharedPrefsKeys.userName, _name);
    if (_uid.isNotEmpty)
      await SharedPrefsManager.saveString(SharedPrefsKeys.userUid, _uid);
    if (_photo.isNotEmpty)
      await SharedPrefsManager.saveString(SharedPrefsKeys.userPhoto, _photo);
    await SharedPrefsManager.saveString(SharedPrefsKeys.userPhone, _phone);
    await SharedPrefsManager.saveString(
      SharedPrefsKeys.userDescription,
      _description,
    );
    if (_status.isNotEmpty)
      await SharedPrefsManager.saveString(SharedPrefsKeys.userStatus, _status);
    await SharedPrefsManager.saveString(
      SharedPrefsKeys.userNameLocked,
      _canChangeName ? 'false' : 'true',
    );

    final subscription = userData['subscription'];
    if (subscription is Map) {
      await setSubscription(Map<String, dynamic>.from(subscription));
    } else {
      notifyListeners();
    }
  }

  /// Update premium state from a subscription object:
  /// /user/me "subscription", or the response of /subscription, /subscribe.
  Future<void> setSubscription(Map<String, dynamic> subscription) async {
    _premiumUntil = DateTime.tryParse(
      subscription['premium_until']?.toString() ?? '',
    )?.toLocal();
    _trialAvailable = subscription['trial_available'] == true;

    await SharedPrefsManager.saveString(
      SharedPrefsKeys.userPremiumUntil,
      _premiumUntil?.toIso8601String() ?? '',
    );

    notifyListeners();
  }

  /// Save the phone once it's linked to the account (Settings or payment).
  Future<void> setPhone(String phone) async {
    _phone = phone;
    await SharedPrefsManager.saveString(SharedPrefsKeys.userPhone, phone);
    notifyListeners();
  }

  /// Save the new name after the one-time change; locks further changes.
  Future<void> setName(String name) async {
    _name = name;
    _canChangeName = false;
    await SharedPrefsManager.saveString(SharedPrefsKeys.userName, name);
    await SharedPrefsManager.saveString(SharedPrefsKeys.userNameLocked, 'true');
    notifyListeners();
  }

  /// Clear user state on logout
  Future<void> clearUserData() async {
    _name = '';
    _email = '';
    _uid = '';
    _photo = '';
    _phone = '';
    _description = '';
    _status = '';
    _canChangeName = true;
    _premiumUntil = null;
    _trialAvailable = false;

    await SharedPrefsManager.remove(SharedPrefsKeys.userName);
    await SharedPrefsManager.remove(SharedPrefsKeys.userEmail);
    await SharedPrefsManager.remove(SharedPrefsKeys.userUid);
    await SharedPrefsManager.remove(SharedPrefsKeys.userPhoto);
    await SharedPrefsManager.remove(SharedPrefsKeys.userPhone);
    await SharedPrefsManager.remove(SharedPrefsKeys.userDescription);
    await SharedPrefsManager.remove(SharedPrefsKeys.userStatus);
    await SharedPrefsManager.remove(SharedPrefsKeys.userNameLocked);
    await SharedPrefsManager.remove(SharedPrefsKeys.userPremiumUntil);

    notifyListeners();
  }

  /// null and "null" become ''.
  static String _clean(dynamic value) {
    final s = value?.toString() ?? '';
    return s.toLowerCase() == 'null' ? '' : s;
  }
}
