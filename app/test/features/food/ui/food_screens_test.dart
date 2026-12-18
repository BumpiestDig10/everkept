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
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/food/providers.dart';
import 'package:health_journal/features/food/ui/food_detail_screen.dart';
import 'package:health_journal/features/food/ui/food_form_screen.dart';
import 'package:health_journal/features/food/ui/food_screen.dart';
import 'package:health_journal/features/labels/providers.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/a11y_checks.dart';
import '../../../helpers/fake_food_repository.dart';
import '../../../helpers/fake_labels_repository.dart';
import '../../../helpers/fake_profiles_repository.dart';
import '../../attachments/attachment_test_support.dart';

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

// 10:00 AM on 17 Nov 2026 in Asia/Kolkata.
final DateTime _now = DateTime.utc(2026, 11, 17, 4, 30);

class _Harness {
  _Harness(this.repo, this.picker);

  final FakeFoodRepository repo;
  final FakeAttachmentPicker picker;
}

GoRouter _router(String location) => GoRouter(
  initialLocation: location,
  routes: [
    GoRoute(
      path: '/start',
      builder: (context, state) => const Scaffold(body: Text('start page')),
    ),
    GoRoute(
      path: '/records/food',
      builder: (context, state) => const FoodScreen(),
      routes: [
        GoRoute(
          path: 'new',
          builder: (context, state) => const FoodFormScreen(),
        ),
        GoRoute(
          path: ':id',
          builder: (context, state) =>
              FoodDetailScreen(foodId: state.pathParameters['id']!),
          routes: [
            GoRoute(
              path: 'edit',
              builder: (context, state) =>
                  FoodFormScreen(foodId: state.pathParameters['id']),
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

Future<_Harness> _pump(
  WidgetTester tester, {
  FakeFoodRepository? repo,
  String location = '/records/food',
  Size size = const Size(360, 3200),
}) async {
  // A tall screen, so the whole (lazy) form and detail are built.
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final food = repo ?? FakeFoodRepository();
  final picker = FakeAttachmentPicker();
  final service = AttachmentService(
    picker: picker,
    guard: ExternalActivityGuard(),
    clock: FakeClock(_now),
    runner: inlineRunner,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        foodRepositoryProvider.overrideWithValue(food),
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
        routerConfig: _router(location),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _Harness(food, picker);
}

FoodEntry _entry(
  String id, {
  FoodEntryInput content = const FoodEntryInput(),
  String profileId = 'p1',
}) => FoodEntry(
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

  group('WT-FOOD-01 form', () {
    testWidgets('an entry with nothing filled in is saved (D-40) and listed '
        'as "not specified"', (tester) async {
      final h = await _pump(tester);
      expect(find.text('No food or drink logged yet.'), findsOneWidget);
      await tester.tap(find.byTooltip('Add food or drink'));
      await tester.pumpAndSettle();
      expect(find.text('New food or drink'), findsOneWidget);

      await _save(tester);

      expect(h.repo.entries, hasLength(1));
      expect(h.repo.entries.single.content.isEmpty, isTrue);
      expect(h.repo.entries.single.profileId, 'p1');
      // Back on the list.
      expect(find.text('Food/drink (not specified)'), findsOneWidget);
      expect(find.textContaining('Recorded at'), findsOneWidget);
    });

    testWidgets('a text over its limit shows an error and saves nothing', (
      tester,
    ) async {
      final h = await _pump(tester, location: '/records/food/new');
      await tester.enterText(_field('What'), 'a' * 501);
      await tester.enterText(_field('Quantity'), 'b' * 61);
      await tester.enterText(_field('Notes'), 'c' * 5001);
      await _save(tester);

      expect(find.text('This text is too long.'), findsNWidgets(3));
      expect(h.repo.entries, isEmpty);
      expect(find.text('New food or drink'), findsOneWidget);

      // Fixing the texts lets it save.
      await tester.enterText(_field('What'), 'ok');
      await tester.enterText(_field('Quantity'), 'ok');
      await tester.enterText(_field('Notes'), 'ok');
      await _save(tester);
      expect(h.repo.entries, hasLength(1));
    });

    testWidgets('a text of only spaces is saved as empty, not as an error', (
      tester,
    ) async {
      final h = await _pump(tester, location: '/records/food/new');
      await tester.enterText(_field('What'), '    ');
      await tester.enterText(_field('Notes'), '    ');
      await _save(tester);
      expect(h.repo.entries.single.content.description, isNull);
      expect(h.repo.entries.single.content.notes, isNull);
    });

    testWidgets('a filled form is saved with its category, text and '
        'quantity', (tester) async {
      final h = await _pump(tester, location: '/records/food/new');
      await tester.tap(find.text('Snack'));
      await tester.enterText(_field('What'), 'Biscuits and tea');
      await tester.enterText(_field('Quantity'), '3 biscuits');
      await tester.enterText(_field('Notes'), 'After the walk');
      await tester.pumpAndSettle();
      await _save(tester);

      final c = h.repo.entries.single.content;
      expect(c.category, FoodCategory.snack);
      expect(c.description, 'Biscuits and tea');
      expect(c.quantity, '3 biscuits');
      expect(c.notes, 'After the walk');
      expect(c.start, isNull);
      expect(find.text('Biscuits and tea'), findsOneWidget);
      expect(find.text('Snack'), findsOneWidget);
      expect(find.text('3 biscuits'), findsOneWidget);
    });

    testWidgets('a category chip can be chosen and chosen again to clear it', (
      tester,
    ) async {
      final h = await _pump(tester, location: '/records/food/new');
      await tester.tap(find.text('Drink'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Drink'));
      await tester.pumpAndSettle();
      await _save(tester);
      expect(h.repo.entries.single.content.category, isNull);
    });

    testWidgets('the time fields start as "Not set" and "Starting now" is '
        'not offered', (tester) async {
      await _pump(tester, location: '/records/food/new');
      expect(find.text('Time'), findsOneWidget);
      expect(find.text('End time'), findsOneWidget);
      expect(find.text('Not set'), findsNWidgets(2));
      expect(find.text('Starting now'), findsNothing);
    });

    testWidgets('editing shows the saved values; Save updates the entry', (
      tester,
    ) async {
      final repo = FakeFoodRepository(
        initial: [
          _entry(
            'f9',
            content: FoodEntryInput(
              category: FoodCategory.meal,
              description: 'Dal and rice',
              start: EventTime.approx(
                localDate: '2026-11-17',
                minute: 493,
                zone: zone,
              ),
            ),
          ),
        ],
      );
      final h = await _pump(
        tester,
        repo: repo,
        location: '/records/food/f9/edit',
      );
      expect(find.text('Edit food or drink'), findsOneWidget);
      expect(find.text('Dal and rice'), findsOneWidget);

      await tester.enterText(_field('Quantity'), '1 bowl');
      await _save(tester);
      final c = h.repo.entries.single.content;
      expect(c.quantity, '1 bowl');
      expect(c.description, 'Dal and rice');
      expect(c.category, FoodCategory.meal);
      expect(c.start!.minute, 493);
    });

    testWidgets('leaving with unsaved changes asks "Discard changes?"', (
      tester,
    ) async {
      final h = await _pump(tester, location: '/records/food/new');
      await tester.enterText(_field('Notes'), 'typed');
      await tester.pump();
      final back = find.byType(BackButton);
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);

      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.text('New food or drink'), findsOneWidget);

      await tester.tap(back);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(h.repo.entries, isEmpty);
    });

    testWidgets('a photo from the gallery is added with the label Other and '
        'Save hands it over', (tester) async {
      final h = await _pump(tester, location: '/records/food/new');
      h.picker.next = FakePickedSource('meal.jpg', jpegBytes(64, 48));
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Scan medicine'), findsNothing);
      await tester.tap(find.text('Choose image'));
      await tester.pumpAndSettle();
      // Food has one label choice, so no label button is shown.
      expect(find.bySemanticsLabel('Label: Other'), findsNothing);

      await _save(tester);
      final added = h.repo.lastChanges!.added;
      expect(added, hasLength(1));
      expect(added.single.label, AttachmentLabel.other);
    });

    testWidgets('a failing save keeps the form and shows the generic '
        'message', (tester) async {
      final repo = FakeFoodRepository()..failWith = StateError('disk');
      await _pump(tester, repo: repo, location: '/records/food/new');
      await _save(tester);
      expect(
        find.text('Something went wrong. Your data was not changed.'),
        findsOneWidget,
      );
      expect(find.text('New food or drink'), findsOneWidget);
    });
  });

  group('WT-FOOD-02 list and detail', () {
    FoodEntry full() => _entry(
      'f1',
      content: FoodEntryInput(
        category: FoodCategory.drink,
        description: 'Coffee',
        quantity: '1 cup',
        notes: 'No sugar',
        start: EventTime.approx(
          localDate: '2026-11-17',
          minute: 490,
          zone: zone,
        ),
        end: EventTime.bucket(
          localDate: '2026-11-17',
          bucket: TimeBucket.morning,
          zone: zone,
        ),
      ),
    );

    testWidgets('the list is newest first, shows the time, category and '
        'quantity, and opens the detail', (tester) async {
      final repo = FakeFoodRepository(
        initial: [
          full(),
          _entry('f2', content: const FoodEntryInput(description: 'Lunch')),
        ],
      );
      await _pump(tester, repo: repo);
      final titles = tester
          .widgetList<ListTile>(find.byType(ListTile))
          .map((t) => (t.title! as Text).data)
          .toList();
      expect(titles, ['Lunch', 'Coffee']);
      expect(find.text('~8:10 AM IST'), findsOneWidget);
      expect(find.text('Drink'), findsOneWidget);
      expect(find.text('1 cup'), findsOneWidget);

      await tester.tap(find.text('Coffee'));
      await tester.pumpAndSettle();
      expect(find.text('Food & drink'), findsOneWidget);
      expect(find.text('No sugar'), findsOneWidget);
    });

    testWidgets('an entry with no time shows "Recorded at …" in the list', (
      tester,
    ) async {
      final repo = FakeFoodRepository(initial: [_entry('f1')]);
      await _pump(tester, repo: repo);
      expect(find.text('Food/drink (not specified)'), findsOneWidget);
      expect(find.textContaining('Recorded at'), findsOneWidget);
    });

    testWidgets('the detail shows every field', (tester) async {
      final repo = FakeFoodRepository(initial: [full()]);
      await _pump(tester, repo: repo, location: '/records/food/f1');
      expect(find.text('Coffee'), findsOneWidget);
      expect(find.text('~8:10 AM IST'), findsOneWidget);
      expect(find.textContaining('sometime in the morning'), findsOneWidget);
      expect(find.text('Drink'), findsOneWidget);
      expect(find.text('1 cup'), findsOneWidget);
      expect(find.text('No sugar'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('the detail lists its attachments and a tap opens the '
        'viewer', (tester) async {
      final repo = FakeFoodRepository(
        initial: [full()],
        attachments: {
          'f1': [
            const RecordAttachment(
              id: 'a1',
              label: AttachmentLabel.other,
              fileName: 'plate.pdf',
              mimeType: 'application/pdf',
              sizeBytes: 3,
              dataMissing: false,
            ),
          ],
        },
      );
      await _pump(tester, repo: repo, location: '/records/food/f1');
      expect(find.text('Attachments'), findsOneWidget);
      await tester.tap(find.text('plate.pdf'));
      await tester.pumpAndSettle();
      expect(find.text('viewer a1'), findsOneWidget);
    });

    testWidgets('Delete asks first, moves the entry to the bin and goes '
        'back', (tester) async {
      final repo = FakeFoodRepository(initial: [full()]);
      await _pump(tester, repo: repo, location: '/records/food/f1');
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
      expect(repo.deleted, {'f1'});
      expect(find.text('Moved to Recently deleted.'), findsOneWidget);
    });

    testWidgets('an entry that no longer exists says so', (tester) async {
      await _pump(tester, location: '/records/food/nope');
      expect(find.text('This item no longer exists.'), findsOneWidget);
    });

    testWidgets('[Edit] opens the form with the saved values', (tester) async {
      final repo = FakeFoodRepository(initial: [full()]);
      await _pump(tester, repo: repo, location: '/records/food/f1');
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(find.text('Edit food or drink'), findsOneWidget);
      expect(find.text('Coffee'), findsOneWidget);
    });

    testWidgets('an entry in Recently deleted says so and has no [Edit] or '
        '[Delete] (Q-42)', (tester) async {
      final repo = FakeFoodRepository(initial: [full()]);
      await repo.softDelete('f1');
      await _pump(tester, repo: repo, location: '/records/food/f1');
      expect(find.text('This record is in Recently deleted.'), findsOneWidget);
      expect(find.text('Coffee'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsNothing);
    });
  });

  group('WT-A11Y-5C text size 200 % on a 360-wide screen (Q-39)', () {
    // Every section filled, long texts, three attachments with long names.
    FakeFoodRepository filled() => FakeFoodRepository(
      initial: [
        _entry(
          'f1',
          content: FoodEntryInput(
            category: FoodCategory.meal,
            description: 'A long description of a big family meal ' * 4,
            quantity: 'A very large portion for everyone',
            notes: 'Some notes about the meal. ' * 8,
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
        'f1': [
          RecordAttachment(
            id: 'a1',
            label: AttachmentLabel.other,
            fileName: 'a-very-long-photo-file-name-of-the-meal.jpg',
            mimeType: 'image/jpeg',
            sizeBytes: 3,
            dataMissing: false,
            thumbnailJpeg: jpegBytes(64, 48),
          ),
          const RecordAttachment(
            id: 'a2',
            label: AttachmentLabel.other,
            fileName: 'menu-from-the-restaurant.pdf',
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
        location: '/records/food/f1/edit',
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
        location: '/records/food/f1',
        size: const Size(360, 800),
      );
      await expectAccessible(tester);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      await expectAccessible(tester);
      await scrollTo(tester, find.text('other.pdf'));
      expect(tester.takeException(), isNull);
    });
  });

  for (final location in ['/records/food', '/records/food/new']) {
    testWidgets('WT-A11Y list and new form at 200 % text: $location has no '
        'overflow, tap targets, labels, contrast', (tester) async {
      useTextScale200(tester);
      await _pump(tester, location: location, size: const Size(360, 800));
      await expectAccessible(tester);
    });
  }

  testWidgets('WT-A11Y-DARK in dark mode: the food form keeps the text '
      'contrast and the tap targets', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await _pump(tester, location: '/records/food/new');
    await expectAccessible(tester);
  });
}
