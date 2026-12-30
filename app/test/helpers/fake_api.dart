// Answers the app's API calls in tests, without a server.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ilays_flutter/Utils/constants.dart';
import 'package:ilays_flutter/Utils/shared_prefs_manager.dart';

/// One request the app made: 'POST flashcards/progress' and its JSON body.
class ApiCall {
  final String method;
  final String path; // after /api/v1/, with the query
  final Map<String, dynamic> body;

  ApiCall(this.method, this.path, this.body);

  @override
  String toString() => '$method $path $body';
}

/// [answer] returns the JSON "data" (status 200), an [http.Response] (or a
/// Future of one, for slow internet), or throws (e.g. SocketException = no internet).
class FakeApi {
  Object? Function(ApiCall call) answer;
  final calls = <ApiCall>[];

  FakeApi(this.answer);

  List<ApiCall> to(String path) => calls.where((c) => c.path == path).toList();

  /// Runs [body] with every http call going to this fake.
  Future<void> run(Future<void> Function() body) => http.runWithClient(
    body,
    () => MockClient((req) async {
      final isJson = (req.headers['Content-Type'] ?? '').contains('json');
      final call = ApiCall(
        req.method,
        req.url.toString().split('/api/v1/').last,
        isJson && req.body.isNotEmpty
            ? Map<String, dynamic>.from(jsonDecode(req.body) as Map)
            : const {},
      );
      calls.add(call);
      var res = answer(call);
      if (res is Future<Object?>) res = await res;
      return res is http.Response ? res : apiJson({'status': true, 'data': res});
    }),
  );
}

http.Response apiJson(Object body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// Call in setUp: signed in, empty storage, empty API cache.
Future<void> setUpFakeApp({Map<String, Object> prefs = const {}}) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  dotenv.loadFromString(envString: 'BASE_URL=https://api.test');
  SharedPreferences.setMockInitialValues(prefs);
  await SharedPrefsManager.init();
  FlutterSecureStorage.setMockInitialValues({'auth_token': 'x'});
  PackageInfo.setMockInitialValues(
    appName: 'Ilays',
    packageName: 'com.kulmis.ilays',
    version: '99.0.0',
    buildNumber: '999',
    buildSignature: '',
  );
  if (Hive.isBoxOpen(Constants.hiveApiCache)) {
    await Hive.box<dynamic>(Constants.hiveApiCache).close();
  }
  // In memory: nothing is written to disk.
  await Hive.openBox<dynamic>(Constants.hiveApiCache, bytes: Uint8List(0));
}
