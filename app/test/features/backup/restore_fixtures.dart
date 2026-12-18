import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/app/backup_routes.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/backup/data/restore_gateway.dart';
import 'package:health_journal/features/backup/domain/backup_data.dart';
import 'package:health_journal/features/backup/domain/backup_error.dart';
import 'package:health_journal/features/backup/domain/backup_parser.dart';
import 'package:health_journal/features/backup/domain/backup_tables.dart';
import 'package:health_journal/features/backup/domain/duplicate_models.dart';
import 'package:health_journal/features/backup/domain/import_plan.dart';
import 'package:health_journal/features/backup/providers.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;

import 'duplicate_detector_test.dart' show journal;

const String goodPassword = 'password1';

/// A gateway with a made-up phone and file. It records what it is asked to do.
class FakeGateway implements RestoreGateway {
  FakeGateway({
    required this.backup,
    Map<BackupTable, List<BackupRow>> phone = const {},
    this.binned = const {},
  }) : phone = journal(phone);

  BackupData backup;
  final BackupData phone;
  final Map<BackupTable, Set<String>> binned;

  final List<String> log = [];
  final List<ImportDecisions> merged = [];
  int replaced = 0;
  int picks = 0;
  final List<bool> survivesWipe = [];
  final List<String> discarded = [];
  Object? readError;
  Object? spaceError;
  Object? importError;
  ImportCounts result = const ImportCounts(
    added: 3,
    replaced: 1,
    skipped: 2,
    attachments: 4,
  );

  /// Called when Replace runs, to look at the state of the app then.
  void Function()? onReplace;

  @override
  Future<File?> pick({required bool survivesWipe}) async {
    this.survivesWipe.add(survivesWipe);
    return File('picked${++picks}');
  }

  @override
  Future<void> discard(File file) async => discarded.add(file.path);

  @override
  Future<ParsedBackup> read(File file, String password) async {
    final error = readError;
    if (error != null) throw error;
    if (password != goodPassword) throw const BackupError.damaged();
    return ParsedBackup(data: backup, attachmentsWithData: const {});
  }

  @override
  Future<void> checkSpace(File file) async {
    log.add('space');
    final error = spaceError;
    if (error != null) throw error;
  }

  @override
  Future<PhoneJournal> phoneJournal() async =>
      PhoneJournal(visible: phone, binnedIds: binned);

  @override
  Future<ImportCounts> merge(
    File file,
    String password,
    ParsedBackup backup,
    ImportDecisions decisions,
  ) async {
    final error = importError;
    if (error != null) throw error;
    merged.add(decisions);
    return result;
  }

  @override
  Future<ImportCounts> replace(
    File file,
    String password,
    ParsedBackup backup,
  ) async {
    log.add('replace');
    onReplace?.call();
    final error = importError;
    if (error != null) throw error;
    replaced++;
    return result;
  }
}

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

/// Opens `/more/restore` with the real routes on a narrow, tall screen.
Future<void> openRestore(
  WidgetTester tester,
  FakeGateway gateway, {
  double textScale = 1,
}) async {
  tz_data.initializeTimeZones();
  tester.view.physicalSize = const Size(360, 3200);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final router = GoRouter(
    initialLocation: '/more/restore',
    routes: <RouteBase>[
      ...backupRoutes(),
      GoRoute(
        path: '/home',
        builder: (context, state) => const Scaffold(body: Text('HOME')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        restoreGatewayProvider.overrideWithValue(gateway),
        displayZoneProvider.overrideWith(_FixedZone.new),
        use24HourProvider.overrideWith((ref) => Stream.value(false)),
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
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).first);
  await tester.pumpAndSettle();
}

/// Picks a file and opens it with [password].
Future<void> pickAndOpen(
  WidgetTester tester, [
  String password = goodPassword,
]) async {
  await tapText(tester, 'Choose file');
  await enterPassword(tester, password);
}

Future<void> enterPassword(WidgetTester tester, String password) async {
  await tester.enterText(find.byType(TextField), password);
  await tapText(tester, 'Continue');
}
