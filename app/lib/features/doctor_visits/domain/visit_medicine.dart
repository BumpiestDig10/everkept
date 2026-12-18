/// A medicine prescribed at a visit, as the visit detail lists it
/// (`02_FEATURES.md` §4, read-only).
final class VisitMedicine {
  /// Creates the value; [name] and [strength] are `null` when not entered.
  const VisitMedicine({required this.id, this.name, this.strength});

  /// The medicine id.
  final String id;

  /// The name as written on the strip, or `null` ("Unnamed medicine").
  final String? name;

  /// The strength, for example "650 mg", or `null`.
  final String? strength;
}
