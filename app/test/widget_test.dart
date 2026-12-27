// Unit tests for app logic that doesn't need a phone or the server.
// Run: flutter test

import 'package:flutter_test/flutter_test.dart';

import 'package:ilays_flutter/l10n/l10n.dart';
import 'package:ilays_flutter/l10n/so.dart';
import 'package:ilays_flutter/models/post.dart';
import 'package:ilays_flutter/models/study_set.dart';
import 'package:ilays_flutter/screens/premium/premium_screen.dart' show formatSomaliPhone;

Map<String, dynamic> _setJson({String? shareCode, String visibleTo = 'everyone'}) => {
      'id': 42,
      'user_id': 7,
      'title': 'Biology',
      'visible_to': visibleTo,
      'editable_by': 'just_me',
      'share_code': shareCode,
      'flashcards': [
        {'id': 1, 'term': 'Cell', 'definition': 'Smallest unit of life', 'position': 0},
        {'id': 2, 'term': 'DNA', 'definition': 'Genetic material', 'position': 1},
      ],
    };

void main() {
  group('Share links', () {
    test('a set is shared by its random code', () {
      final set = StudySet.fromJson(_setJson(shareCode: 'aB3xK9pQ2m'));
      expect(set.shareCode, 'aB3xK9pQ2m');
      expect(set.shareKey, 'aB3xK9pQ2m');
    });

    test('older servers without a code fall back to the id', () {
      expect(StudySet.fromJson(_setJson()).shareKey, '42');
      expect(StudySet.fromJson(_setJson(shareCode: '')).shareKey, '42');
    });

    test('cards and counts are read', () {
      final set = StudySet.fromJson(_setJson());
      expect(set.flashcards.length, 2);
      expect(set.flashcardsCount, 2); // falls back to the loaded cards
    });

    test('a post reads its share code', () {
      final post = Post.fromJson({
        'id': 5,
        'user_id': 7,
        'body': 'Hello',
        'visible_to': 'people_with_link',
        'share_code': 'Zx81QwErTy',
        'liked_by_me': 1,
        'likes_count': 3,
      });
      expect(post.shareCode, 'Zx81QwErTy');
      expect(post.likedByMe, isTrue);
      expect(post.likesCount, 3);
    });
  });

  group('Phone numbers', () {
    test('Somali numbers are formatted', () {
      expect(formatSomaliPhone('615123456'), '+252 61 512 3456');
    });

    test('anything else is left as it is', () {
      expect(formatSomaliPhone('12345'), '12345');
    });
  });

  group('Somali translations', () {
    tearDown(() => AppLang.code = 'en');

    test('known texts are translated, unknown ones stay English', () {
      AppLang.code = 'so';
      expect(tr('My subscription'), soStrings['My subscription']);
      expect(tr('A text nobody translated'), 'A text nobody translated');
    });

    test('English is unchanged', () {
      AppLang.code = 'en';
      expect(tr('My subscription'), 'My subscription');
    });

    test('every translation keeps its {0} {1} placeholders and is not empty', () {
      final placeholder = RegExp(r'\{\d\}');
      soStrings.forEach((en, so) {
        expect(so.trim(), isNotEmpty, reason: 'empty Somali text for "$en"');
        final want = placeholder.allMatches(en).map((m) => m[0]).toSet();
        final got = placeholder.allMatches(so).map((m) => m[0]).toSet();
        expect(got, want, reason: 'placeholders differ for "$en"');
      });
    });

    test('trf fills in values', () {
      AppLang.code = 'en';
      expect(trf('{0} days', [30]), '30 days');
    });
  });
}
