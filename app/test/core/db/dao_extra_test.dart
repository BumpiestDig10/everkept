import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/errors/app_error.dart';
import 'package:health_journal/core/time/clock.dart';

import 'seed.dart';
import 'test_db.dart';

void main() {
  late TestDb t;
  late AppDatabase db;

  setUp(() async {
    t = await TestDb.create();
    db = t.db;
    await addProfile(db, 'p1');
  });
  tearDown(() async => t.dispose());

  test(
    'attachments: metadata only, then data and thumbnail added later',
    () async {
      await db.attachmentsDao.insertMeta(
        AttachmentsCompanion.insert(
          id: 'a1',
          profileId: 'p1',
          ownerType: 'symptom',
          ownerId: 's1',
          fileName: 'scan.pdf',
          mimeType: 'application/pdf',
          sizeBytes: 3,
          sha256Hex: 'ab',
          createdUtcMs: t0,
          dataMissing: const Value(true),
        ),
      );
      expect((await db.attachmentsDao.byId('a1'))!.dataMissing, isTrue);
      expect(await db.attachmentsDao.dataOf('a1'), isNull);
      await db.attachmentsDao.putData('a1', Uint8List.fromList([1, 2, 3]));
      await db.attachmentsDao.putThumbnail('a1', Uint8List.fromList([7]));
      await db.attachmentsDao.putThumbnail('a1', Uint8List.fromList([8]));
      expect((await db.attachmentsDao.byId('a1'))!.dataMissing, isFalse);
      expect(await db.attachmentsDao.dataOf('a1'), [1, 2, 3]);
      expect(await db.attachmentsDao.thumbnailOf('a1'), [8]);
      await db.attachmentsDao.setLabel('a1', 'report');
      expect((await db.attachmentsDao.byId('a1'))!.label, 'report');
      expect(await db.attachmentsDao.countForOwner('symptom', 's1'), 1);
      final watched = await db.attachmentsDao
          .watchForOwner('symptom', 's1')
          .first;
      expect(watched.single.id, 'a1');
      await db.attachmentsDao.deleteForOwner('symptom', 's1');
      expect(await db.attachmentsDao.countForOwner('symptom', 's1'), 0);
    },
  );

  test('reminders: update, enabled list, notification rows', () async {
    await db.remindersDao.insertRow(
      RemindersCompanion.insert(
        id: 'r1',
        profileId: 'p1',
        reminderType: 'food',
        createdUtcMs: t0,
        updatedUtcMs: t0,
        minute: const Value(480),
      ),
    );
    await db.remindersDao.insertRow(
      RemindersCompanion.insert(
        id: 'r2',
        profileId: 'p1',
        reminderType: 'sleep',
        createdUtcMs: t0 + 1,
        updatedUtcMs: t0,
        enabled: const Value(false),
      ),
    );
    expect((await db.remindersDao.list('p1')).length, 2);
    expect((await db.remindersDao.listEnabled()).single.id, 'r1');
    expect(
      await db.remindersDao.updateRow(
        'r2',
        const RemindersCompanion(enabled: Value(true)),
      ),
      isTrue,
    );
    expect(
      await db.remindersDao.updateRow('nope', const RemindersCompanion()),
      isFalse,
    );
    expect((await db.remindersDao.byId('r2'))!.enabled, isTrue);
    expect(await db.remindersDao.maxNotificationId(), 0);
    await db.remindersDao.insertNotification(
      ReminderNotificationsCompanion.insert(
        notificationId: const Value(1),
        reminderId: 'r1',
        fireMinute: 480,
      ),
    );
    expect((await db.remindersDao.notificationsOf('r1')).length, 1);
    await db.remindersDao.deleteNotificationsOf('r1');
    expect(await db.remindersDao.notificationsOf('r1'), isEmpty);
  });

  test('record DAOs: updateRow, watchById and the window query', () async {
    for (final kind in recordKinds) {
      await kind.add(db, '${kind.ownerType}-1', 'p1');
    }
    expect(
      await db.foodDao.updateRow(
        'food_entry-1',
        const FoodEntriesCompanion(quantity: Value('1 bowl')),
      ),
      isTrue,
    );
    expect(
      (await db.foodDao.watchById('food_entry-1').first)!.quantity,
      '1 bowl',
    );
    expect(
      await db.medicinesDao.updateRow(
        'medicine-1',
        const MedicinesCompanion(name: Value('Medicine A')),
      ),
      isTrue,
    );
    expect(
      await db.dosesDao.updateRow(
        'medicine_dose-1',
        const MedicineDosesCompanion(notes: Value('x')),
      ),
      isTrue,
    );
    expect(
      await db.activitiesDao.updateRow(
        'activity-1',
        const ActivitiesCompanion(notes: Value('x')),
      ),
      isTrue,
    );
    expect(
      await db.doctorVisitsDao.updateRow(
        'doctor_visit-1',
        const DoctorVisitsCompanion(notes: Value('x')),
      ),
      isTrue,
    );
    expect(
      await db.foodDao.updateRow('missing', const FoodEntriesCompanion()),
      isFalse,
    );
    await db.symptomsDao.restore('symptom-1', t0);
    await db.foodDao.restore('food_entry-1', t0);
    expect(
      (await db.activitiesDao.listInWindow(
        'p1',
        fromUtcMs: t0 - 10,
        toUtcMs: t0 + 10,
        fromDate: '2026-11-15',
        toDate: '2026-11-15',
      )).length,
      1,
    );
    expect(await db.symptomsDao.ongoing('p1'), isEmpty);
  });

  test('clocks and errors', () {
    final clock = FakeClock(DateTime.utc(2026, 11, 15, 8));
    clock.advance(const Duration(hours: 2));
    expect(clock.now(), DateTime.utc(2026, 11, 15, 10));
    clock.set(DateTime.utc(2027));
    expect(clock.now().year, 2027);
    expect(const SystemClock().now().year, greaterThan(2025));
    expect(const AppError.unexpected().code, 'E-GEN-901');
    expect(const AppError.cipherMissing().kind, AppErrorKind.cipherMissing);
    expect(
      const AppError('E-X-1', AppErrorKind.unexpected).toString(),
      'AppError(E-X-1)',
    );
  });
}
