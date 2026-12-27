// Classes: my list, joining (code, link, errors), what the teacher sees,
// what a student sees, adding sets and removing people.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';

import 'package:ilays_flutter/Utils/app_routes.dart';
import 'package:ilays_flutter/Utils/nav.dart';
import 'package:ilays_flutter/l10n/l10n.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/screens/classes/class_add_sets_screen.dart';
import 'package:ilays_flutter/screens/classes/class_screen.dart';
import 'package:ilays_flutter/screens/classes/classes_screen.dart';
import 'package:ilays_flutter/services/class_service.dart';
import 'package:ilays_flutter/services/deep_link_service.dart';

import 'helpers/fake_api.dart';

const _teacher = {'id': 1, 'name': 'Amina', 'photo': null, 'is_premium': false};

Map<String, dynamic> _set(int id, String title, {int cards = 4, int mastered = 0, bool mine = false, String visible = 'just_me'}) => {
  'id': id,
  'user_id': 1,
  'title': title,
  'visible_to': visible,
  'editable_by': 'just_me',
  'flashcards_count': cards,
  'studied_count': mastered,
  'mastered_count': mastered,
  'is_mine': mine,
};

/// A tiny server with one class (id 5).
class _Server {
  bool owner;
  bool inClass = true;
  String name = 'Biology 2A';
  String code = 'ABC2345';
  List<Map<String, dynamic>> sets = [_set(10, 'Cells', mastered: 2), _set(11, 'Plants', cards: 6)];
  List<Map<String, dynamic>> students = [
    {
      'id': 7, 'name': 'Sara', 'photo': null, 'is_premium': false, 'joined_at': '2026-01-01T00:00:00Z',
      'sets': [
        {
          'study_set_id': 10, 'sessions': 3, 'cards_studied': 12, 'mastered': 4, 'learning': 0,
          'last_studied_at': DateTime.now().subtract(const Duration(hours: 2)).toUtc().toIso8601String(),
        },
      ],
    },
    {'id': 8, 'name': 'Omar', 'photo': null, 'is_premium': false, 'joined_at': null, 'sets': <Object>[]},
  ];

  _Server({required this.owner});

  Map<String, dynamic> get row => {
    'id': 5,
    'name': name,
    'role': owner ? 'owner' : 'member',
    'owner': _teacher,
    'members_count': students.length,
    'sets_count': sets.length,
    if (owner) 'join_code': code,
    if (owner) 'join_url': 'https://api.test/c/$code',
  };

  Object? call(ApiCall c) {
    switch ('${c.method} ${c.path}') {
      case 'GET classes':
        return inClass ? [row] : <Object>[];
      case 'POST classes':
        name = c.body['name'] as String;
        inClass = owner = true;
        return row;
      case 'POST classes/join':
        if (c.body['code'].toString().toUpperCase() != code) {
          return apiJson({'status': false, 'message': 'No class has this code. Check it with your teacher.'}, 404);
        }
        inClass = true;
        return row;
      case 'GET classes/5':
        return inClass
            ? {...row, 'sets': sets}
            : apiJson({'status': false, 'message': 'Class not found'}, 404);
      case 'GET classes/5/progress':
        return {'sets': <Object>[], 'members': students};
      case 'PUT classes/5':
        name = c.body['name'] as String;
        return row;
      case 'POST classes/5/code/reset':
        code = 'NEW6789';
        return row;
      case 'POST classes/5/sets':
        sets = [...sets, _set(c.body['study_set_id'] as int, 'Added', mine: true)];
        return row;
      case 'DELETE classes/5/sets/10':
        sets = [sets[1]];
        return row;
      case 'DELETE classes/5/members/7':
        students = [students[1]];
        return row;
      case 'DELETE classes/5' || 'POST classes/5/leave':
        inClass = false;
        return {'id': 5};
      case 'GET study-sets':
        return [_set(10, 'Cells'), _set(12, 'Rocks', visible: 'everyone')];
    }
    return <String, dynamic>{};
  }
}

Widget _app(Widget home) => ChangeNotifierProvider(
  create: (_) => UserProvider(),
  child: ToastificationWrapper(
    child: MaterialApp(
      navigatorKey: rootNavigatorKey,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      home: home,
    ),
  ),
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settle(tester);
}

/// The button in a dialog or sheet, not the one with the same words below it.
Finder _last(String text) => find.text(text).last;

Future<void> _menu(WidgetTester tester, String item) async {
  await _tap(tester, find.byIcon(Icons.more_vert_rounded));
  await _tap(tester, find.text(item));
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 6));
}

void main() {
  setUp(setUpFakeApp);

  Future<void> run(
    WidgetTester tester,
    Object? Function(ApiCall) server,
    Widget screen,
    Future<void> Function(FakeApi api) body,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final api = FakeApi(server);
    await api.run(() async {
      await tester.pumpWidget(_app(screen));
      await _settle(tester);
      await body(api);
      expect(tester.takeException(), isNull);
      await _finish(tester);
    });
  }

  StudyClass summary(_Server s) => StudyClass.fromJson(s.row);

  group('list', () {
    testWidgets('empty, then create a class and land on it', (tester) async {
      final s = _Server(owner: true)
        ..inClass = false
        ..sets = []
        ..students = [];
      await run(tester, s.call, const ClassesScreen(), (api) async {
        expect(find.text('No classes yet'), findsOneWidget);
        await _tap(tester, find.text('Create class'));
        // Nothing typed: nothing is sent.
        await _tap(tester, _last('Create class'));
        expect(api.to('classes').where((c) => c.method == 'POST'), isEmpty);

        await tester.enterText(find.byType(TextField), '  Chemistry  ');
        await tester.pump();
        await _tap(tester, _last('Create class'));
        expect(api.calls.firstWhere((c) => c.method == 'POST').body, {'name': 'Chemistry'});
        expect(find.byType(ClassScreen), findsOneWidget);
        expect(find.text('No students yet'), findsOneWidget);
        expect(find.text('No sets yet'), findsOneWidget);
      });
    });

    testWidgets('shows who the teacher is', (tester) async {
      await run(tester, _Server(owner: false).call, const ClassesScreen(), (_) async {
        expect(find.text('Biology 2A'), findsOneWidget);
        expect(find.text('Teacher: Amina'), findsOneWidget);
        expect(find.text('2 students · 2 sets'), findsOneWidget);
      });
      await setUpFakeApp();
      await run(tester, _Server(owner: true).call, const ClassesScreen(), (_) async {
        expect(find.text('You are the teacher'), findsOneWidget);
      });
    });

    testWidgets('no internet: the reason and a way to try again', (tester) async {
      var online = false;
      final s = _Server(owner: false);
      await run(tester, (c) => online ? s.call(c) : throw const SocketException('x'), const ClassesScreen(), (_) async {
        expect(find.text("Couldn't load your classes"), findsOneWidget);
        online = true;
        await _tap(tester, find.text('Try again'));
        expect(find.text('Biology 2A'), findsOneWidget);
      });
    });
  });

  group('join', () {
    testWidgets('a wrong code keeps the sheet open with the reason', (tester) async {
      final s = _Server(owner: false)..inClass = false;
      await run(tester, s.call, const ClassesScreen(), (_) async {
        await _tap(tester, find.text('Join class'));
        expect(find.textContaining('Your teacher will see your name'), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'WRONG77');
        await tester.pump();
        await _tap(tester, _last('Join class'));
        expect(find.textContaining('No class has this code'), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'abc2345');
        await tester.pump();
        expect(find.textContaining('No class has this code'), findsNothing);
        await _tap(tester, _last('Join class'));
        expect(find.byType(ClassScreen), findsOneWidget);
        expect(find.text('Cells'), findsOneWidget);
      });
    });

    testWidgets('a class link fills in the code but asks first', (tester) async {
      final s = _Server(owner: false)..inClass = false;
      DeepLinkService.resetForTest();
      await run(tester, s.call, const Scaffold(), (api) async {
        DeepLinkService.homeOpened();
        DeepLinkService.markReady();
        expect(DeepLinkService.openInApp(Uri.parse('https://api.test/c/ABC2345')), isTrue);
        await _settle(tester);

        expect(find.text('ABC2345'), findsOneWidget);
        expect(api.to('classes/join'), isEmpty, reason: 'joining needs a yes');
        await _tap(tester, _last('Join class'));
        expect(api.to('classes/join').single.body, {'code': 'ABC2345'});
        expect(find.byType(ClassScreen), findsOneWidget);
      });
      DeepLinkService.resetForTest();
    });
  });

  group('student', () {
    testWidgets('sees the sets, not the code, the students or the tools', (tester) async {
      final s = _Server(owner: false);
      await run(tester, s.call, ClassScreen(summary: summary(s)), (api) async {
        expect(find.text('4 cards · 50% mastered'), findsOneWidget);
        expect(find.text('6 cards'), findsOneWidget);
        for (final text in ['Class code', 'Add sets', 'Sara', 'Students (2)']) {
          expect(find.text(text), findsNothing, reason: text);
        }
        expect(find.byTooltip('Remove from class'), findsNothing);
        expect(api.to('classes/5/progress'), isEmpty);

        await _tap(tester, find.byIcon(Icons.more_vert_rounded));
        expect(find.text('Delete class'), findsNothing);
        expect(find.text('Rename class'), findsNothing);
        expect(find.text('Leave class'), findsOneWidget);
      });
    });

    testWidgets('leaves, and goes back to the list', (tester) async {
      final s = _Server(owner: false);
      await run(tester, s.call, const ClassesScreen(), (api) async {
        await _tap(tester, find.text('Biology 2A'));
        await _menu(tester, 'Leave class');
        await _tap(tester, find.text('Cancel'));
        expect(api.to('classes/5/leave'), isEmpty);

        await _menu(tester, 'Leave class');
        await _tap(tester, find.text('Leave'));
        expect(api.to('classes/5/leave'), hasLength(1));
        expect(find.text('No classes yet'), findsOneWidget);
      });
    });

    testWidgets('removed by the teacher: the open page closes its sets', (tester) async {
      final s = _Server(owner: false);
      await run(tester, s.call, ClassScreen(summary: summary(s)), (_) async {
        expect(find.text('Cells'), findsOneWidget);
        s.inClass = false;
        await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
        await _settle(tester);
        await _settle(tester);
        expect(find.text('Class not found'), findsOneWidget);
        expect(find.text('Cells'), findsNothing);
      });
    });
  });

  group('teacher', () {
    testWidgets('sees the code and what each student did', (tester) async {
      final s = _Server(owner: true);
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

      await run(tester, s.call, ClassScreen(summary: summary(s)), (_) async {
        expect(find.text('ABC2345'), findsOneWidget);
        await _tap(tester, find.text('Copy'));
        expect(copied, 'ABC2345');

        expect(find.text('Students (2)'), findsOneWidget);
        // 4 of all 10 cards in the class.
        expect(find.text('1 of 2 sets · 40% mastered · 2h ago'), findsOneWidget);
        expect(find.text('Not started yet'), findsOneWidget, reason: 'Omar');

        await _tap(tester, find.text('Sara'));
        expect(find.text('100% mastered'), findsOneWidget);
        expect(find.text('3 sessions · 12 cards studied · 0 still learning · 2h ago'), findsOneWidget);
      });
    });

    testWidgets('removes a student and a set after asking', (tester) async {
      final s = _Server(owner: true);
      await run(tester, s.call, ClassScreen(summary: summary(s)), (api) async {
        await _tap(tester, find.text('Sara'));
        await _tap(tester, find.text('Remove student'));
        expect(find.text('Remove Sara?'), findsOneWidget);
        await _tap(tester, find.text('Remove'));
        expect(api.to('classes/5/members/7'), hasLength(1));
        expect(find.text('Sara'), findsNothing);
        expect(find.text('Students (1)'), findsOneWidget);

        await _tap(tester, find.byTooltip('Remove from class').first);
        await _tap(tester, find.text('Remove'));
        expect(api.to('classes/5/sets/10'), hasLength(1));
        expect(find.text('Cells'), findsNothing);
      });
    });

    testWidgets('renames, makes a new code, deletes', (tester) async {
      final s = _Server(owner: true);
      await run(tester, s.call, const ClassesScreen(), (_) async {
        await _tap(tester, find.text('Biology 2A'));
        await _menu(tester, 'Rename class');
        await tester.enterText(find.byType(TextField), 'Biology 3');
        await tester.pump();
        await _tap(tester, find.text('Save'));
        expect(find.text('Biology 3'), findsWidgets);

        await _menu(tester, 'New code');
        await _tap(tester, find.text('New code'));
        expect(find.text('NEW6789'), findsOneWidget);
        expect(find.text('ABC2345'), findsNothing);

        await tester.pump(const Duration(seconds: 5)); // the toast covers the menu
        await _settle(tester);
        await _menu(tester, 'Delete class');
        await _tap(tester, find.text('Delete'));
        expect(find.text('No classes yet'), findsOneWidget);
      });
    });

    testWidgets('a change that fails says why and keeps the page', (tester) async {
      final s = _Server(owner: true);
      await run(
        tester,
        (c) => c.method == 'DELETE'
            ? apiJson({'status': false, 'message': 'Slow down, please.'}, 422)
            : s.call(c),
        ClassScreen(summary: summary(s)),
        (_) async {
          await _tap(tester, find.byTooltip('Remove from class').first);
          await _tap(tester, find.text('Remove'));
          expect(find.text('Slow down, please.'), findsOneWidget);
          expect(find.text('Cells'), findsOneWidget);
        },
      );
    });

    testWidgets('picks sets: search, add, take out, and a full class', (tester) async {
      final s = _Server(owner: true);
      final open = StudyClass.fromJson({...s.row, 'sets': s.sets});
      var full = false;
      await run(
        tester,
        (c) => full && c.method == 'POST'
            ? apiJson({'status': false, 'message': 'A class can have at most 100 sets.'}, 422)
            : s.call(c),
        ClassAddSetsScreen(studyClass: open),
        (api) async {
          bool ticked(String title) => tester
              .widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, title))
              .value!;
          expect(ticked('Cells'), isTrue);
          expect(ticked('Rocks'), isFalse);
          expect(find.text('4 cards · Private'), findsOneWidget);

          await tester.enterText(find.byType(TextField), 'rock');
          await _settle(tester);
          expect(find.text('Cells'), findsNothing);

          full = true;
          await _tap(tester, find.text('Rocks'));
          expect(ticked('Rocks'), isFalse);
          expect(find.text('A class can have at most 100 sets.'), findsOneWidget);

          full = false;
          await _tap(tester, find.text('Rocks'));
          expect(ticked('Rocks'), isTrue);
          expect(api.to('classes/5/sets').last.body, {'study_set_id': 12});

          await tester.enterText(find.byType(TextField), '');
          await _settle(tester);
          await _tap(tester, find.text('Cells'));
          expect(ticked('Cells'), isFalse);
          expect(api.to('classes/5/sets/10'), hasLength(1));
        },
      );
    });
  });

  testWidgets('long names in Somali fit on a small phone', (tester) async {
    AppLang.code = 'so';
    addTearDown(() => AppLang.code = 'en');
    final s = _Server(owner: true)..name = 'W' * 60;
    s.students[0]['name'] = 'Maxamed Cabdiraxmaan ' * 4;
    s.sets[0]['title'] = 'Xirmo dheer ' * 15;
    await run(tester, s.call, ClassScreen(summary: summary(s)), (_) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      await _settle(tester);
      expect(find.text('Koodhka fasalka'), findsOneWidget);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await _settle(tester);
    });
  });

  test('mastered only says 100% when every card is', () {
    expect(masteredPercent(0, 0), 0);
    expect(masteredPercent(199, 200), 99);
    expect(masteredPercent(5, 4), 100);
  });
}
