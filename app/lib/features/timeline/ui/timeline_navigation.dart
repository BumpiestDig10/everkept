import '../domain/timeline_item.dart';

/// The detail route a tap on [item] opens: the record the line belongs to
/// (for the lines of a symptom, the symptom).
String timelineRecordRoute(TimelineItem item) => switch (item.recordType) {
  TimelineRecordType.doctorVisit => '/records/visits/${item.recordId}',
  TimelineRecordType.medicineDose => '/records/doses/${item.recordId}',
  TimelineRecordType.food => '/records/food/${item.recordId}',
  TimelineRecordType.activity => '/records/activities/${item.recordId}',
  TimelineRecordType.symptom ||
  TimelineRecordType.symptomRemedy ||
  TimelineRecordType.symptomRelief ||
  TimelineRecordType.symptomCustom ||
  TimelineRecordType.symptomEnd => '/records/symptoms/${item.recordId}',
};
