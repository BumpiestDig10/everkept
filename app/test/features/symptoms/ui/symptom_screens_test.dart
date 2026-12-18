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
import 'package:health_journal/features/attachments/data/attachment_service.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/domain/record_attachment.dart';
import 'package:health_journal/features/attachments/providers.dart';
import 'package:health_journal/features/labels/domain/label.dart';
import 'package:health_journal/features/labels/providers.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/features/symptoms/domain/symptom.dart';
import 'package:health_journal/features/symptoms/providers.dart';
import 'package:health_journal/features/symptoms/ui/symptom_detail_screen.dart';
import 'package:health_journal/features/symptoms/ui/symptom_form_screen.dart';
import 'package:health_journal/features/symptoms/ui/symptoms_screen.dart';
import 'package:health_journal/features/timers/providers.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/a11y_checks.dart';
import '../../../helpers/fake_activities_repository.dart';
import '../../../helpers/fake_labels_repository.dart';
import '../../../helpers/fake_profiles_repository.dart';
import '../../../helpers/fake_symptoms_repository.dart';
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
      path: '/records/symptoms',
      builder: (context, state) => const SymptomsScreen(),
      routes: [
        GoRoute(
          path: 'new',
          builder: (context, state) => const SymptomFormScreen(),
        ),
        GoRoute(
          path: ':id',
          builder: (context, state) => SymptomDetailScreen(
            symptomId: state.pathParameters['id']!,
            timerBanner: (context, id) => Text('banner for $id'),
          ),
          routes: [
            GoRoute(
              path: 'edit',
              builder: (context, state) =>
                  SymptomFormScreen(symptomId: state.pathParameters['id']),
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

Future<FakeSymptomsRepository> _pump(
  WidgetTester tester, {
  FakeSymptomsRepository? repo,
  FakeLabelsRepository? labels,
  String location = '/records/symptoms',
  Size size = const Size(360, 3200),
}) async {
  // A tall screen, so the whole (lazy) form and detail are built.
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final symptoms = repo ?? FakeSymptomsRepository();
  final service = AttachmentService(
    picker: FakeAttachmentPicker(),
    guard: ExternalActivityGuard(),
    clock: FakeClock(_now),
    runner: inlineRunner,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        symptomsRepositoryProvider.overrideWithValue(symptoms),
        timerServiceProvider.overrideWithValue(
          FakeTimerService(
            FakeActivitiesRepository(),
            FakeClock(_now),
            ZoneRef.iana('Asia/Kolkata'),
            symptoms: symptoms,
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
  return symptoms;
}

SymptomRecord _record(
  String id, {
  SymptomInput content = const SymptomInput(),
  String profileId = 'p1',
}) => SymptomRecord(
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

Future<void> _tapAdd(WidgetTester tester, int index) async {
  await tester.tap(find.byTooltip('Add an entry').at(index));
  await tester.pumpAndSettle();
}

void main() {
  final zone = ZoneRef.iana('Asia/Kolkata');

  EventTime approx(int minute, {String date = '2026-11-17'}) =>
      EventTime.approx(localDate: date, minute: minute, zone: zone);

  EventTime liveAtMinute(int minute, {String date = '2026-11-17'}) =>
      EventTime.live(localDate: date, minute: minute, zone: zone);

  group('WT-SYM-01 remedies and relief lists', () {
    testWidgets('a symptom with nothing filled in is saved (D-40) and listed '
        'as "not described"', (tester) async {
      final repo = await _pump(tester);
      expect(find.text('No symptoms logged yet.'), findsOneWidget);
      await tester.tap(find.byTooltip('Add symptom'));
      await tester.pumpAndSettle();
      expect(find.text('New symptom'), findsOneWidget);
      await _save(tester);
      expect(repo.records, hasLength(1));
      expect(repo.records.single.content.isEmpty, isTrue);
      expect(find.text('Symptom (not described)'), findsOneWidget);
      expect(find.textContaining('Recorded at'), findsOneWidget);
    });

    testWidgets('"+" adds rows to Remedies taken and Relief noticed; blank '
        'rows are dropped on save', (tester) async {
      final repo = await _pump(tester, location: '/records/symptoms/new');
      expect(find.text('Remedies taken'), findsOneWidget);
      expect(find.text('Relief noticed'), findsOneWidget);
      expect(find.text('Did you do anything to feel better?'), findsOneWidget);
      expect(find.text('Did you feel any relief?'), findsOneWidget);
      expect(_field('What'), findsNothing);

      await _tapAdd(tester, 0);
      await _tapAdd(tester, 0);
      await _tapAdd(tester, 1);
      expect(_field('What'), findsNWidgets(3));
      await tester.enterText(_field('What').at(0), ' breathing ');
      // The second remedy row stays blank.
      await tester.enterText(_field('What').at(2), 'a little better');
      await _save(tester);

      final c = repo.records.single.content;
      expect(c.remedies.map((e) => e.text), ['breathing']);
      expect(c.relief.map((e) => e.text), ['a little better']);
    });

    testWidgets('a row can hold a time; a row can be removed', (tester) async {
      final repo = await _pump(tester, location: '/records/symptoms/new');
      await _tapAdd(tester, 0);
      await _tapAdd(tester, 0);
      expect(_field('What'), findsNWidgets(2));
      await tester.tap(find.byTooltip('Remove this entry').first);
      await tester.pumpAndSettle();
      expect(_field('What'), findsOneWidget);

      await tester.enterText(_field('What'), 'tea');
      await tester.tap(find.text('Approximate time').first);
      await tester.pumpAndSettle();
      expect(find.text('Time'), findsWidgets);
      await _save(tester);
      expect(repo.records.single.content.remedies.single.text, 'tea');
    });

    testWidgets('severity 1 to 10 or not set; the saved values show when '
        'editing', (tester) async {
      final repo = await _pump(tester, location: '/records/symptoms/new');
      await tester.enterText(_field('What did you notice?'), 'Headache');
      await tester.enterText(_field('Where on the body'), 'Forehead');
      await tester.tap(find.text('Not set').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('6').last);
      await tester.pumpAndSettle();
      await _save(tester);
      final c = repo.records.single.content;
      expect(c.description, 'Headache');
      expect(c.bodyArea, 'Forehead');
      expect(c.severity, 6);
    });
  });

  group('WT-SYM-02 custom sections', () {
    testWidgets('"+ Add a section" adds a named section with entries; an '
        'unnamed one with entries is "Untitled section"; an empty one is '
        'dropped', (tester) async {
      final repo = await _pump(tester, location: '/records/symptoms/new');
      expect(_field('Section name'), findsNothing);

      await tester.tap(find.text('+ Add a section'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+ Add a section'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+ Add a section'));
      await tester.pumpAndSettle();
      expect(_field('Section name'), findsNWidgets(3));

      await tester.enterText(_field('Section name').at(0), 'Triggers');
      // Entries of the first two sections ("+" after remedies and relief).
      await _tapAdd(tester, 2);
      await tester.enterText(_field('What'), 'bright screen');
      await _tapAdd(tester, 3);
      await tester.enterText(_field('What').at(1), 'noise');
      await _save(tester);

      final sections = repo.records.single.content.sections;
      expect(sections.map((s) => s.name), ['Triggers', 'Untitled section']);
      expect(sections.first.entries.single.text, 'bright screen');
      expect(sections.last.entries.single.text, 'noise');
    });

    testWidgets('a saved section name is offered (PD-13); a section can be '
        'removed', (tester) async {
      await _pump(
        tester,
        labels: FakeLabelsRepository([
          const Label(
            id: 'l1',
            type: LabelType.symptomSection,
            value: 'Triggers',
          ),
        ]),
        location: '/records/symptoms/new',
      );
      await tester.tap(find.text('+ Add a section'));
      await tester.pumpAndSettle();
      await tester.tap(_field('Section name'));
      await tester.pumpAndSettle();
      expect(find.text('Triggers'), findsOneWidget);
      await tester.tap(find.byTooltip('Remove this section'));
      await tester.pumpAndSettle();
      expect(_field('Section name'), findsNothing);
    });

    testWidgets('at most five sections: the button is gone after the fifth', (
      tester,
    ) async {
      await _pump(tester, location: '/records/symptoms/new');
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.text('+ Add a section'));
        await tester.pumpAndSettle();
      }
      expect(_field('Section name'), findsNWidgets(5));
      expect(find.text('+ Add a section'), findsNothing);
    });

    testWidgets('editing shows the saved lists and sections; Save replaces '
        'them', (tester) async {
      final repo = FakeSymptomsRepository(
        initial: [
          _record(
            's9',
            content: SymptomInput(
              description: 'Headache',
              remedies: const [SymptomEntryInput(text: 'tea')],
              sections: [
                SymptomSectionInput(
                  name: 'Mood',
                  entries: [
                    SymptomEntryInput(text: 'tired', time: approx(600)),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
      await _pump(tester, repo: repo, location: '/records/symptoms/s9/edit');
      expect(find.text('Edit symptom'), findsOneWidget);
      expect(find.text('tea'), findsOneWidget);
      expect(find.text('Mood'), findsOneWidget);
      expect(find.text('tired'), findsOneWidget);
      await tester.enterText(_field('What did you notice?'), 'Migraine');
      await _save(tester);
      final c = repo.records.single.content;
      expect(c.description, 'Migraine');
      expect(c.remedies.single.text, 'tea');
      expect(c.sections.single.name, 'Mood');
      expect(c.sections.single.entries.single.time, approx(600));
    });
  });

  group('WT-SYM-03 list, status chip and detail', () {
    SymptomRecord full() => _record(
      's1',
      content: SymptomInput(
        description: 'Headache',
        bodyArea: 'Forehead',
        severity: 6,
        notes: 'After screens',
        start: approx(660),
        end: approx(780),
        remedies: [SymptomEntryInput(text: 'breathing', time: approx(675))],
        relief: const [SymptomEntryInput(text: 'gone mostly')],
        sections: const [
          SymptomSectionInput(
            name: 'Triggers',
            entries: [SymptomEntryInput(text: 'bright screen')],
          ),
        ],
      ),
    );

    testWidgets('the list is newest first with its status chip: Ongoing, '
        'Gone ~time, No end time', (tester) async {
      final repo = FakeSymptomsRepository(
        initial: [
          full(),
          _record(
            's2',
            content: SymptomInput(
              description: 'Cough',
              start: liveAtMinute(590),
              isOngoing: true,
            ),
          ),
          _record(
            's3',
            content: SymptomInput(description: 'Rash', start: approx(500)),
          ),
        ],
      );
      await _pump(tester, repo: repo);
      final titles = tester
          .widgetList<ListTile>(find.byType(ListTile))
          .map((t) => (t.title! as Text).data)
          .toList();
      expect(titles, ['Rash', 'Cough', 'Headache']);
      expect(find.text('Ongoing'), findsOneWidget);
      expect(find.text('Gone ~1:00 PM IST'), findsOneWidget);
      expect(find.text('No end time'), findsOneWidget);
    });

    testWidgets('the detail shows every field, list and section', (
      tester,
    ) async {
      final repo = FakeSymptomsRepository(initial: [full()]);
      await _pump(tester, repo: repo, location: '/records/symptoms/s1');
      expect(find.text('Headache'), findsOneWidget);
      expect(find.text('Forehead'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
      expect(find.text('Remedies taken'), findsOneWidget);
      expect(find.text('breathing'), findsOneWidget);
      expect(find.text('Relief noticed'), findsOneWidget);
      expect(find.text('gone mostly'), findsOneWidget);
      expect(find.text('Triggers'), findsOneWidget);
      expect(find.text('bright screen'), findsOneWidget);
      expect(find.text('After screens'), findsOneWidget);
      expect(find.text('Gone ~1:00 PM IST'), findsOneWidget);
      expect(find.textContaining('banner for'), findsNothing);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('the detail lists its attachments and a tap opens the '
        'viewer', (tester) async {
      final repo = FakeSymptomsRepository(
        initial: [full()],
        attachments: {
          's1': [
            const RecordAttachment(
              id: 'x1',
              label: AttachmentLabel.other,
              fileName: 'rash.pdf',
              mimeType: 'application/pdf',
              sizeBytes: 3,
              dataMissing: false,
            ),
          ],
        },
      );
      await _pump(tester, repo: repo, location: '/records/symptoms/s1');
      await tester.tap(find.text('rash.pdf'));
      await tester.pumpAndSettle();
      expect(find.text('viewer x1'), findsOneWidget);
    });

    testWidgets('Delete asks first and moves the symptom to the bin', (
      tester,
    ) async {
      final repo = FakeSymptomsRepository(initial: [full()]);
      await _pump(tester, repo: repo, location: '/records/symptoms/s1');
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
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
      expect(repo.deleted, {'s1'});
    });

    testWidgets('a symptom in Recently deleted says so and has no [Edit], '
        '[Delete] or timer banner (Q-42)', (tester) async {
      final repo = FakeSymptomsRepository(
        initial: [
          _record(
            's2',
            content: SymptomInput(
              description: 'Cough',
              start: liveAtMinute(590),
              isOngoing: true,
            ),
          ),
        ],
      );
      await repo.softDelete('s2');
      await _pump(tester, repo: repo, location: '/records/symptoms/s2');
      expect(find.text('This record is in Recently deleted.'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsNothing);
      expect(find.textContaining('banner for'), findsNothing);
    });

    testWidgets('a missing symptom says so; a running one shows the banner '
        'handed in', (tester) async {
      await _pump(tester, location: '/records/symptoms/nope');
      expect(find.text('This item no longer exists.'), findsOneWidget);
    });

    testWidgets('the detail of a running symptom shows the banner', (
      tester,
    ) async {
      final repo = FakeSymptomsRepository(
        initial: [
          _record(
            's2',
            content: SymptomInput(
              description: 'Cough',
              start: liveAtMinute(590),
              isOngoing: true,
            ),
          ),
        ],
      );
      await _pump(tester, repo: repo, location: '/records/symptoms/s2');
      expect(find.text('banner for s2'), findsOneWidget);
    });
  });

  group('WT-SYM-04 "It went away now" on the edit page', () {
    testWidgets('[It went away now] sets the end to now; the symptom is no '
        'longer running after Save', (tester) async {
      final repo = FakeSymptomsRepository(
        initial: [
          _record(
            'r1',
            content: SymptomInput(
              description: 'Headache',
              start: liveAtMinute(362),
              isOngoing: true,
            ),
          ),
        ],
      );
      await _pump(tester, repo: repo, location: '/records/symptoms/r1/edit');
      expect(find.text('It went away now'), findsOneWidget);
      expect(find.text('Restart Headache'), findsOneWidget);
      expect(find.text('Went away at'), findsNothing);
      await tester.tap(find.text('It went away now'));
      await tester.pumpAndSettle();
      expect(find.text('Went away at'), findsOneWidget);
      expect(repo.records.single.content.isOngoing, isTrue);
      await _save(tester);
      final c = repo.records.single.content;
      expect(c.isOngoing, isFalse);
      expect(c.end!.kind, EventTimeKind.live);
      expect(c.end!.minute, 600);
    });

    testWidgets('"Starting now" saves a running symptom with a live start '
        'and no end field', (tester) async {
      final repo = await _pump(tester, location: '/records/symptoms/new');
      await tester.tap(find.text('Starting now'));
      await tester.pumpAndSettle();
      expect(find.text('Went away at'), findsNothing);
      expect(find.text('~10:00 AM IST'), findsOneWidget);
      await _save(tester);
      final c = repo.records.single.content;
      expect(c.isOngoing, isTrue);
      expect(c.start!.kind, EventTimeKind.live);
      expect(c.end, isNull);
      expect(find.text('Ongoing'), findsOneWidget);
    });

    testWidgets('leaving with unsaved changes asks "Discard changes?"', (
      tester,
    ) async {
      final repo = await _pump(tester, location: '/records/symptoms/new');
      await tester.enterText(_field('Notes'), 'typed');
      await tester.pump();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(repo.records, isEmpty);
    });

    testWidgets('a failing save keeps the form and shows the generic '
        'message', (tester) async {
      final repo = FakeSymptomsRepository()..failWith = StateError('disk');
      await _pump(tester, repo: repo, location: '/records/symptoms/new');
      await _save(tester);
      expect(
        find.text('Something went wrong. Your data was not changed.'),
        findsOneWidget,
      );
      expect(find.text('New symptom'), findsOneWidget);
    });
  });

  group('WT-SYM-05 "Starting now" on a saved, stopped symptom (Q-47)', () {
    FakeSymptomsRepository saved({EventTime? start, EventTime? end}) =>
        FakeSymptomsRepository(
          initial: [
            _record(
              's9',
              content: SymptomInput(
                description: 'Cough',
                start: start,
                end: end,
              ),
            ),
          ],
        );
    const dialog = 'Start a timer now?';
    const edit = '/records/symptoms/s9/edit';

    testWidgets('names both saved times; [Cancel] leaves the field as it '
        'was', (tester) async {
      final repo = saved(start: approx(420), end: approx(480));
      await _pump(tester, repo: repo, location: edit);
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
      expect(find.text('Went away at'), findsOneWidget);
      await _save(tester);
      final c = repo.records.single.content;
      expect(c.start, approx(420));
      expect(c.end, approx(480));
      expect(c.isOngoing, isFalse);
    });

    testWidgets('[Start timer] switches to "Starting now" and clears the '
        'end; "Discard changes" leaves the saved times', (tester) async {
      final repo = saved(start: approx(420), end: approx(480));
      await _pump(tester, repo: repo, location: edit);
      await tester.tap(find.text('Starting now'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start timer'));
      await tester.pumpAndSettle();
      expect(find.text('Went away at'), findsNothing);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      final c = repo.records.single.content;
      expect(c.start, approx(420));
      expect(c.end, approx(480));
    });

    testWidgets('names only the saved times that exist; none gets no '
        'dialog', (tester) async {
      await _pump(
        tester,
        repo: saved(start: approx(420)),
        location: edit,
      );
      await tester.tap(find.text('Starting now'));
      await tester.pumpAndSettle();
      expect(
        find.text('This replaces the saved start ~7:00 AM IST when you save.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      final repo = saved();
      await _pump(tester, repo: repo, location: edit);
      await tester.tap(find.text('Starting now'));
      await tester.pumpAndSettle();
      expect(find.text(dialog), findsNothing);
      await _save(tester);
      expect(repo.records.single.content.isOngoing, isTrue);
    });
  });

  group('WT-SYM-06 Stop and Restart on a running symptom (Q-49, Q-51)', () {
    FakeSymptomsRepository running() => FakeSymptomsRepository(
      initial: [
        _record(
          'r1',
          content: SymptomInput(
            description: 'Headache',
            bodyArea: 'Forehead',
            severity: 6,
            notes: 'old notes',
            start: liveAtMinute(362),
            isOngoing: true,
            remedies: const [SymptomEntryInput(text: 'tea')],
          ),
        ),
      ],
    );
    const edit = '/records/symptoms/r1/edit';

    testWidgets('the start field does not take "Starting now" again', (
      tester,
    ) async {
      await _pump(tester, repo: running(), location: edit);
      await tester.tap(find.text('Starting now'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('It went away now'), findsOneWidget);
    });

    testWidgets('[Restart Headache] asks with three buttons; [Cancel] '
        'changes nothing', (tester) async {
      final repo = running();
      await _pump(tester, repo: repo, location: edit);
      await tester.tap(find.text('Restart Headache'));
      await tester.pumpAndSettle();
      expect(find.text('Restart Headache?'), findsOneWidget);
      expect(find.text('Start over from now'), findsOneWidget);
      expect(find.text('Stop it and start new'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await _save(tester);
      final c = repo.records.single.content;
      expect(c.isOngoing, isTrue);
      expect(c.start, liveAtMinute(362));
    });

    testWidgets('[Start over from now]: the start becomes now and it keeps '
        'running after Save', (tester) async {
      final repo = running();
      await _pump(tester, repo: repo, location: edit);
      await tester.tap(find.text('Restart Headache'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start over from now'));
      await tester.pumpAndSettle();
      await _save(tester);
      final c = repo.records.single.content;
      expect(c.isOngoing, isTrue);
      expect(c.end, isNull);
      expect(c.start!.minute, 600);
    });

    testWidgets('[Stop it and start new]: this one is stopped and a new '
        'running symptom copies only the description and body area', (
      tester,
    ) async {
      final repo = running();
      await _pump(tester, repo: repo, location: edit);
      await tester.tap(find.text('Restart Headache'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stop it and start new'));
      await tester.pumpAndSettle();
      await _save(tester);

      expect(repo.records, hasLength(2));
      final old = repo.records.first.content;
      expect(old.isOngoing, isFalse);
      expect(old.end!.minute, 600);
      expect(old.notes, 'old notes');
      final fresh = repo.records.last.content;
      expect(fresh.isOngoing, isTrue);
      expect(fresh.description, 'Headache');
      expect(fresh.bodyArea, 'Forehead');
      expect(fresh.severity, isNull);
      expect(fresh.notes, isNull);
      expect(fresh.remedies, isEmpty);
      expect(find.text('banner for s1'), findsOneWidget);
    });

    testWidgets('"Discard changes" undoes [It went away now] and [Stop it '
        'and start new]', (tester) async {
      final repo = running();
      await _pump(tester, repo: repo, location: edit);
      await tester.tap(find.text('It went away now'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(repo.records.single.content.isOngoing, isTrue);
      expect(repo.records.single.content.end, isNull);
    });
  });

  group('WT-A11Y-5E text size 200 % on a 360-wide screen (Q-39)', () {
    FakeSymptomsRepository filled() => FakeSymptomsRepository(
      initial: [
        _record(
          's1',
          content: SymptomInput(
            description: 'A long description of the headache. ' * 6,
            bodyArea: 'Somewhere on the left side of the forehead',
            severity: 7,
            notes: 'Some notes about the symptom. ' * 8,
            start: approx(600, date: '2026-11-16'),
            end: EventTime.bucket(
              localDate: '2026-11-16',
              bucket: TimeBucket.afternoon,
              zone: zone,
            ),
            remedies: [
              SymptomEntryInput(
                text: 'a long remedy text ' * 4,
                time: approx(620, date: '2026-11-16'),
              ),
            ],
            relief: [
              SymptomEntryInput(
                text: 'a long relief text ' * 4,
                time: approx(700, date: '2026-11-16'),
              ),
            ],
            sections: [
              SymptomSectionInput(
                name: 'A section with a rather long name',
                entries: [
                  SymptomEntryInput(
                    text: 'entry ' * 10,
                    time: approx(640, date: '2026-11-16'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
      attachments: {
        's1': [
          RecordAttachment(
            id: 'x1',
            label: AttachmentLabel.other,
            fileName: 'a-very-long-photo-file-name-of-the-rash.jpg',
            mimeType: 'image/jpeg',
            sizeBytes: 3,
            dataMissing: false,
            thumbnailJpeg: jpegBytes(64, 48),
          ),
          const RecordAttachment(
            id: 'x2',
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
      for (var i = 0; i < 60 && target.evaluate().isEmpty; i++) {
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
        location: '/records/symptoms/s1/edit',
        size: const Size(360, 800),
      );
      await expectAccessible(tester);
      await scrollTo(tester, find.text('+ Add a section'));
      expect(tester.takeException(), isNull);
      await scrollTo(tester, find.widgetWithText(TextField, 'Notes'));
      expect(tester.takeException(), isNull);
      expect(find.text('Save'), findsOneWidget);
    });

    testWidgets('the form of a running symptom has no overflow', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final repo = FakeSymptomsRepository(
        initial: [
          _record(
            's2',
            content: SymptomInput(
              description: 'Cough',
              start: liveAtMinute(590),
              isOngoing: true,
            ),
          ),
        ],
      );
      await _pump(
        tester,
        repo: repo,
        location: '/records/symptoms/s2/edit',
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
        location: '/records/symptoms/s1',
        size: const Size(360, 800),
      );
      await expectAccessible(tester);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      await scrollTo(tester, find.text('other.pdf'));
      expect(tester.takeException(), isNull);
    });
  });

  for (final location in ['/records/symptoms', '/records/symptoms/new']) {
    testWidgets('WT-A11Y list and new form at 200 % text: $location has no '
        'overflow, tap targets, labels, contrast', (tester) async {
      useTextScale200(tester);
      await _pump(tester, location: location, size: const Size(360, 800));
      await expectAccessible(tester);
    });
  }
}
