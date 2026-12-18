import '../../../core/domain/record_rules.dart';
import 'doctor_visit.dart';

/// The result of checking the visit form.
typedef VisitCheck = RecordCheck<VisitField, DoctorVisitInput>;

/// The validation of a doctor visit (`02_FEATURES.md` §4, PD-05, D-40).
///
/// Nothing is required: even a visit with no field filled in is valid, and a
/// reason description is optional for every reason type (D-40 overrides the
/// "need a description" wording of PD-05). Only values that were entered can
/// be refused.
abstract final class VisitRules {
  /// The longest reason description, in characters.
  static const int maxReasonTextLength = 2000;

  /// The longest hospital or clinic label, in characters.
  static const int maxHospitalLength = 120;

  /// The longest doctor label, in characters.
  static const int maxDoctorLength = 120;

  /// Checks [input] on the date [today] (`YYYY-MM-DD`, the current date in
  /// the display zone) with [attachmentCount] attachments in the form.
  ///
  /// A valid result holds the cleaned input: texts trimmed, texts of only
  /// spaces saved as empty, linked symptoms without repeats.
  static VisitCheck check(
    DoctorVisitInput input, {
    required String today,
    int attachmentCount = 0,
  }) {
    final cleaned = DoctorVisitInput(
      reasonType: input.reasonType,
      reasonText: RecordRules.cleanText(input.reasonText),
      hospitalName: RecordRules.cleanText(input.hospitalName),
      doctorName: RecordRules.cleanText(input.doctorName),
      start: input.start,
      end: input.end,
      notes: RecordRules.cleanText(input.notes),
      linkedSymptomIds: RecordRules.uniqueIds(input.linkedSymptomIds),
    );
    final issues = [
      ...RecordRules.textIssues(
        VisitField.reasonText,
        cleaned.reasonText,
        maxReasonTextLength,
      ),
      ...RecordRules.textIssues(
        VisitField.hospital,
        cleaned.hospitalName,
        maxHospitalLength,
      ),
      ...RecordRules.textIssues(
        VisitField.doctor,
        cleaned.doctorName,
        maxDoctorLength,
      ),
      ...RecordRules.timeIssues(
        startField: VisitField.start,
        endField: VisitField.end,
        start: cleaned.start,
        end: cleaned.end,
        today: today,
        allowLiveStart: false,
      ),
      ...RecordRules.commonIssues(
        notesField: VisitField.notes,
        attachmentsField: VisitField.attachments,
        notes: cleaned.notes,
        attachmentCount: attachmentCount,
      ),
    ];
    return issues.isEmpty
        ? VisitCheck.valid(cleaned)
        : VisitCheck.invalid(issues);
  }
}
