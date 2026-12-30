import 'package:shared_preferences/shared_preferences.dart';

import 'so.dart';

/// App language. English is the default; users switch in Settings.
class AppLang {
  AppLang._();

  static const _prefKey = 'app_language';

  /// 'en' or 'so'.
  static String code = 'en';

  static bool get isSomali => code == 'so';

  /// Call once at startup, before runApp.
  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefKey);
      if (saved == 'so' || saved == 'en') code = saved!;
    } catch (_) {
      code = 'en';
    }
  }

  static Future<void> set(String newCode) async {
    code = newCode == 'so' ? 'so' : 'en';
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, code);
    } catch (_) {}
  }
}

/// Translate an English UI text. Unknown texts stay in English.
String tr(String en) {
  if (AppLang.code != 'so') return en;
  return soStrings[en] ?? en;
}

/// Translate a text with values: trf('Hi {0}, you have {1} sets', [name, n]).
String trf(String template, List<Object?> args) {
  var out = tr(template);
  for (var i = 0; i < args.length; i++) {
    out = out.replaceAll('{$i}', '${args[i]}');
  }
  return out;
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "12 Nov 2026", in Somali "12/11/2026".
String dateText(DateTime d, {bool year = true}) => [
  '${d.day}',
  AppLang.isSomali ? '${d.month}' : _months[d.month - 1],
  if (year) '${d.year}',
].join(AppLang.isSomali ? '/' : ' ');
