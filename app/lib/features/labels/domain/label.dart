/// The kinds of shared labels (`05_DATA_MODEL.md` §2.8a, PD-13). Each kind has
/// its own list.
enum LabelType {
  /// A hospital or clinic.
  hospital('hospital'),

  /// A doctor.
  doctor('doctor'),

  /// A medicine name.
  medicineName('medicine_name'),

  /// A custom activity name.
  activity('activity'),

  /// A custom symptom section name.
  symptomSection('symptom_section');

  const LabelType(this.key);

  /// The exact lowercase key stored in the database.
  final String key;
}

/// A saved label: a suggestion for a text field, shared by all profiles.
final class Label {
  /// Creates a label.
  const Label({required this.id, required this.type, required this.value});

  /// The label id (UUID v4).
  final String id;

  /// Which list it belongs to.
  final LabelType type;

  /// The text, as it was first written.
  final String value;
}

/// The longest label, in characters (`05` §2.8a).
const int maxLabelLength = 120;
