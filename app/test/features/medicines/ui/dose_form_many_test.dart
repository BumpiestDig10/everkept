import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/core/security/external_activity_guard.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/attachments/data/attachment_service.dart';
import 'package:health_journal/features/attachments/providers.dart';
import 'package:health_journal/features/labels/providers.dart';
import 'package:health_journal/features/medicines/domain/medicine.dart';
import 'package:health_journal/features/medicines/providers.dart';
import 'package:health_journal/features/medicines/ui/dose_form_screen.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_labels_repository.dart';
import '../../../helpers/fake_medicines_repository.dart';
import '../../../helpers/fake_profiles_repository.dart';
import '../../attachments/attachment_test_support.dart';

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

final DateTime _now = DateTime.utc(2026, 11, 17, 4, 30);

Medicine _medicine(String id, String name) => Medicine(
  id: id,
  profileId: 'p1',
  content: MedicineInput(name: name, strength: '650 mg'),
  createdUtcMs: 1000,
  updatedUtcMs: 1000,
);

/// The Log a dose route of a medicine reminder made in Reminders (Q-86): one
/// item for every `medicine` parameter.
void main() {
  testWidgets('UT-REM-19 the dose form opens with one item per medicine of '
      'the route and the time now', (tester) async {
    tester.view.physicalSize = const Size(360, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final meds = FakeMedicinesRepository(
      initial: [_medicine('m1', 'Medicine A'), _medicine('m2', 'Medicine B')],
    );
    final doses = FakeDosesRepository(
      medicines: meds,
      medicineNames: const {
        'm1': 'Medicine A 650 mg',
        'm2': 'Medicine B 650 mg',
      },
    );
    final router = GoRouter(
      initialLocation: '/start',
      routes: [
        GoRoute(
          path: '/start',
          builder: (context, state) => const Scaffold(body: Text('start')),
        ),
        GoRoute(
          path: '/records/doses/new',
          builder: (context, state) => DoseFormScreen(
            medicineIds: state.uri.queryParametersAll['medicine'] ?? const [],
            now: state.uri.queryParameters['now'] == '1',
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          medicinesRepositoryProvider.overrideWithValue(meds),
          dosesRepositoryProvider.overrideWithValue(doses),
          profilesRepositoryProvider.overrideWithValue(
            FakeProfilesRepository(const [
              Profile(id: 'p1', name: 'Test Person'),
            ]),
          ),
          labelsRepositoryProvider.overrideWithValue(FakeLabelsRepository()),
          clockProvider.overrideWithValue(FakeClock(_now)),
          displayZoneProvider.overrideWith(_FixedZone.new),
          use24HourProvider.overrideWith((ref) => Stream.value(false)),
          attachmentServiceProvider.overrideWithValue(
            AttachmentService(
              picker: FakeAttachmentPicker(),
              guard: ExternalActivityGuard(),
              clock: FakeClock(_now),
              runner: inlineRunner,
            ),
          ),
        ],
        child: MaterialApp.router(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    unawaited(router.push('/records/doses/new?medicine=m1&medicine=m2&now=1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final dose = doses.doses.single;
    expect([for (final i in dose.content.items) i.medicineId], ['m1', 'm2']);
    expect(dose.content.start, isNotNull);
  });
}
