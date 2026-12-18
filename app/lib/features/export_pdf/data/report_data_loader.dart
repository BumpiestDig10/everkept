import 'dart:isolate';

import '../../../core/db/app_database.dart';
import '../../../core/time/zone_ref.dart';
import '../../activities/data/activities_repository.dart';
import '../../attachments/domain/attachment_label.dart';
import '../../doctor_visits/data/doctor_visits_repository.dart';
import '../../food/data/food_repository.dart';
import '../../medicines/data/doses_repository.dart';
import '../../medicines/data/medicines_repository.dart';
import '../../medicines/domain/medicine.dart';
import '../../profiles/data/profiles_repository.dart';
import '../../symptoms/data/symptoms_repository.dart';
import '../../timeline/data/timeline_query.dart';
import '../../timeline/domain/timeline_builder.dart';
import '../../timeline/domain/timeline_category.dart';
import '../../timeline/domain/timeline_item.dart';
import '../../timeline/domain/timeline_records.dart';
import '../../timeline/domain/timeline_texts.dart';
import '../domain/report_input.dart';
import 'export_request.dart';

/// Reads everything the report is planned from: the window's records through
/// the repositories' `listInWindow`, the medicine courses, the names of the
/// attachments (never their bytes) and the records that visits and medicines
/// link to. A linked record in Recently deleted is left out.
class ReportDataLoader {
  /// Creates the loader.
  const ReportDataLoader({
    required this._db,
    required this._query,
    required this._profiles,
    required this._medicines,
    required this._visits,
    required this._symptoms,
  });

  final AppDatabase _db;
  final TimelineQuery _query;
  final ProfilesRepository _profiles;
  final MedicinesRepository _medicines;
  final DoctorVisitsRepository _visits;
  final SymptomsRepository _symptoms;

  /// The report data of [request].
  Future<ReportData> load(ExportRequest request) async {
    final profile = await _profiles.byId(request.profileId);
    if (profile == null) throw StateError('The profile is gone.');
    final records = await _query.load(
      profileId: request.profileId,
      startDate: request.startDate,
      lengthDays: request.lengthDays,
      categories: request.categories,
      displayZone: request.zone,
    );
    final timeline = await _buildTimeline(
      records,
      profileId: request.profileId,
      startDate: request.startDate,
      lengthDays: request.lengthDays,
      categories: request.categories,
      zone: request.zone,
      texts: request.texts,
      use24Hour: request.use24Hour,
    );
    final medicines = await _medicines.watchList(request.profileId).first;
    final attachments = <String, List<ReportAttachment>>{};
    final pageCounts = <String, int?>{};
    final owners = [
      for (final r in records.visits) (visitOwnerType, r.id),
      for (final r in records.doses) (doseOwnerType, r.id),
      for (final r in records.food) (foodOwnerType, r.id),
      for (final r in records.activities) (activityOwnerType, r.id),
      for (final r in records.symptoms) (symptomOwnerType, r.id),
      for (final r in medicines) (medicineOwnerType, r.id),
    ];
    for (final (type, id) in owners) {
      final rows = await _db.attachmentsDao.forOwner(type, id);
      if (rows.isEmpty) continue;
      attachments[id] = [
        for (final row in rows)
          ReportAttachment(
            id: row.id,
            fileName: row.fileName,
            label: AttachmentLabel.fromKey(row.label),
            mimeType: row.mimeType,
            sizeBytes: row.sizeBytes,
            dataMissing: row.dataMissing,
          ),
      ];
      for (final row in rows) {
        pageCounts[row.id] = row.pageCount;
      }
    }
    return ReportData(
      ReportInput(
        profile: profile,
        timeline: timeline,
        records: records,
        medicines: medicines,
        categories: request.categories,
        includeAttachments: request.includeAttachments,
        includeTimeline: request.includeTimeline,
        zone: request.zone,
        generatedAtUtcMs: request.generatedAtUtcMs,
        texts: request.texts,
        attachmentsByRecord: attachments,
        visitLabels: await _visitLabels(request, medicines),
        symptomNames: await _symptomNames(request, records),
        use24Hour: request.use24Hour,
      ),
      pageCounts: pageCounts,
    );
  }

  Future<Map<String, String>> _visitLabels(
    ExportRequest request,
    List<Medicine> medicines,
  ) async {
    final wanted = {for (final m in medicines) ?m.content.prescribedVisitId};
    if (wanted.isEmpty) return const {};
    final visits = await _visits.watchList(request.profileId).first;
    return {
      for (final visit in visits)
        if (wanted.contains(visit.id))
          visit.id: request.visitLabel(visit.content),
    };
  }

  Future<Map<String, String>> _symptomNames(
    ExportRequest request,
    TimelineRecords records,
  ) async {
    final wanted = {
      for (final v in records.visits) ...v.content.linkedSymptomIds,
    };
    if (wanted.isEmpty) return const {};
    final symptoms = await _symptoms.watchList(request.profileId).first;
    return {
      for (final symptom in symptoms)
        if (wanted.contains(symptom.id))
          symptom.id:
              symptom.content.description ?? request.texts.symptomNotDescribed,
    };
  }

  // Static, so the isolate's closure captures only these plain values (C-10).
  static Future<Timeline> _buildTimeline(
    TimelineRecords records, {
    required String profileId,
    required String startDate,
    required int lengthDays,
    required Set<TimelineCategory> categories,
    required ZoneRef zone,
    required TimelineTexts texts,
    required bool use24Hour,
  }) async {
    Timeline build() =>
        TimelineBuilder(texts: texts, use24Hour: use24Hour).build(
          records: records,
          profileId: profileId,
          startDate: startDate,
          lengthDays: lengthDays,
          categories: categories,
          displayZone: zone,
        );
    return lengthDays >= TimelineQuery.isolateFromDays
        ? Isolate.run(build)
        : build();
  }
}
