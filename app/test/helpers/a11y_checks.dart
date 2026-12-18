import 'package:flutter_test/flutter_test.dart';

/// P10-T2: the system font size at 200 % (03_UI_SCREENS.md usability rules,
/// EC-DEV-08). Call first in a test; the value is cleared after the test.
void useTextScale200(WidgetTester tester) {
  tester.platformDispatcher.textScaleFactorTestValue = 2.0;
  addTearDown(tester.platformDispatcher.clearAllTestValues);
}

/// The three accessibility rules of Flutter's test kit, plus "no overflow":
/// every tap target at least 48 x 48 dp, every tap target has a label (what
/// TalkBack reads), and text contrast of at least 4.5 : 1.
Future<void> expectAccessible(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}
