import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/core/security/external_activity_guard.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/activities/domain/activity_conflicts.dart';
import 'package:health_journal/features/activities/providers.dart';
import 'package:health_journal/features/activities/ui/activities_screen.dart';
import 'package:health_journal/features/activities/ui/activity_detail_screen.dart';
import 'package:health_journal/features/activities/ui/activity_form_screen.dart';
import 'package:health_journal/features/attachments/data/attachment_service.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/domain/record_attachment.dart';
import 'package:health_journal/features/attachments/providers.dart';
import 'package:health_journal/features/labels/domain/label.dart';
import 'package:health_journal/features/labels/providers.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/timers/providers.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/a11y_checks.dart';
import '../../../helpers/fake_activities_repository.dart';
import '../../../helpers/fake_labels_repository.dart';
import '../../../helpers/fake_profiles_repository.dart';
import '../../../helpers/fake_timer_service.dart';
import '../../attachments/attachment_test_support.dart';

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

// 10:00 AM on 17 Nov 2026 in Asia/Kolkata.
final DateTime _now = DateTime.utc(2026, 11, 17, 4, 30);

GoRouter _router(String location) => GoRouter(
  initialLocation: location,
  routes: [
    GoRoute(
      path: '/start',
      builder: (context, state) => const Scaffold(body: Text('start page')),
    ),
    GoRoute(
      path: '/records/activities',
      builder: (context, state) => const ActivitiesScreen(),
      routes: [
        GoRoute(
          path: 'new',
          builder: (context, state) => const ActivityFormScreen(),
        ),
        GoRoute(
          path: ':id',
          builder: (context, state) => ActivityDetailScreen(
            activityId: state.pathParameters['id']!,
            timerBanner: (context, id) => Text('banner for $id'),
          ),
          routes: [
            GoRoute(
              path: 'edit',
              builder: (context, state) =>
                  ActivityFormScreen(activityId: state.pathParameters['id']),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/attachments/:id',
      builder: (context, state) =>
          Scaffold(body: Text('viewer ${state.pathParameters['id']}')),
    ),
  ],
);

Future<FakeActivitiesRepository> _pump(
  WidgetTester tester, {
  FakeActivitiesRepository? repo,
  FakeLabelsRepository? labels,
  String location = '/records/activities',
  Size size = const Size(360, 3200),
}) async {
  // A tall screen, so the whole (lazy) form and detail are built.
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final activities = repo ?? FakeActivitiesRepository();
  final service = AttachmentService(
    picker: FakeAttachmentPicker(),
    guard: ExternalActivityGuard(),
    clock: FakeClock(_now),
    runner: inlineRunner,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        activitiesRepositoryProvider.overrideWithValue(activities),
        timerServiceProvider.overrideWithValue(
          FakeTimerService(
            activities,
            FakeClock(_now),
            ZoneRef.iana('Asia/Kolkata'),
          ),
        ),
        profilesRepositoryProvider.overrideWithValue(
          FakeProfilesRepository(const [
            Profile(id: 'p1', name: 'Test Person'),
          ]),
        ),
        labelsRepositoryProvider.overrideWithValue(
          labels ?? FakeLabelsRepository(),
        ),
        clockProvider.overrideWithValue(FakeClock(_now)),
        displayZoneProvider.overrideWith(_FixedZone.new),
        use24HourProvider.overrideWith((ref) => Stream.value(false)),
        attachmentServiceProvider.overrideWithValue(service),
      ],
      child: MaterialApp.router(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: _router(location),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return activities;
}

ActivityEntry _entry(
  String id, {
  ActivityInput content = const ActivityInput(),
  String profileId = 'p1',
}) => ActivityEntry(
  id: id,
  profileId: profileId,
  content: content,
  createdUtcMs: 1000,
  updatedUtcMs: 1000,
);

Finder _field(String label) =>
    find.widgetWithText(TextField, label, skipOffstage: false);

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

void main() {
  final zone = ZoneRef.iana('Asia/Kolkata');

  EventTime approx(int minute, {String date = '2026-11-17'}) =>
      EventTime.approx(localDate: date, minute: minute, zone: zone);

  EventTime liveAtMinute(int minute, {String date = '2026-11-17'}) =>
      EventTime.live(localDate: date, minute: minute, zone: zone);

  group('WT-ACT-01 form', () {
    testWidgets('an activity with nothing filled in is saved (D-40) and '
        'listed as "not specified"', (tester) async {
      final repo = await _pump(tester);
      expect(find.text('No activities logged yet.'), findsOneWidget);
      await tester.tap(find.byTooltip('Add activity'));
      await tester.pumpAndSettle();
      expect(find.text('New activity'), findsOneWidget);

      await _save(tester);

      expect(repo.entries, hasLength(1));
      expect(repo.entries.single.content.isEmpty, isTrue);
      expect(repo.entries.single.profileId, 'p1');
      expect(find.text('Activity (not specified)'), findsOneWidget);
      expect(find.textContaining('Recorded at'), findsOneWidget);
    });

    testWidgets('the name field shows only for "Other"; a custom name is '
        'saved and listed', (tester) async {
      final repo = await _pump(tester, location: '/records/activities/new');
      expect(_field('Name of the activity'), findsNothing);
      await tester.tap(find.text('Other'));
      await tester.pumpAndSettle();
      expect(_field('Name of the activity'), findsOneWidget);

      await tester.enterText(_field('Name of the activity'), 'Cycling');
      await tester.pumpAndSettle();
      await _save(tester);

      final c = repo.entries.single.content;
      expect(c.type, ActivityType.other);
      expect(c.customName, 'Cycling');
      expect(find.text('Cycling'), findsOneWidget);
    });

    testWidgets('"Other" without a name is listed as "Other activity"', (
      tester,
    ) async {
      final repo = await _pump(tester, location: '/records/activities/new');
      await tester.tap(find.text('Other'));
      await tester.pumpAndSettle();
      await _save(tester);
      expect(repo.entries.single.content.customName, isNull);
      expect(find.text('Other activity'), findsOneWidget);
    });

    testWidgets('a saved custom name is offered as a suggestion (PD-13)', (
      tester,
    ) async {
      await _pump(
        tester,
        labels: FakeLabelsRepository([
          const Label(id: 'l1', type: LabelType.activity, value: 'Cycling'),
        ]),
        location: '/records/activities/new',
      );
      await tester.tap(find.text('Other'));
      await tester.pumpAndSettle();
      await tester.tap(_field('Name of the activity'));
      await tester.pumpAndSettle();
      expect(find.text('Cycling'), findsOneWidget);
    });

    testWidgets('a name typed for "Other" is dropped when another type is '
        'chosen', (tester) async {
      final repo = await _pump(tester, location: '/records/activities/new');
      await tester.tap(find.text('Other'));
      await tester.pumpAndSettle();
      await tester.enterText(_field('Name of the activity'), 'Cycling');
      await tester.tap(find.text('Walk'));
      await tester.pumpAndSettle();
      expect(_field('Name of the activity'), findsNothing);
      await _save(tester);
      expect(repo.entries.single.content.type, ActivityType.walk);
      expect(repo.entries.single.content.customName, isNull);
    });

    testWidgets('a type chip can be chosen and chosen again to clear it', (
      tester,
    ) async {
      final repo = await _pump(tester, location: '/records/activities/new');
      await tester.tap(find.text('Yoga'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yoga'));
      await tester.pumpAndSettle();
      await _save(tester);
      expect(repo.entries.single.content.type, isNull);
    });

    testWidgets('a text over its limit shows an error and saves nothing', (
      tester,
    ) async {
      final repo = await _pump(tester, location: '/records/activities/new');
      await tester.enterText(_field('Notes'), 'c' * 5001);
      await _save(tester);
      expect(find.text('This text is too long.'), findsOneWidget);
      expect(repo.entries, isEmpty);

      await tester.enterText(_field('Notes'), 'ok');
      await _save(tester);
      expect(repo.entries, hasLength(1));
    });

    testWidgets('the time fields start as "Not set" and "Starting now" is '
        'offered for the start only', (tester) async {
      await _pump(tester, location: '/records/activities/new');
      expect(find.text('Start'), findsOneWidget);
      expect(find.text('End'), findsOneWidget);
      expect(find.text('Not set'), findsNWidgets(2));
      expect(find.text('Starting now'), findsOneWidget);
    });

    testWidgets('"Starting now" saves a running timer: ongoing, a live '
        'start and no end field', (tester) async {
      final repo = await _pump(tester, location: '/records/activities/new');
      await tester.tap(find.text('Run'));
      await tester.tap(find.text('Starting now'));
      await tester.pumpAndSettle();
      // The end is not shown while the timer runs.
      expect(find.text('End'), findsNothing);
      expect(find.text('~10:00 AM IST'), findsOneWidget);

      await _save(tester);
      final c = repo.entries.single.content;
      expect(c.isOngoing, isTrue);
      expect(c.type, ActivityType.run);
      expect(c.start!.kind, EventTimeKind.live);
      expect(c.start!.minute, 600);
      expect(c.end, isNull);
      expect(find.text('Ongoing'), findsOneWidget);
    });

    testWidgets('choosing "Starting now" clears an end that was set', (
      tester,
    ) async {
      final repo = await _pump(tester, location: '/records/activities/new');
      // An approximate end first, then "Starting now" for the start.
      await tester.tap(find.text('Approximate time').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Starting now'));
      await tester.pumpAndSettle();
      await _save(tester);
      final c = repo.entries.single.content;
      expect(c.isOngoing, isTrue);
      expect(c.end, isNull);
    });

    testWidgets('a running timer keeps running when it is edited and saved '
        'without touching the start', (tester) async {
      final repo = FakeActivitiesRepository(
        initial: [
          _entry(
            'a9',
            content: ActivityInput(
              type: ActivityType.walk,
              start: liveAtMinute(580),
              isOngoing: true,
            ),
          ),
        ],
      );
      await _pump(tester, repo: repo, location: '/records/activities/a9/edit');
      expect(find.text('End'), findsNothing);
      await tester.enterText(_field('Notes'), 'Park');
      await _save(tester);
      final c = repo.entries.single.content;
      expect(c.isOngoing, isTrue);
      expect(c.notes, 'Park');
      expect(c.start, liveAtMinute(580));
    });

    testWidgets('a stopped timer shows both times as ordinary approximate '
        'times that can be edited (MT-TIME-10)', (tester) async {
      final repo = FakeActivitiesRepository(
        initial: [
          _entry(
            'a9',
            content: ActivityInput(
              type: ActivityType.walk,
              start: liveAtMinute(580),
              end: liveAtMinute(640),
            ),
          ),
        ],
      );
      await _pump(tester, repo: repo, location: '/records/activities/a9/edit');
      // Not in "Starting now" mode: date and time rows for both fields.
      expect(find.text('Starting now'), findsNothing);
      expect(find.text('Date'), findsNWidgets(2));
      expect(find.text('9:40 AM IST'), findsOneWidget);
      expect(find.text('10:40 AM IST'), findsOneWidget);
      // Clearing the end does not turn the stopped record into a timer.
      await tester.tap(find.text('Not set').last);
      await tester.pumpAndSettle();
      await _save(tester);
      final c = repo.entries.single.content;
      expect(c.isOngoing, isFalse);
      expect(c.start!.kind, EventTimeKind.live);
    });

    testWidgets('editing shows the saved values; Save updates the activity', (
      tester,
    ) async {
      final repo = FakeActivitiesRepository(
        initial: [
          _entry(
            'a9',
            content: ActivityInput(
              type: ActivityType.run,
              notes: 'Stadium',
              start: approx(540),
              end: approx(600),
            ),
          ),
        ],
      );
      await _pump(tester, repo: repo, location: '/records/activities/a9/edit');
      expect(find.text('Edit activity'), findsOneWidget);
      expect(find.text('Stadium'), findsOneWidget);

      await tester.enterText(_field('Notes'), 'Park');
      await _save(tester);
      final c = repo.entries.single.content;
      expect(c.notes, 'Park');
      expect(c.type, ActivityType.run);
      expect(c.start!.minute, 540);
      expect(c.isOngoing, isFalse);
    });

    testWidgets('leaving with unsaved changes asks "Discard changes?"', (
      tester,
    ) async {
      final repo = await _pump(tester, location: '/records/activities/new');
      await tester.enterText(_field('Notes'), 'typed');
      await tester.pump();
      final back = find.byType(BackButton);
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);

      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.text('New activity'), findsOneWidget);

      await tester.tap(back);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(repo.entries, isEmpty);
    });

    testWidgets('a failing save keeps the form and shows the generic '
        'message', (tester) async {
      final repo = FakeActivitiesRepository()..failWith = StateError('disk');
      await _pump(tester, repo: repo, location: '/records/activities/new');
      await _save(tester);
      expect(
        find.text('Something went wrong. Your data was not changed.'),
        findsOneWidget,
      );
      expect(find.text('New activity'), findsOneWidget);
    });
  });

  group('WT-ACT-02 list and detail', () {
    ActivityEntry full() => _entry(
      'a1',
      content: ActivityInput(
        type: ActivityType.other,
        customName: 'Cycling',
        notes: 'To the market',
        start: approx(490),
        end: EventTime.bucket(
          localDate: '2026-11-17',
          bucket: TimeBucket.morning,
          zone: zone,
        ),
      ),
    );

    testWidgets('the list is newest first, shows the time and the ongoing '
        'status, and opens the detail', (tester) async {
      final repo = FakeActivitiesRepository(
        initial: [
          full(),
          _entry(
            'a2',
            content: ActivityInput(
              type: ActivityType.run,
              start: liveAtMinute(590),
              isOngoing: true,
            ),
          ),
        ],
      );
      await _pump(tester, repo: repo);
      final titles = tester
          .widgetList<ListTile>(find.byType(ListTile))
          .map((t) => (t.title! as Text).data)
          .toList();
      expect(titles, ['Run', 'Cycling']);
      expect(find.text('~8:10 AM IST'), findsOneWidget);
      expect(find.text('~9:50 AM IST'), findsOneWidget);
      expect(find.text('Ongoing'), findsOneWidget);

      await tester.tap(find.text('Cycling'));
      await tester.pumpAndSettle();
      expect(find.text('Activity'), findsOneWidget);
      expect(find.text('To the market'), findsOneWidget);
    });

    testWidgets('an activity with no time shows "Recorded at …" in the list', (
      tester,
    ) async {
      final repo = FakeActivitiesRepository(initial: [_entry('a1')]);
      await _pump(tester, repo: repo);
      expect(find.text('Activity (not specified)'), findsOneWidget);
      expect(find.textContaining('Recorded at'), findsOneWidget);
    });

    testWidgets('the detail shows every field', (tester) async {
      final repo = FakeActivitiesRepository(initial: [full()]);
      await _pump(tester, repo: repo, location: '/records/activities/a1');
      expect(find.text('Cycling'), findsOneWidget);
      expect(find.text('~8:10 AM IST'), findsOneWidget);
      expect(find.textContaining('sometime in the morning'), findsOneWidget);
      expect(find.text('To the market'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      // Not running: no timer banner.
      expect(find.textContaining('banner for'), findsNothing);
    });

    testWidgets('the detail of a running activity shows the timer banner '
        'the router hands in', (tester) async {
      final repo = FakeActivitiesRepository(
        initial: [
          _entry(
            'a2',
            content: ActivityInput(
              type: ActivityType.run,
              start: liveAtMinute(590),
              isOngoing: true,
            ),
          ),
        ],
      );
      await _pump(tester, repo: repo, location: '/records/activities/a2');
      expect(find.text('banner for a2'), findsOneWidget);
      expect(find.text('Ongoing'), findsOneWidget);
    });

    testWidgets('the detail lists its attachments and a tap opens the '
        'viewer', (tester) async {
      final repo = FakeActivitiesRepository(
        initial: [full()],
        attachments: {
          'a1': [
            const RecordAttachment(
              id: 'x1',
              label: AttachmentLabel.other,
              fileName: 'route.pdf',
              mimeType: 'application/pdf',
              sizeBytes: 3,
              dataMissing: false,
            ),
          ],
        },
      );
      await _pump(tester, repo: repo, location: '/records/activities/a1');
      expect(find.text('Attachments'), findsOneWidget);
      await tester.tap(find.text('route.pdf'));
      await tester.pumpAndSettle();
      expect(find.text('viewer x1'), findsOneWidget);
    });

    testWidgets('Delete asks first, moves the activity to the bin and goes '
        'back', (tester) async {
      final repo = FakeActivitiesRepository(initial: [full()]);
      await _pump(tester, repo: repo, location: '/records/activities/a1');
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(
        find.text('Move to Recently deleted? You can restore it for 7 days.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(repo.deleted, isEmpty);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Delete'),
        ),
      );
      await tester.pumpAndSettle();
      expect(repo.deleted, {'a1'});
      expect(find.text('Moved to Recently deleted.'), findsOneWidget);
    });

    testWidgets('an activity that no longer exists says so', (tester) async {
      await _pump(tester, location: '/records/activities/nope');
      expect(find.text('This item no longer exists.'), findsOneWidget);
    });

    testWidgets('[Edit] opens the form with the saved values', (tester) async {
      final repo = FakeActivitiesRepository(initial: [full()]);
      await _pump(tester, repo: repo, location: '/records/activities/a1');
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(find.text('Edit activity'), findsOneWidget);
      expect(find.text('Cycling'), findsOneWidget);
    });

    testWidgets('an activity in Recently deleted says so and has no [Edit], '
        '[Delete] or timer banner (Q-42)', (tester) async {
      final repo = FakeActivitiesRepository(
        initial: [
          _entry(
            'a2',
            content: ActivityInput(
              type: ActivityType.run,
              start: liveAtMinute(590),
              isOngoing: true,
            ),
          ),
        ],
      );
      await repo.softDelete('a2');
      await _pump(tester, repo: repo, location: '/records/activities/a2');
      expect(find.text('This record is in Recently deleted.'), findsOneWidget);
      expect(find.text('Run'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsNothing);
      expect(find.textContaining('banner for'), findsNothing);
    });
  });

  group('WT-ACT-03 "Starting now" on a saved, stopped activity (Q-47)', () {
    FakeActivitiesRepository saved({
      EventTime? start,
      EventTime? end,
      ActivityType type = ActivityType.walk,
    }) => FakeActivitiesRepository(
      initial: [
        _entry(
          'a9',
          content: ActivityInput(type: type, start: start, end: end),
        ),
      ],
    );

    const dialog = 'Start a timer now?';

    testWidgets('names both saved times; [Cancel] leaves the field as it '
        'was', (tester) async {
      final repo = saved(start: approx(420), end: approx(480));
      await _pump(tester, repo: repo, location: '/records/activities/a9/edit');
      await tester.tap(find.text('Starting now'));
      await tester.pumpAndSettle();
      expect(find.text(dialog), findsOneWidget);
      expect(
        find.text(
          'This replaces the saved start ~7:00 AM IST and end ~8:00 AM IST '
          'when you save.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text(dialog), findsNothing);
      // Still an ordinary start and end.
      expect(find.text('End'), findsOneWidget);
      expect(find.text('Date'), findsNWidgets(2));
      await _save(tester);
      final c = repo.entries.single.content;
      expect(c.start, approx(420));
      expect(c.end, approx(480));
      expect(c.isOngoing, isFalse);
    });

    testWidgets('[Start timer] switches to "Starting now" and clears the '
        'end; "Discard changes" leaves the saved times', (tester) async {
      final repo = saved(start: approx(420), end: approx(480));
      await _pump(tester, repo: repo, location: '/records/activities/a9/edit');
      await tester.tap(find.text('Starting now'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start timer'));
      await tester.pumpAndSettle();
      expect(find.text('End'), findsNothing);
      expect(find.text('~10:00 AM IST'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      final c = repo.entries.single.content;
      expect(c.start, approx(420));
      expect(c.end, approx(480));
      expect(c.isOngoing, isFalse);
    });

    testWidgets('[Start timer] then Save saves a running activity', (
      tester,
    ) async {
      final repo = saved(start: approx(420), end: approx(480));
      await _pump(tester, repo: repo, location: '/records/activities/a9/edit');
      await tester.tap(find.text('Starting now'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start timer'));
      await tester.pumpAndSettle();
      await _save(tester);
      final c = repo.entries.single.content;
      expect(c.isOngoing, isTrue);
      expect(c.start!.kind, EventTimeKind.live);
      expect(c.end, isNull);
    });

    testWidgets('names only the saved times that exist', (tester) async {
      await _pump(
        tester,
        repo: saved(start: approx(420)),
        location: '/records/activities/a9/edit',
      );
      await tester.tap(find.text('Starting now'));
      await tester.pumpAndSettle();
      expect(
        find.text('This replaces the saved start ~7:00 AM IST when you save.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      await _pump(
        tester,
        repo: saved(end: approx(480)),
        location: '/records/activities/a9/edit',
      );
      await tester.tap(find.text('Starting now'));
      await tester.pumpAndSettle();
      expect(
        find.text('This replaces the saved end ~8:00 AM IST when you save.'),
        findsOneWidget,
      );
    });

    testWidgets('a saved activity with no times gets no dialog', (
      tester,
    ) async {
      final repo = saved();
      await _pump(tester, repo: repo, location: '/records/activities/a9/edit');
      await tester.tap(find.text('Starting now'));
      await tester.pumpAndSettle();
      expect(find.text(dialog), findsNothing);
      expect(find.text('End'), findsNothing);
      await _save(tester);
      expect(repo.entries.single.content.isOngoing, isTrue);
    });

    testWidgets('a new activity with an end typed in gets no dialog and the '
        'end is cleared', (tester) async {
      final repo = await _pump(tester, location: '/records/activities/new');
      await tester.tap(find.text('Approximate time').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Starting now'));
      await tester.pumpAndSettle();
      expect(find.text(dialog), findsNothing);
      expect(find.text('End'), findsNothing);
      await _save(tester);
      expect(repo.entries.single.content.end, isNull);
      expect(repo.entries.single.content.isOngoing, isTrue);
    });
  });

  group('WT-ACT-04 Stop and Restart on a running activity (Q-49)', () {
    FakeActivitiesRepository running({String? notes}) =>
        FakeActivitiesRepository(
          initial: [
            _entry(
              'r1',
              content: ActivityInput(
                type: ActivityType.run,
                notes: notes,
                start: liveAtMinute(362),
                isOngoing: true,
              ),
            ),
          ],
        );

    const edit = '/records/activities/r1/edit';

    testWidgets('the start field does not take "Starting now" again; Stop '
        'and Restart are buttons', (tester) async {
      await _pump(tester, repo: running(), location: edit);
      expect(find.text('Stop Run'), findsOneWidget);
      expect(find.text('Restart Run'), findsOneWidget);
      // Choosing the selected "Starting now" again does nothing.
      await tester.tap(find.text('Starting now'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Stop Run'), findsOneWidget);
      expect(find.text('End'), findsNothing);
    });

    testWidgets('[Stop Run]: the end becomes now and the activity is no '
        'longer running after Save', (tester) async {
      final repo = running();
      await _pump(tester, repo: repo, location: edit);
      await tester.tap(find.text('Stop Run'));
      await tester.pumpAndSettle();
      expect(find.text('End'), findsOneWidget);
      expect(find.text('Stop Run'), findsNothing);
      // Nothing is saved before Save.
      expect(repo.entries.single.content.isOngoing, isTrue);
      await _save(tester);
      final c = repo.entries.single.content;
      expect(c.isOngoing, isFalse);
      expect(c.end!.kind, EventTimeKind.live);
      expect(c.end!.minute, 600);
      expect(c.start, liveAtMinute(362));
    });

    testWidgets('[Restart Run] asks with three buttons; [Cancel] changes '
        'nothing and it keeps running', (tester) async {
      final repo = running();
      await _pump(tester, repo: repo, location: edit);
      await tester.tap(find.text('Restart Run'));
      await tester.pumpAndSettle();
      expect(find.text('Restart Run?'), findsOneWidget);
      expect(find.text('Start over from now'), findsOneWidget);
      expect(find.text('Stop it and start new'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Restart Run?'), findsNothing);
      expect(find.text('End'), findsNothing);
      await _save(tester);
      final c = repo.entries.single.content;
      expect(c.isOngoing, isTrue);
      expect(c.start, liveAtMinute(362));
      expect(c.end, isNull);
    });

    testWidgets('[Start over from now]: the start becomes now and it keeps '
        'running after Save', (tester) async {
      final repo = running();
      await _pump(tester, repo: repo, location: edit);
      await tester.tap(find.text('Restart Run'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start over from now'));
      await tester.pumpAndSettle();
      expect(find.text('End'), findsNothing);
      await _save(tester);
      final c = repo.entries.single.content;
      expect(c.isOngoing, isTrue);
      expect(c.end, isNull);
      expect(c.start!.kind, EventTimeKind.live);
      expect(c.start!.minute, 600);
    });

    testWidgets('[Stop it and start new]: after Save this one is stopped, a '
        'new running one of the same type and name exists and its detail is '
        'shown', (tester) async {
      final repo = FakeActivitiesRepository(
        initial: [
          _entry(
            'r1',
            content: ActivityInput(
              type: ActivityType.other,
              customName: 'Cycling',
              notes: 'old notes',
              start: liveAtMinute(362),
              isOngoing: true,
            ),
          ),
        ],
      );
      await _pump(tester, repo: repo, location: edit);
      await tester.tap(find.text('Restart Cycling'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stop it and start new'));
      await tester.pumpAndSettle();
      await _save(tester);

      expect(repo.entries, hasLength(2));
      final old = repo.entries.first.content;
      expect(old.isOngoing, isFalse);
      expect(old.end!.minute, 600);
      expect(old.notes, 'old notes');
      final fresh = repo.entries.last.content;
      expect(fresh.isOngoing, isTrue);
      expect(fresh.type, ActivityType.other);
      expect(fresh.customName, 'Cycling');
      expect(fresh.notes, isNull);
      expect(find.text('banner for a1'), findsOneWidget);
      expect(find.text('Cycling'), findsOneWidget);
    });

    testWidgets('"Discard changes" undoes [Stop Run]', (tester) async {
      final repo = running();
      await _pump(tester, repo: repo, location: edit);
      await tester.tap(find.text('Stop Run'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      final c = repo.entries.single.content;
      expect(c.isOngoing, isTrue);
      expect(c.end, isNull);
    });

    testWidgets('"Discard changes" undoes [Stop it and start new]: nothing '
        'is stopped and no new timer starts', (tester) async {
      final repo = running();
      await _pump(tester, repo: repo, location: edit);
      await tester.tap(find.text('Restart Run'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stop it and start new'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(repo.entries, hasLength(1));
      expect(repo.entries.single.content.isOngoing, isTrue);
      expect(repo.entries.single.content.end, isNull);
    });
  });

  group('Q-49 conflicts shown on Save', () {
    testWidgets('a duplicate activity says so, saves nothing and keeps the '
        'form', (tester) async {
      final repo = FakeActivitiesRepository()
        ..failWith = const DuplicateActivity(ActivityType.run, null);
      await _pump(tester, repo: repo, location: '/records/activities/new');
      await _save(tester);
      expect(
        find.text('A Run with the same start and end is already saved.'),
        findsOneWidget,
      );
      expect(find.text('Open it'), findsNothing);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(repo.entries, isEmpty);
      expect(find.text('New activity'), findsOneWidget);
    });

    testWidgets('a second running timer of a kind says so; [Open it] opens '
        'the running one', (tester) async {
      final repo = FakeActivitiesRepository(
        initial: [
          _entry(
            'r1',
            content: ActivityInput(
              type: ActivityType.run,
              start: liveAtMinute(362),
              isOngoing: true,
            ),
          ),
        ],
      )..failWith = const ActivityAlreadyRunning('r1', ActivityType.run, null);
      await _pump(tester, repo: repo, location: '/records/activities/new');
      await _save(tester);
      expect(find.text('A Run timer is already running.'), findsOneWidget);
      await tester.tap(find.text('Open it'));
      await tester.pumpAndSettle();
      expect(find.text('banner for r1'), findsOneWidget);
    });

    testWidgets('[OK] leaves the form as it was', (tester) async {
      final repo = FakeActivitiesRepository()
        ..failWith = const ActivityAlreadyRunning('r1', ActivityType.run, null);
      await _pump(tester, repo: repo, location: '/records/activities/new');
      await _save(tester);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('New activity'), findsOneWidget);
    });
  });

  group('WT-A11Y-5D text size 200 % on a 360-wide screen (Q-39)', () {
    // Every section filled, long texts, three attachments with long names.
    FakeActivitiesRepository filled() => FakeActivitiesRepository(
      initial: [
        _entry(
          'a1',
          content: ActivityInput(
            type: ActivityType.other,
            customName: 'A very long custom activity name for the day',
            notes: 'Some notes about the activity. ' * 8,
            start: approx(600, date: '2026-11-16'),
            end: EventTime.bucket(
              localDate: '2026-11-16',
              bucket: TimeBucket.afternoon,
              zone: zone,
            ),
          ),
        ),
      ],
      attachments: {
        'a1': [
          RecordAttachment(
            id: 'x1',
            label: AttachmentLabel.other,
            fileName: 'a-very-long-photo-file-name-of-the-route.jpg',
            mimeType: 'image/jpeg',
            sizeBytes: 3,
            dataMissing: false,
            thumbnailJpeg: jpegBytes(64, 48),
          ),
          const RecordAttachment(
            id: 'x2',
            label: AttachmentLabel.other,
            fileName: 'map-of-the-whole-route.pdf',
            mimeType: 'application/pdf',
            sizeBytes: 3,
            dataMissing: false,
          ),
          const RecordAttachment(
            id: 'x3',
            label: AttachmentLabel.other,
            fileName: 'other.pdf',
            mimeType: 'application/pdf',
            sizeBytes: 3,
            dataMissing: false,
          ),
        ],
      },
    );

    Future<void> scrollTo(WidgetTester tester, Finder target) async {
      for (var i = 0; i < 40 && target.evaluate().isEmpty; i++) {
        await tester.dragFrom(const Offset(4, 500), const Offset(0, -300));
        await tester.pump();
      }
      expect(target, findsOneWidget);
    }

    testWidgets('the form with every section filled has no overflow and '
        'every control is reachable', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await _pump(
        tester,
        repo: filled(),
        location: '/records/activities/a1/edit',
        size: const Size(360, 800),
      );
      await expectAccessible(tester);
      await scrollTo(tester, find.text('Add'));
      expect(tester.takeException(), isNull);
      await scrollTo(tester, find.widgetWithText(TextField, 'Notes'));
      expect(tester.takeException(), isNull);
      expect(find.text('Save'), findsOneWidget);
    });

    testWidgets('the form of a running timer has no overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final repo = FakeActivitiesRepository(
        initial: [
          _entry(
            'a2',
            content: ActivityInput(
              type: ActivityType.run,
              start: liveAtMinute(590),
              isOngoing: true,
            ),
          ),
        ],
      );
      await _pump(
        tester,
        repo: repo,
        location: '/records/activities/a2/edit',
        size: const Size(360, 800),
      );
      await expectAccessible(tester);
      await scrollTo(tester, find.widgetWithText(TextField, 'Notes'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the detail screen has no overflow and its buttons and '
        'sections are reachable', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await _pump(
        tester,
        repo: filled(),
        location: '/records/activities/a1',
        size: const Size(360, 800),
      );
      await expectAccessible(tester);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      await scrollTo(tester, find.text('other.pdf'));
      expect(tester.takeException(), isNull);
    });
  });

  for (final location in ['/records/activities', '/records/activities/new']) {
    testWidgets('WT-A11Y list and new form at 200 % text: $location has no '
        'overflow, tap targets, labels, contrast', (tester) async {
      useTextScale200(tester);
      await _pump(tester, location: location, size: const Size(360, 800));
      await expectAccessible(tester);
    });
  }
}
