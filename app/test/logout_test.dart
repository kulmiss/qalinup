// Logging out must undo the "once per login" work, so the next account
// on this phone gets its own device check-in.
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/services/device_info_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    dotenv.loadFromString(envString: 'BASE_URL=https://ilays.kulmiss.com');
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({'auth_token': 'x'});
  });

  test('logout lets the next account send its device info', () async {
    DeviceInfoService.sentThisLaunch = true; // first account already sent it

    await UserProvider().clearUserData();

    expect(DeviceInfoService.sentThisLaunch, isFalse);
  });
}
