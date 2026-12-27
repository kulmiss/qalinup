// A title or card that is only spaces must be caught on the form
// ("Please enter a title" / "Required"), like an empty one. Before, the
// form let it through and the server answered with a technical error.
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/screens/study/create_set_screen.dart';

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
}
