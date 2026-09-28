import 'package:flutter/foundation.dart';
import 'package:ilays_flutter/Utils/shared_prefs_keys.dart';
import 'package:ilays_flutter/Utils/shared_prefs_manager.dart';

class UserProvider extends ChangeNotifier {
  String _name = '';
  String _email = '';
  String _uid = '';
  String _photo = '';
  String _description = '';
  String _status = '';

  // Getters
  String get name => _name;
  String get email => _email;
  String get uid => _uid;
  String get photo => _photo;
  String get description => _description;
  String get status => _status;

  /// Load user details from SharedPreferences into memory
  Future<void> loadUserData() async {
    await SharedPrefsManager.init();

    _name = SharedPrefsManager.getString(SharedPrefsKeys.userName);
    _email = SharedPrefsManager.getString(SharedPrefsKeys.userEmail);
    _uid = SharedPrefsManager.getString(SharedPrefsKeys.userUid);
    _photo = SharedPrefsManager.getString(SharedPrefsKeys.userPhoto);
    _description = SharedPrefsManager.getString(SharedPrefsKeys.userDescription);
    _status = SharedPrefsManager.getString(SharedPrefsKeys.userStatus);

    notifyListeners();
  }

  /// Store user data into SharedPreferences and update provider state
  Future<void> setUserData(Map<String, dynamic> userData) async {
    await SharedPrefsManager.init();

    _email = userData['email']?.toString() ?? '';
    _name = userData['name']?.toString() ?? '';
    _uid = userData['uid']?.toString() ?? '';
    _photo = userData['photo']?.toString() ?? '';

    final rawDesc = userData['description']?.toString();
    _description = (rawDesc != null && rawDesc.toLowerCase() != 'null') ? rawDesc : '';

    _status = userData['status']?.toString() ?? '';

    // Persist to local storage
    if (_email.isNotEmpty) await SharedPrefsManager.saveString(SharedPrefsKeys.userEmail, _email);
    if (_name.isNotEmpty) await SharedPrefsManager.saveString(SharedPrefsKeys.userName, _name);
    if (_uid.isNotEmpty) await SharedPrefsManager.saveString(SharedPrefsKeys.userUid, _uid);
    if (_photo.isNotEmpty) await SharedPrefsManager.saveString(SharedPrefsKeys.userPhoto, _photo);
    await SharedPrefsManager.saveString(SharedPrefsKeys.userDescription, _description);
    if (_status.isNotEmpty) await SharedPrefsManager.saveString(SharedPrefsKeys.userStatus, _status);

    notifyListeners();
  }

  /// Clear user state on logout
  Future<void> clearUserData() async {
    _name = '';
    _email = '';
    _uid = '';
    _photo = '';
    _description = '';
    _status = '';

    await SharedPrefsManager.remove(SharedPrefsKeys.userName);
    await SharedPrefsManager.remove(SharedPrefsKeys.userEmail);
    await SharedPrefsManager.remove(SharedPrefsKeys.userUid);
    await SharedPrefsManager.remove(SharedPrefsKeys.userPhoto);
    await SharedPrefsManager.remove(SharedPrefsKeys.userDescription);
    await SharedPrefsManager.remove(SharedPrefsKeys.userStatus);

    notifyListeners();
  }
}