/// The label of an attachment (`02_FEATURES.md` §4, §5, §10; `05` §2.9).
enum AttachmentLabel {
  /// A medical report (doctor visits).
  report('report'),

  /// A prescription (doctor visits, medicines).
  prescription('prescription'),

  /// A photo of a medicine strip (medicines, "Scan medicine", D-22).
  medicineStrip('medicine_strip'),

  /// A plain photo.
  photo('photo'),

  /// Anything else; the default.
  other('other');

  const AttachmentLabel(this.key);

  /// The value stored in `attachments.label`.
  final String key;

  /// The label stored as [key], or [other] for an unknown value.
  static AttachmentLabel fromKey(String key) {
    for (final label in values) {
      if (label.key == key) return label;
    }
    return other;
  }

  /// The labels a record of [ownerType] offers in the label menu, in menu
  /// order: a doctor visit Report / Prescription / Other, a medicine Medicine
  /// strip / Prescription / Other, every other record type just Other. This
  /// is only the order of the menu, **not** the default: a new attachment
  /// starts as [other], one added with "Scan medicine" as [medicineStrip]
  /// (`02` §10, owner Q-35).
  static List<AttachmentLabel> forOwner(String ownerType) =>
      switch (ownerType) {
        'doctor_visit' => const [report, prescription, other],
        'medicine' => const [medicineStrip, prescription, other],
        _ => const [other],
      };
}
