import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

/// The longest a test waits for something (C-21).
const Duration defaultWait = Duration(seconds: 10);

/// Waits, with real time and pumping, until [finder] finds at least one
/// widget. Real asynchronous work (a real database, `tester.runAsync`, an
/// isolate) only moves on while real time passes and the test pumps, so a
/// fixed number of waits passes alone and fails when the whole suite loads
/// the computer (C-21). Fails the test with the finder's description after
/// [timeout].
Future<void> pumpUntil(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = defaultWait,
}) => _pumpWhile(
  tester,
  () => finder.evaluate().isEmpty,
  timeout,
  finder.describeMatch(Plurality.many),
);

/// Like [pumpUntil], but waits until [finder] finds nothing: for a step that
/// expects something to be gone.
Future<void> pumpUntilGone(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = defaultWait,
}) => _pumpWhile(
  tester,
  () => finder.evaluate().isNotEmpty,
  timeout,
  '${finder.describeMatch(Plurality.many)} to be gone',
);

/// Waits, with real time and pumping, until [condition] is true; [what]
/// names it in the failure message.
Future<void> pumpUntilTrue(
  WidgetTester tester,
  bool Function() condition,
  String what, {
  Duration timeout = defaultWait,
}) => _pumpWhile(tester, () => !condition(), timeout, what);

Future<void> _pumpWhile(
  WidgetTester tester,
  bool Function() waiting,
  Duration timeout,
  String what,
) async {
  final clock = Stopwatch()..start();
  await tester.pump();
  while (waiting()) {
    if (clock.elapsed > timeout) {
      fail('Timed out after ${timeout.inSeconds} s waiting for $what.');
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

/// Waits, with real time, until [condition] is true, for plain (non-widget)
/// tests. Fails the test after [timeout], naming [what].
Future<void> waitUntil(
  FutureOr<bool> Function() condition, {
  String what = 'the condition',
  Duration timeout = defaultWait,
}) async {
  final clock = Stopwatch()..start();
  while (!await condition()) {
    if (clock.elapsed > timeout) {
      fail('Timed out after ${timeout.inSeconds} s waiting for $what.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}
