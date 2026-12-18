import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/doctor_visits/ui/visit_place_fields.dart';
import 'package:health_journal/features/labels/domain/label.dart';
import 'package:health_journal/features/labels/providers.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_labels_repository.dart';

Future<({List<String> hospital, List<String> doctor})> _pump(
  WidgetTester tester,
) async {
  final hospital = <String>[];
  final doctor = <String>[];
  // Labels saved while another profile was active: they are shared (PD-13),
  // so the form of any profile is offered them.
  final repo = FakeLabelsRepository(const [
    Label(id: 'h1', type: LabelType.hospital, value: 'City Hospital'),
    Label(id: 'h2', type: LabelType.hospital, value: 'Apollo Clinic'),
    Label(id: 'd1', type: LabelType.doctor, value: 'Dr. Test'),
  ]);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [labelsRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: VisitPlaceFields(
              hospital: '',
              doctor: '',
              onHospitalChanged: hospital.add,
              onDoctorChanged: doctor.add,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (hospital: hospital, doctor: doctor);
}

void main() {
  testWidgets('WT-REC-01 the hospital field shows the shared hospital labels, '
      'filters as you type and offers "+ Add" for a new value', (tester) async {
    final changes = await _pump(tester);
    expect(find.text('Hospital or clinic'), findsOneWidget);
    expect(find.text('Doctor'), findsOneWidget);

    await tester.tap(find.byType(TextField).first);
    await tester.pump();
    expect(find.text('City Hospital'), findsOneWidget);
    expect(find.text('Apollo Clinic'), findsOneWidget);
    // Doctor labels are a separate list (UT-LBL-05).
    expect(find.text('Dr. Test'), findsNothing);

    await tester.enterText(find.byType(TextField).first, 'cit');
    await tester.pump();
    expect(find.text('City Hospital'), findsOneWidget);
    expect(find.text('Apollo Clinic'), findsNothing);
    expect(find.text("+ Add 'cit'"), findsOneWidget);

    await tester.tap(find.text('City Hospital'));
    await tester.pump();
    expect(changes.hospital.last, 'City Hospital');
    expect(changes.doctor, isEmpty);
  });

  testWidgets('WT-REC-01 the doctor field has its own labels and accepts a '
      'new typed value', (tester) async {
    final changes = await _pump(tester);
    await tester.tap(find.byType(TextField).last);
    await tester.pump();
    expect(find.text('Dr. Test'), findsOneWidget);
    expect(find.text('City Hospital'), findsNothing);

    await tester.enterText(find.byType(TextField).last, 'Dr. New');
    await tester.pump();
    expect(find.text("+ Add 'Dr. New'"), findsOneWidget);
    expect(changes.doctor.last, 'Dr. New');
    expect(changes.hospital, isEmpty);
  });
}
