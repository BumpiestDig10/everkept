import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/backup/domain/backup_data.dart';
import 'package:health_journal/features/backup/domain/backup_tables.dart';
import 'package:health_journal/features/backup/domain/duplicate_detector.dart';
import 'package:health_journal/features/backup/domain/duplicate_keys.dart';
import 'package:health_journal/features/backup/domain/duplicate_models.dart';

/// A row of [table]: every column empty or zero, then [values].
BackupRow row(BackupTable table, Map<String, Object?> values) => {
  for (final MapEntry(:key, :value) in table.columns.entries)
    key: value.nullable
        ? null
        : value.type == BackupColumnType.text
        ? ''
        : 0,
  ...values,
};

BackupData journal(Map<BackupTable, List<BackupRow>> tables) => BackupData(
  schemaVersion: 2,
  appVersion: '1.0.0+1',
  exportedAtUtcMs: 1,
  includesAttachments: true,
  tables: {for (final t in BackupTable.values) t: tables[t] ?? const []},
);

BackupRow person(
  String id, {
  String name = 'Test Person',
  String? born = '1990-01-02',
  String? notes,
}) => row(BackupTable.profiles, {
  'id': id,
  'name': name,
  'name_norm': name.toLowerCase(),
  'date_of_birth': born,
  'doctor_notes': notes,
});

Map<String, Object?> at(int minute, {String prefix = 'start'}) => {
  '${prefix}_kind': 'approx',
  '${prefix}_local_date': '2026-11-15',
  '${prefix}_minute': minute,
  '${prefix}_tz_id': 'Asia/Kolkata',
};

BackupRow food(
  String id, {
  String profile = 'p1',
  String? description = 'Tea',
  int? minute = 480,
  int created = 1000,
  String? notes,
  int updated = 1,
}) => row(BackupTable.foodEntries, {
  'id': id,
  'profile_id': profile,
  'description': description,
  'category': 'drink',
  'notes': notes,
  'created_utc_ms': created,
  'updated_utc_ms': updated,
  if (minute != null) ...at(minute),
});

BackupRow attachment(String owner, {String sha = 'aa', int missing = 0}) =>
    row(BackupTable.attachments, {
      'id': 'att1',
      'profile_id': 'p1',
      'owner_type': 'food_entry',
      'owner_id': owner,
      'sha256_hex': sha,
      'data_missing': missing,
    });

/// Compares the two, merging each backup profile into the same id.
List<RecordFinding> findings(
  Map<BackupTable, List<BackupRow>> phone,
  Map<BackupTable, List<BackupRow>> backup, {
  Map<String, String?> targets = const {'p1': 'p1'},
  Map<BackupTable, Set<String>> binned = const {},
}) => DuplicateDetector(
  backup: journal(backup),
  phone: PhoneJournal(visible: journal(phone), binnedIds: binned),
).classifyRecords(targets);

/// A short text of each finding, for comparing.
List<String> summary(List<RecordFinding> found) => [
  for (final f in found)
    switch (f) {
      SkippedRecord() => 'skip ${f.backupId}',
      AddedRecord(needsNewId: false) => 'add ${f.backupId}',
      AddedRecord() => 'add ${f.backupId} (new id)',
      DuplicatePair() => '${f.kind.name} ${f.backupId}~${f.phoneId}',
    },
];

void main() {
  const foods = BackupTable.foodEntries;

  test('UT-DUP-01 same id and identical content is skipped silently', () {
    // Only updated_utc_ms, data_missing and the empty checksum mark differ.
    expect(
      summary(
        findings(
          {
            foods: [food('f1')],
            BackupTable.attachments: [attachment('f1', missing: 1)],
          },
          {
            foods: [food('f1', updated: 99)],
            BackupTable.attachments: [attachment('f1', sha: '')],
          },
        ),
      ),
      ['skip f1'],
    );
    // A different checksum or a missing attachment is a difference.
    for (final other in [
      [attachment('f1', sha: 'bb')],
      <BackupRow>[],
    ]) {
      expect(
        summary(
          findings(
            {
              foods: [food('f1')],
              BackupTable.attachments: [attachment('f1')],
            },
            {
              foods: [food('f1')],
              BackupTable.attachments: other,
            },
          ),
        ),
        ['edited f1~f1'],
      );
    }
  });

  test('UT-DUP-02 same id with edited notes is a pair (edited)', () {
    expect(
      summary(
        findings(
          {
            foods: [food('f1', notes: 'new notes')],
          },
          {
            foods: [food('f1')],
          },
        ),
      ),
      ['edited f1~f1'],
    );
    // A changed child row counts too: a symptom's remedy.
    BackupData symptom(String text) => journal({
      BackupTable.symptoms: [
        row(BackupTable.symptoms, {'id': 's1', 'profile_id': 'p1'}),
      ],
      BackupTable.symptomEntries: [
        row(BackupTable.symptomEntries, {
          'id': 'e1',
          'symptom_id': 's1',
          'entry_kind': 'remedy',
          'description': text,
        }),
      ],
    });
    final found = DuplicateDetector(
      backup: symptom('rest'),
      phone: PhoneJournal(visible: symptom('slept')),
    ).classifyRecords({'p1': 'p1'});
    expect(summary(found), ['edited s1~s1']);
  });

  test('UT-DUP-03 another id with the same time and description is a pair '
      '(lookalike)', () {
    expect(
      summary(
        findings(
          {
            foods: [food('mine', description: 'Masala  tea')],
          },
          {
            foods: [food('theirs', description: ' masala TEA ')],
          },
        ),
      ),
      ['lookalike theirs~mine'],
    );
  });

  test('UT-DUP-04 the same description at another time is not a duplicate', () {
    expect(
      summary(
        findings(
          {
            foods: [food('mine', minute: 480)],
          },
          {
            foods: [food('theirs', minute: 481)],
          },
        ),
      ),
      ['add theirs'],
    );
  });

  test('UT-DUP-05 a dose lookalike uses the sorted medicine names', () {
    BackupData dose(String id, List<String?> names) => journal({
      BackupTable.medicineDoses: [
        row(BackupTable.medicineDoses, {
          'id': id,
          'profile_id': 'p1',
          ...at(525),
        }),
      ],
      BackupTable.medicineDoseItems: [
        for (final (i, name) in names.indexed)
          row(BackupTable.medicineDoseItems, {
            'id': '$id-$i',
            'dose_id': id,
            'medicine_name_snapshot': name,
            'sort_order': i,
          }),
      ],
    });
    List<String> compare(List<String?> mine, List<String?> theirs) => summary(
      DuplicateDetector(
        backup: dose('theirs', theirs),
        phone: PhoneJournal(visible: dose('mine', mine)),
      ).classifyRecords({'p1': 'p1'}),
    );
    expect(compare(['Dolo 650', 'Pan-D'], ['pan-d', 'dolo  650']), [
      'lookalike theirs~mine',
    ]);
    expect(compare(['Dolo 650', 'Pan-D'], ['Dolo 650']), ['add theirs']);
    // A missing name counts as "".
    expect(compare([null], ['']), ['lookalike theirs~mine']);
  });

  test('UT-DUP-06 another profile with the same name and birth date is a '
      'profile-level duplicate', () {
    List<ProfileMatch> match(
      List<BackupRow> phone,
      List<BackupRow> backup, {
      Set<String> binned = const {},
    }) => DuplicateDetector(
      backup: journal({BackupTable.profiles: backup}),
      phone: PhoneJournal(
        visible: journal({BackupTable.profiles: phone}),
        binnedIds: {BackupTable.profiles: binned},
      ),
    ).matchProfiles();

    final same = match([person('a')], [person('b')]).single;
    expect(same.kind, ProfileMatchKind.sameContent);
    expect((same.phoneId, same.nameTaken), ('a', true));

    final otherDate = match([person('a')], [person('b', born: null)]).single;
    expect(otherDate.kind, ProfileMatchKind.isNew);
    expect((otherDate.phoneId, otherDate.nameTaken), (null, true));

    final fresh = match([person('a')], [person('b', name: 'Other')]).single;
    expect((fresh.kind, fresh.nameTaken), (ProfileMatchKind.isNew, false));

    expect(
      match([person('a')], [person('a')]).single.kind,
      ProfileMatchKind.matched,
    );
    for (final changed in [
      person('a', name: 'New Name'),
      person('a', born: null),
      person('a', notes: 'allergy'),
    ]) {
      expect(
        match([person('a')], [changed]).single.kind,
        ProfileMatchKind.matchedWithDifferences,
      );
    }
    // The id of a profile in Recently deleted (EC-BAK-09).
    final binned = match(const [], [person('a')], binned: {'a'}).single;
    expect(binned.kind, ProfileMatchKind.idInBin);
  });

  test('UT-DUP-10 duplicates are only looked for in the same matched '
      'profile', () {
    final phone = {
      foods: [food('mine', profile: 'p2')],
    };
    final backup = {
      foods: [food('theirs')],
    };
    expect(summary(findings(phone, backup)), ['add theirs']);
    expect(summary(findings(phone, backup, targets: {'p1': 'p2'})), [
      'lookalike theirs~mine',
    ]);
    // A profile added as new has nothing to be compared with.
    expect(summary(findings(phone, backup, targets: {'p1': null})), [
      'add theirs',
    ]);
    // An id held by another profile, or by the bin, needs a new one.
    final held = {
      foods: [food('theirs')],
    };
    expect(
      summary(
        findings({
          foods: [food('theirs', profile: 'p2')],
        }, held),
      ),
      ['add theirs (new id)'],
    );
    expect(
      summary(
        findings(
          {
            foods: [food('mine')],
          },
          held,
          binned: {
            foods: {'theirs'},
          },
        ),
      ),
      ['add theirs (new id)'],
    );
    // A profile that is not merged is left out.
    expect(findings(phone, held, targets: {}), isEmpty);
  });

  test('UT-DUP-13 untimed records use the day created; end-only records the '
      '"end:" form', () {
    final day = DateTime.utc(2026, 11, 15, 1).millisecondsSinceEpoch;
    final sameDay = DateTime.utc(2026, 11, 15, 23).millisecondsSinceEpoch;
    final nextDay = DateTime.utc(2026, 11, 16).millisecondsSinceEpoch;
    expect(
      timeKey(food('a', minute: null, created: day)),
      'created:2026-11-15',
    );
    BackupRow endOnly(String id) => {
      ...food(id, minute: null),
      ...at(480, prefix: 'end'),
    };
    expect(timeKey(endOnly('a')), 'end:approx|2026-11-15|480|Asia/Kolkata');
    expect(timeKey(food('a')), 'approx|2026-11-15|480|Asia/Kolkata');

    List<String> compare(BackupRow mine, BackupRow theirs) => summary(
      findings(
        {
          foods: [mine],
        },
        {
          foods: [theirs],
        },
      ),
    );
    final untimed = food('mine', minute: null, created: day);
    expect(compare(untimed, food('theirs', minute: null, created: sameDay)), [
      'lookalike theirs~mine',
    ]);
    expect(compare(untimed, food('theirs', minute: null, created: nextDay)), [
      'add theirs',
    ]);
    expect(compare(endOnly('mine'), endOnly('theirs')), [
      'lookalike theirs~mine',
    ]);
    // A start and an end at the same minute are not the same time.
    expect(compare(food('mine'), endOnly('theirs')), ['add theirs']);
  });
}
