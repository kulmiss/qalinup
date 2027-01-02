// New topics in other alphabets, picked in the topic sheet.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ilays_flutter/models/topic.dart';
import 'package:ilays_flutter/widgets/topic_picker.dart';

import 'helpers/fake_api.dart';

void main() {
  setUp(setUpFakeApp);

  test('two topics in another alphabet are two topics', () {
    expect(Topic.draft('ታሪክ') == Topic.draft('ሒሳብ'), isFalse);
    expect(Topic.draft('历史').slug, isNotEmpty);
    expect(Topic.draft('Exam  Tips').slug, 'exam-tips');
  });

  testWidgets('both can be picked, also with marks on the letters', (t) async {
    List<Topic>? picked;
    await FakeApi((_) => []).run(() async {
      await t.pumpWidget(MaterialApp(
        home: Builder(
          builder: (c) => TextButton(
            onPressed: () async => picked = await showTopicPicker(c, selected: const [], max: 3),
            child: const Text('Open'),
          ),
        ),
      ));
      await t.tap(find.text('Open'));
      await t.pumpAndSettle();
      for (final name in ['ታሪክ', 'ሒሳብ', 'تَارِيخ']) {
        await t.enterText(find.byType(TextField), name);
        await t.pump(const Duration(seconds: 1));
        await t.testTextInput.receiveAction(TextInputAction.done);
        await t.pumpAndSettle();
      }
      await t.tap(find.textContaining('Done'));
      await t.pumpAndSettle();
      expect(picked?.map((x) => x.name), ['ታሪክ', 'ሒሳብ', 'تَارِيخ']);
    });
  });
}
