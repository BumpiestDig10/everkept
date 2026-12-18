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
import 'package:health_journal/features/attachments/domain/attachment_viewer_result.dart';
import 'package:health_journal/features/attachments/domain/record_attachment.dart';
import 'package:health_journal/features/attachments/providers.dart';
import 'package:health_journal/features/doctor_visits/domain/doctor_visit.dart';
import 'package:health_journal/features/doctor_visits/domain/visit_medicine.dart';
import 'package:health_journal/features/doctor_visits/providers.dart';
import 'package:health_journal/features/doctor_visits/ui/visit_detail_screen.dart';
import 'package:health_journal/features/doctor_visits/ui/visit_form_screen.dart';
import 'package:health_journal/features/doctor_visits/ui/visits_screen.dart';
import 'package:health_journal/features/labels/providers.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/features/symptoms/domain/symptom.dart';
import 'package:health_journal/features/symptoms/providers.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/a11y_checks.dart';
import '../../../helpers/fake_doctor_visits_repository.dart';
import '../../../helpers/fake_labels_repository.dart';
import '../../../helpers/fake_profiles_repository.dart';
import '../../../helpers/fake_symptoms_repository.dart';
import '../../attachments/attachment_test_support.dart';

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

// 10:00 AM on 17 Nov 2026 in Asia/Kolkata.
final DateTime _now = DateTime.utc(2026, 11, 17, 4, 30);

/// What the stub viewer route got and hands back.
class _Viewer {
  Object? extra;
  String? openedId;
  AttachmentViewerResult? result;
}

class _Harness {
  _Harness(this.repo, this.picker, this.viewer);

  final FakeDoctorVisitsRepository repo;
  final FakeAttachmentPicker picker;
  final _Viewer viewer;
}

GoRouter _router(String location, _Viewer viewer) => GoRouter(
  initialLocation: location,
  routes: [
    GoRoute(
      path: '/start',
      builder: (context, state) => const Scaffold(body: Text('start page')),
    ),
    GoRoute(
      path: '/records/visits',
      builder: (context, state) => const VisitsScreen(),
      routes: [
        GoRoute(
          path: 'new',
          builder: (context, state) => const VisitFormScreen(),
        ),
        GoRoute(
          path: ':id',
          builder: (context, state) =>
              VisitDetailScreen(visitId: state.pathParameters['id']!),
          routes: [
            GoRoute(
              path: 'edit',
              builder: (context, state) =>
                  VisitFormScreen(visitId: state.pathParameters['id']),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/records/medicines/new',
      builder: (context, state) => Scaffold(
        body: Column(
          children: [
            Text('medicine form for ${state.uri.queryParameters['visit']}'),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('leave medicine form'),
            ),
          ],
        ),
      ),
    ),
    GoRoute(
      path: '/records/symptoms/:id',
      builder: (context, state) =>
          Scaffold(body: Text('symptom ${state.pathParameters['id']}')),
    ),
    GoRoute(
      path: '/attachments/:id',
      builder: (context, state) {
        viewer.extra = state.extra;
        viewer.openedId = state.pathParameters['id'];
        return Scaffold(
          body: TextButton(
            onPressed: () => context.pop(viewer.result),
            child: const Text('close viewer'),
          ),
        );
      },
    ),
  ],
);

Future<_Harness> _pump(
  WidgetTester tester, {
  FakeDoctorVisitsRepository? repo,
  FakeSymptomsRepository? symptoms,
  String location = '/records/visits',
  AttachmentViewerResult? viewerResult,
  Size size = const Size(360, 3200),
}) async {
  // A tall screen, so the whole (lazy) form and detail are built.
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final visits = repo ?? FakeDoctorVisitsRepository();
  final picker = FakeAttachmentPicker();
  final viewer = _Viewer()..result = viewerResult;
  final service = AttachmentService(
    picker: picker,
    guard: ExternalActivityGuard(),
    clock: FakeClock(_now),
    runner: inlineRunner,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        doctorVisitsRepositoryProvider.overrideWithValue(visits),
        symptomsRepositoryProvider.overrideWithValue(
          symptoms ?? FakeSymptomsRepository(),
        ),
        profilesRepositoryProvider.overrideWithValue(
          FakeProfilesRepository(const [
            Profile(id: 'p1', name: 'Test Person'),
          ]),
        ),
        labelsRepositoryProvider.overrideWithValue(FakeLabelsRepository()),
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
        routerConfig: _router(location, viewer),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _Harness(visits, picker, viewer);
}

DoctorVisit _visit(
  String id, {
  DoctorVisitInput content = const DoctorVisitInput(),
  String profileId = 'p1',
}) => DoctorVisit(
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
  group('WT-VISIT-01 form validation', () {
    testWidgets('a visit with nothing filled in is saved (D-40) and listed '
        'as "not specified"', (tester) async {
      final h = await _pump(tester);
      expect(find.text('No doctor visits yet.'), findsOneWidget);
      await tester.tap(find.byTooltip('Add doctor visit'));
      await tester.pumpAndSettle();
      expect(find.text('New doctor visit'), findsOneWidget);

      await _save(tester);

      expect(h.repo.visits, hasLength(1));
      expect(h.repo.visits.single.content.isEmpty, isTrue);
      expect(h.repo.visits.single.profileId, 'p1');
      // Back on the list.
      expect(find.text('Doctor visit (not specified)'), findsOneWidget);
    });

    testWidgets('a text over its limit shows an error and saves nothing', (
      tester,
    ) async {
      final h = await _pump(tester, location: '/records/visits/new');
      await tester.enterText(_field('Notes'), 'a' * 5001);
      await tester.enterText(_field('What prompted the visit'), 'b' * 2001);
      await _save(tester);

      expect(find.text('This text is too long.'), findsNWidgets(2));
      expect(h.repo.visits, isEmpty);
      expect(find.text('New doctor visit'), findsOneWidget);

      // Fixing the texts lets it save.
      await tester.enterText(_field('Notes'), 'ok');
      await tester.enterText(_field('What prompted the visit'), 'ok too');
      await _save(tester);
      expect(h.repo.visits, hasLength(1));
    });

    testWidgets('a text of only spaces is saved as empty, not as an error', (
      tester,
    ) async {
      final h = await _pump(tester, location: '/records/visits/new');
      await tester.enterText(_field('Notes'), '    ');
      await _save(tester);
      expect(h.repo.visits.single.content.notes, isNull);
    });
  });

  group('WT-VISIT-02 save, edit and attachments', () {
    testWidgets('a filled form is saved and the list shows hospital and '
        'doctor', (tester) async {
      final h = await _pump(tester, location: '/records/visits/new');
      await tester.tap(find.text('Symptoms'));
      await tester.enterText(_field('What prompted the visit'), 'Headache');
      await tester.enterText(_field('Hospital or clinic'), 'City Hospital');
      await tester.enterText(_field('Doctor'), 'Dr. Test');
      await tester.enterText(_field('Notes'), 'Bring the report');
      await tester.pumpAndSettle();
      await _save(tester);

      final c = h.repo.visits.single.content;
      expect(c.reasonType, VisitReasonType.symptoms);
      expect(c.reasonText, 'Headache');
      expect(c.hospitalName, 'City Hospital');
      expect(c.doctorName, 'Dr. Test');
      expect(c.notes, 'Bring the report');
    });

    testWidgets('editing shows the saved values; Save updates the visit', (
      tester,
    ) async {
      final repo = FakeDoctorVisitsRepository(
        initial: [
          _visit(
            'v9',
            content: const DoctorVisitInput(
              reasonType: VisitReasonType.other,
              hospitalName: 'City Hospital',
              notes: 'Old note',
            ),
          ),
        ],
      );
      final h = await _pump(
        tester,
        repo: repo,
        location: '/records/visits/v9/edit',
      );
      expect(find.text('Edit doctor visit'), findsOneWidget);
      expect(find.text('City Hospital'), findsOneWidget);
      expect(find.text('Old note'), findsOneWidget);

      await tester.enterText(_field('Notes'), 'New note');
      await _save(tester);
      final c = h.repo.visits.single.content;
      expect(c.notes, 'New note');
      expect(c.hospitalName, 'City Hospital');
      expect(c.reasonType, VisitReasonType.other);
    });

    testWidgets('leaving with unsaved changes asks "Discard changes?"', (
      tester,
    ) async {
      final h = await _pump(tester, location: '/records/visits/new');
      await tester.enterText(_field('Notes'), 'typed');
      await tester.pump();
      final back = find.byType(BackButton);
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);

      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.text('New doctor visit'), findsOneWidget);

      await tester.tap(back);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(h.repo.visits, isEmpty);
    });

    testWidgets('a photo from the gallery is added with the label Other, the '
        'label menu changes it, and Save hands both over', (tester) async {
      final h = await _pump(tester, location: '/records/visits/new');
      h.picker.next = FakePickedSource('scan.jpg', jpegBytes(64, 48));
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose image'));
      await tester.pumpAndSettle();
      expect(h.picker.calls, ['gallery']);
      expect(find.bySemanticsLabel('Label: Other'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Label: Other'));
      await tester.pumpAndSettle();
      expect(find.text('Report'), findsOneWidget);
      await tester.tap(find.text('Prescription'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Label: Prescription'), findsOneWidget);

      await _save(tester);
      final added = h.repo.lastChanges!.added;
      expect(added, hasLength(1));
      expect(added.single.label, AttachmentLabel.prescription);
      expect(added.single.mimeType, 'image/jpeg');
    });

    testWidgets('removing a new photo asks first and drops it', (tester) async {
      final h = await _pump(tester, location: '/records/visits/new');
      h.picker.next = FakePickedSource('scan.jpg', jpegBytes(64, 48));
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose image'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Remove scan.jpg'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Delete this attachment for good? It is not moved to '
          'Recently deleted.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await _save(tester);
      expect(h.repo.lastChanges!.added, isEmpty);
    });

    testWidgets('a lost photo is recovered when the form opens (EC-ATT-07)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 3200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repo = FakeDoctorVisitsRepository();
      final picker = FakeAttachmentPicker()
        ..lost = FakePickedSource('lost.jpg', jpegBytes(64, 48));
      final service = AttachmentService(
        picker: picker,
        guard: ExternalActivityGuard(),
        clock: FakeClock(_now),
        runner: inlineRunner,
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            doctorVisitsRepositoryProvider.overrideWithValue(repo),
            profilesRepositoryProvider.overrideWithValue(
              FakeProfilesRepository(const [
                Profile(id: 'p1', name: 'Test Person'),
              ]),
            ),
            labelsRepositoryProvider.overrideWithValue(FakeLabelsRepository()),
            clockProvider.overrideWithValue(FakeClock(_now)),
            displayZoneProvider.overrideWith(_FixedZone.new),
            use24HourProvider.overrideWith((ref) => Stream.value(false)),
            attachmentServiceProvider.overrideWithValue(service),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: VisitFormScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(picker.lostCalls, 1);
      expect(find.textContaining('Photo_'), findsOneWidget);
    });

    testWidgets('the viewer result is applied only when the form is saved '
        '(Q-36)', (tester) async {
      const saved = RecordAttachment(
        id: 'a1',
        label: AttachmentLabel.report,
        fileName: 'old.jpg',
        mimeType: 'image/jpeg',
        sizeBytes: 3,
        dataMissing: false,
      );
      Future<_Harness> open(WidgetTester t) async {
        final repo = FakeDoctorVisitsRepository(
          initial: [_visit('v9')],
          attachments: {
            'v9': [saved],
          },
        );
        return _pump(
          t,
          repo: repo,
          location: '/records/visits/v9/edit',
          viewerResult: const AttachmentViewerResult(newName: 'renamed.jpg'),
        );
      }

      // Rename, then leave with "Discard changes": nothing is written.
      var h = await open(tester);
      await tester.tap(find.bySemanticsLabel('Open old.jpg'));
      await tester.pumpAndSettle();
      expect(h.viewer.openedId, 'a1');
      await tester.tap(find.text('close viewer'));
      await tester.pumpAndSettle();
      expect(find.text('renamed.jpg'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(h.repo.lastChanges, isNull);

      // Rename, then Save: the repository gets the new name.
      h = await open(tester);
      await tester.tap(find.bySemanticsLabel('Open old.jpg'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('close viewer'));
      await tester.pumpAndSettle();
      await _save(tester);
      expect(h.repo.lastChanges!.names, {'a1': 'renamed.jpg'});
      expect(h.repo.lastChanges!.removedIds, isEmpty);
    });

    testWidgets('a repository failure shows a friendly message and keeps the '
        'form', (tester) async {
      final h = await _pump(tester, location: '/records/visits/new');
      h.repo.failWith = StateError('disk full');
      await _save(tester);
      expect(
        find.text('Something went wrong. Your data was not changed.'),
        findsOneWidget,
      );
      expect(find.text('New doctor visit'), findsOneWidget);
      expect(h.repo.visits, isEmpty);
    });
  });

  group('WT-VISIT-03 list and detail', () {
    final zone = ZoneRef.iana('Asia/Kolkata');
    DoctorVisit full() => _visit(
      'v1',
      content: DoctorVisitInput(
        reasonType: VisitReasonType.generalCheckup,
        reasonText: 'Yearly check',
        hospitalName: 'City Hospital',
        doctorName: 'Dr. Test',
        notes: 'Fasting',
        start: EventTime.approx(
          localDate: '2026-11-16',
          minute: 600,
          zone: zone,
        ),
      ),
    );

    testWidgets('the list shows the visits of the active profile only, '
        'newest first, with their time', (tester) async {
      final repo = FakeDoctorVisitsRepository(
        initial: [
          full(),
          _visit(
            'v2',
            content: const DoctorVisitInput(doctorName: 'Dr. Second'),
          ),
          _visit(
            'vx',
            profileId: 'other',
            content: const DoctorVisitInput(doctorName: 'Dr. Other'),
          ),
        ],
      );
      await _pump(tester, repo: repo);
      expect(find.text('City Hospital · Dr. Test'), findsOneWidget);
      expect(find.text('Dr. Second'), findsOneWidget);
      expect(find.text('Dr. Other'), findsNothing);
      expect(find.text('~10:00 AM IST'), findsOneWidget);
      // The visit without a time shows when it was entered.
      expect(find.textContaining('Recorded at'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Dr. Second')).dy,
        lessThan(tester.getTopLeft(find.text('City Hospital · Dr. Test')).dy),
      );
    });

    testWidgets('the detail shows every field and an empty medicines list '
        'without crashing', (tester) async {
      final repo = FakeDoctorVisitsRepository(
        initial: [full()],
        attachments: {
          'v1': [
            const RecordAttachment(
              id: 'a1',
              label: AttachmentLabel.report,
              fileName: 'report.pdf',
              mimeType: 'application/pdf',
              sizeBytes: 10,
              dataMissing: false,
            ),
          ],
        },
      );
      final h = await _pump(tester, repo: repo, location: '/records/visits/v1');
      expect(find.text('City Hospital · Dr. Test'), findsOneWidget);
      expect(find.text('General check-up'), findsOneWidget);
      expect(find.text('Yearly check'), findsOneWidget);
      expect(find.text('Fasting'), findsOneWidget);
      expect(find.text('~10:00 AM IST'), findsOneWidget);
      expect(find.text('Medicines prescribed'), findsOneWidget);
      expect(find.text('No medicines linked to this visit.'), findsOneWidget);
      expect(find.text('report.pdf'), findsOneWidget);
      expect(find.text('Report'), findsOneWidget);

      // The attachment opens view-only: no form extra (Q-36).
      await tester.tap(find.text('report.pdf'));
      await tester.pumpAndSettle();
      expect(h.viewer.openedId, 'a1');
      expect(h.viewer.extra, isNull);
    });

    testWidgets('prescribed medicines are listed', (tester) async {
      final repo = FakeDoctorVisitsRepository(
        initial: [full()],
        medicines: {
          'v1': const [
            VisitMedicine(id: 'm1', name: 'Medicine A', strength: '650 mg'),
            VisitMedicine(id: 'm2'),
          ],
        },
      );
      await _pump(tester, repo: repo, location: '/records/visits/v1');
      expect(find.text('Medicine A 650 mg'), findsOneWidget);
      expect(find.text('Unnamed medicine'), findsOneWidget);
    });

    testWidgets('Delete asks first, moves the visit to the bin and goes '
        'back', (tester) async {
      final repo = FakeDoctorVisitsRepository(initial: [full()]);
      await _pump(tester, repo: repo, location: '/records/visits/v1');
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(
        find.text('Move to Recently deleted? You can restore it for 7 days.'),
        findsOneWidget,
      );
      // Cancel keeps it.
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
      expect(repo.deleted, {'v1'});
      expect(find.text('Moved to Recently deleted.'), findsOneWidget);
    });

    testWidgets('a visit that no longer exists says so', (tester) async {
      await _pump(tester, location: '/records/visits/nope');
      expect(find.text('This item no longer exists.'), findsOneWidget);
    });

    testWidgets('[Edit] opens the form with the saved values', (tester) async {
      final repo = FakeDoctorVisitsRepository(initial: [full()]);
      await _pump(tester, repo: repo, location: '/records/visits/v1');
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(find.text('Edit doctor visit'), findsOneWidget);
      expect(find.text('Yearly check'), findsOneWidget);
    });
  });

  group('WT-VISIT-06 [Save and add medicine] (owner Q-44)', () {
    testWidgets('an invalid form shows its error and saves nothing', (
      tester,
    ) async {
      final h = await _pump(tester, location: '/records/visits/new');
      await tester.enterText(_field('What prompted the visit'), 'x' * 2001);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save and add medicine'));
      await tester.pumpAndSettle();
      expect(h.repo.visits, isEmpty);
      expect(find.text('New doctor visit'), findsOneWidget);
      expect(find.textContaining('medicine form for'), findsNothing);
      expect(find.text('This text is too long.'), findsOneWidget);
    });

    testWidgets('a new visit is saved, the Medicine form opens with the visit '
        'and leaving it lands on the visit detail', (tester) async {
      final h = await _pump(
        tester,
        repo: FakeDoctorVisitsRepository(
          medicines: {
            'v1': [const VisitMedicine(id: 'm1', name: 'Medicine D')],
          },
        ),
        location: '/records/visits/new',
      );
      await tester.enterText(_field('Hospital or clinic'), 'City Hospital');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save and add medicine'));
      await tester.pumpAndSettle();
      expect(h.repo.visits.single.content.hospitalName, 'City Hospital');
      expect(find.text('medicine form for v1'), findsOneWidget);

      await tester.tap(find.text('leave medicine form'));
      await tester.pumpAndSettle();
      expect(find.text('Doctor visit'), findsOneWidget);
      expect(find.text('Medicine D 650 mg'), findsNothing);
      expect(find.textContaining('Medicine D'), findsOneWidget);
      expect(find.text('New doctor visit'), findsNothing);
    });

    testWidgets('from [Edit] of a saved visit it saves, opens the Medicine '
        'form and lands on the same detail', (tester) async {
      final repo = FakeDoctorVisitsRepository(
        initial: [
          _visit(
            'v9',
            content: const DoctorVisitInput(hospitalName: 'City Hospital'),
          ),
        ],
      );
      final h = await _pump(tester, repo: repo, location: '/records/visits/v9');
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.enterText(_field('Doctor'), 'Dr. Test');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save and add medicine'));
      await tester.pumpAndSettle();
      expect(h.repo.visits.single.content.doctorName, 'Dr. Test');
      expect(find.text('medicine form for v9'), findsOneWidget);
      await tester.tap(find.text('leave medicine form'));
      await tester.pumpAndSettle();
      expect(find.text('Doctor visit'), findsOneWidget);
      expect(find.text('Edit doctor visit'), findsNothing);
      // One Back from the detail reaches the list: no stray detail page.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Doctor visit'), findsNothing);
    });
  });

  group('WT-VISIT-04 linked symptoms (P5E-T4, Q-39)', () {
    final zone = ZoneRef.iana('Asia/Kolkata');

    SymptomRecord symptom(
      String id,
      String? description, {
      String profileId = 'p1',
      EventTime? start,
    }) => SymptomRecord(
      id: id,
      profileId: profileId,
      content: SymptomInput(description: description, start: start),
      createdUtcMs: 1000,
      updatedUtcMs: 1000,
    );

    FakeSymptomsRepository symptoms() => FakeSymptomsRepository(
      initial: [
        symptom(
          's1',
          'Headache',
          start: EventTime.approx(
            localDate: '2026-11-16',
            minute: 660,
            zone: zone,
          ),
        ),
        symptom('s2', 'Cough'),
        symptom('s3', null),
        symptom('sx', 'Other profile', profileId: 'other'),
      ],
    );

    testWidgets('the form offers the symptoms of the profile only, with their '
        'time; ticking links them and Save keeps the links', (tester) async {
      final h = await _pump(
        tester,
        symptoms: symptoms(),
        location: '/records/visits/new',
      );
      expect(find.text('Linked symptoms'), findsOneWidget);
      expect(find.text('Headache'), findsOneWidget);
      expect(find.text('Cough'), findsOneWidget);
      expect(find.text('Symptom (not described)'), findsOneWidget);
      expect(find.text('Other profile'), findsNothing);
      expect(find.text('~11:00 AM IST'), findsOneWidget);

      await tester.tap(find.text('Headache'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cough'));
      await tester.pumpAndSettle();
      await _save(tester);
      expect(h.repo.visits.single.content.linkedSymptomIds, ['s1', 's2']);
    });

    testWidgets('with no symptoms the form says so', (tester) async {
      final h = await _pump(tester, location: '/records/visits/new');
      expect(find.text('No symptoms to link yet.'), findsOneWidget);
      await _save(tester);
      expect(h.repo.visits.single.content.linkedSymptomIds, isEmpty);
    });

    testWidgets('editing shows the saved links ticked; unticking removes '
        'one', (tester) async {
      final repo = FakeDoctorVisitsRepository(
        initial: [
          _visit(
            'v1',
            content: const DoctorVisitInput(linkedSymptomIds: ['s1', 's2']),
          ),
        ],
      );
      final h = await _pump(
        tester,
        repo: repo,
        symptoms: symptoms(),
        location: '/records/visits/v1/edit',
      );
      expect(
        tester
            .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
            .map((t) => t.value),
        // Newest first: the symptom without a description, Cough, Headache.
        [false, true, true],
      );
      await tester.tap(find.text('Cough'));
      await tester.pumpAndSettle();
      await _save(tester);
      expect(h.repo.visits.single.content.linkedSymptomIds, ['s1']);
    });

    testWidgets('a link to a symptom in Recently deleted stays ticked as '
        '"A symptom in Recently deleted" and is kept (Q-42)', (tester) async {
      final fake = symptoms();
      await fake.softDelete('s2');
      final repo = FakeDoctorVisitsRepository(
        initial: [
          _visit(
            'v1',
            content: const DoctorVisitInput(linkedSymptomIds: ['s1', 's2']),
          ),
        ],
      );
      final h = await _pump(
        tester,
        repo: repo,
        symptoms: fake,
        location: '/records/visits/v1/edit',
      );
      expect(find.text('A symptom in Recently deleted'), findsOneWidget);
      expect(find.text('Cough'), findsNothing);
      await _save(tester);
      expect(h.repo.visits.single.content.linkedSymptomIds, ['s1', 's2']);

      await _pump(
        tester,
        repo: repo,
        symptoms: fake,
        location: '/records/visits/v1/edit',
      );
      await tester.tap(find.text('A symptom in Recently deleted'));
      await tester.pumpAndSettle();
      await _save(tester);
      expect(h.repo.visits.single.content.linkedSymptomIds, ['s1']);
    });

    testWidgets('the detail lists each linked symptom by date and main '
        'symptom; a tap opens it', (tester) async {
      final repo = FakeDoctorVisitsRepository(
        initial: [
          _visit(
            'v1',
            content: const DoctorVisitInput(linkedSymptomIds: ['s1', 's3']),
          ),
        ],
      );
      await _pump(
        tester,
        repo: repo,
        symptoms: symptoms(),
        location: '/records/visits/v1',
      );
      expect(find.text('Linked symptoms'), findsOneWidget);
      expect(find.text('Headache'), findsOneWidget);
      expect(find.text('~11:00 AM IST'), findsOneWidget);
      expect(find.text('Symptom (not described)'), findsOneWidget);
      // The visit itself has no time and shows "Recorded at …" too.
      expect(find.textContaining('Recorded at'), findsNWidgets(2));
      expect(find.text('Cough'), findsNothing);

      await tester.tap(find.text('Headache'));
      await tester.pumpAndSettle();
      expect(find.text('symptom s1'), findsOneWidget);
    });

    testWidgets('a visit with no linked symptoms has no such section', (
      tester,
    ) async {
      final repo = FakeDoctorVisitsRepository(initial: [_visit('v1')]);
      await _pump(
        tester,
        repo: repo,
        symptoms: symptoms(),
        location: '/records/visits/v1',
      );
      expect(find.text('Linked symptoms'), findsNothing);
    });

    testWidgets('a linked symptom in Recently deleted shows as text that '
        'does not open (Q-42)', (tester) async {
      final fake = symptoms();
      await fake.softDelete('s1');
      final repo = FakeDoctorVisitsRepository(
        initial: [
          _visit(
            'v1',
            content: const DoctorVisitInput(linkedSymptomIds: ['s1']),
          ),
        ],
      );
      await _pump(
        tester,
        repo: repo,
        symptoms: fake,
        location: '/records/visits/v1',
      );
      expect(find.text('A symptom in Recently deleted'), findsOneWidget);
      await tester.tap(find.text('A symptom in Recently deleted'));
      await tester.pumpAndSettle();
      expect(find.text('symptom s1'), findsNothing);
      expect(find.text('Linked symptoms'), findsOneWidget);
    });
  });

  group('WT-VISIT-05 a visit in Recently deleted (Q-42)', () {
    testWidgets('the detail says so and has no [Edit] or [Delete]', (
      tester,
    ) async {
      final repo = FakeDoctorVisitsRepository(
        initial: [
          _visit('v1', content: const DoctorVisitInput(hospitalName: 'City')),
        ],
      );
      await repo.softDelete('v1');
      await _pump(tester, repo: repo, location: '/records/visits/v1');
      expect(find.text('This record is in Recently deleted.'), findsOneWidget);
      expect(find.text('City'), findsWidgets);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsNothing);
      expect(find.text('+ Add medicine from this visit'), findsNothing);
    });

    testWidgets('a visit that is not in the bin still has both buttons', (
      tester,
    ) async {
      final repo = FakeDoctorVisitsRepository(initial: [_visit('v1')]);
      await _pump(tester, repo: repo, location: '/records/visits/v1');
      expect(find.text('This record is in Recently deleted.'), findsNothing);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });
  });

  group('WT-A11Y-5A text size 200 % on a 360-wide screen (Q-39)', () {
    final zone = ZoneRef.iana('Asia/Kolkata');

    // Every section filled, long texts, three attachments with long names.
    FakeDoctorVisitsRepository filled() => FakeDoctorVisitsRepository(
      initial: [
        _visit(
          'v1',
          content: DoctorVisitInput(
            reasonType: VisitReasonType.symptoms,
            reasonText: 'A long description of what prompted the visit ' * 3,
            hospitalName: 'City Hospital and Research Centre, North Wing',
            doctorName: 'Dr. Test With A Very Long Name',
            notes: 'Some notes for the doctor. ' * 8,
            start: EventTime.approx(
              localDate: '2026-11-16',
              minute: 600,
              zone: zone,
            ),
            end: EventTime.bucket(
              localDate: '2026-11-16',
              bucket: TimeBucket.afternoon,
              zone: zone,
            ),
          ),
        ),
      ],
      attachments: {
        'v1': [
          RecordAttachment(
            id: 'a1',
            label: AttachmentLabel.report,
            fileName: 'a-very-long-report-file-name-for-the-visit.jpg',
            mimeType: 'image/jpeg',
            sizeBytes: 3,
            dataMissing: false,
            thumbnailJpeg: jpegBytes(64, 48),
          ),
          const RecordAttachment(
            id: 'a2',
            label: AttachmentLabel.prescription,
            fileName: 'prescription-from-the-clinic.pdf',
            mimeType: 'application/pdf',
            sizeBytes: 3,
            dataMissing: false,
          ),
          const RecordAttachment(
            id: 'a3',
            label: AttachmentLabel.other,
            fileName: 'other.pdf',
            mimeType: 'application/pdf',
            sizeBytes: 3,
            dataMissing: false,
          ),
        ],
      },
      medicines: {
        'v1': const [
          VisitMedicine(
            id: 'm1',
            name: 'Medicine A with a long name',
            strength: '650 mg',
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
        location: '/records/visits/v1/edit',
        size: const Size(360, 800),
      );
      await expectAccessible(tester);
      await scrollTo(tester, find.text('Add'));
      expect(tester.takeException(), isNull);
      await scrollTo(tester, find.widgetWithText(TextField, 'Notes'));
      expect(tester.takeException(), isNull);
      expect(find.text('Save'), findsOneWidget);
    });

    testWidgets('the detail screen has no overflow and its buttons and '
        'sections are reachable', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await _pump(
        tester,
        repo: filled(),
        location: '/records/visits/v1',
        size: const Size(360, 800),
      );
      await expectAccessible(tester);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      await scrollTo(tester, find.text('Medicine A with a long name 650 mg'));
      expect(tester.takeException(), isNull);
    });
  });

  for (final location in ['/records/visits', '/records/visits/new']) {
    testWidgets('WT-A11Y list and new form at 200 % text: $location has no '
        'overflow, tap targets, labels, contrast', (tester) async {
      useTextScale200(tester);
      await _pump(tester, location: location, size: const Size(360, 800));
      await expectAccessible(tester);
    });
  }
}
