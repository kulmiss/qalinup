// A title or card that is only spaces must be caught on the form
// ("Please enter a title" / "Required"), like an empty one. Before, the
// form let it through and the server answered with a technical error.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/screens/study/create_set_screen.dart';

import 'helpers/fake_api.dart';

void main() {
  setUp(() {
    dotenv.loadFromString(envString: 'BASE_URL=https://ilays.kulmiss.com');
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('spaces-only title and cards are refused by the form', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => UserProvider(),
        child: const MaterialApp(home: CreateSetScreen()),
      ),
    );
    await tester.pump();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '   '); // title
    for (var i = 1; i < tester.widgetList(fields).length; i++) {
      await tester.enterText(fields.at(i), '  ');
    }

    await tester.tap(find.byTooltip('Save Set'));
    await tester.pump();

    expect(find.text('Please enter a title'), findsOneWidget);
    expect(find.text('Required'), findsWidgets);
  });

  testWidgets('the back button while it saves does not close the screens behind it', (tester) async {
    await setUpFakeApp();
    final saved = Completer<void>();
    var saves = 0;
    await http.runWithClient(() async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => UserProvider(),
          child: MaterialApp(
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TextButton(
                      onPressed: () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(builder: (_) => const CreateSetScreen()),
                      ),
                      child: const Text('My sets'),
                    ),
                  ),
                ),
                child: const Text('Start'),
              ),
            ),
          ),
        ),
      );
      Future<void> settle() async {
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await tester.tap(find.text('Start'));
      await settle();
      await tester.tap(find.text('My sets'));
      await settle();
      final fields = find.byType(TextFormField);
      for (var i = 0; i < tester.widgetList(fields).length; i++) {
        await tester.enterText(fields.at(i), 'text $i');
      }
      await tester.tap(find.byTooltip('Save Set'));
      await settle();
      expect(saves, 1);

      await tester.binding.handlePopRoute(); // Android's back button
      await settle();
      saved.complete();
      await settle();
      expect(find.byType(CreateSetScreen), findsNothing);
      expect(find.text('My sets'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5)); // the "Set created" toast
    }, () => MockClient((req) async {
      if (req.method == 'POST' && req.url.path.endsWith('/study-sets')) {
        saves++;
        await saved.future;
        return apiJson({
          'status': true,
          'data': {'id': 5, 'user_id': 1, 'title': 'text 0', 'visible_to': 'everyone', 'editable_by': 'just_me'},
        });
      }
      return apiJson({'status': true, 'data': []});
    }));
  });
}
