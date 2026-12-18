import '../../../core/time/event_time.dart';
import 'medicine.dart';

/// The fields of the dose form that can have a problem.
enum DoseField {
  /// The time the dose was taken.
  start,

  /// The list of medicines taken (too many items).
  items,

  /// The amount of one item.
  itemAmount,

  /// An item's "Instead of" list (too many, or a medicine replacing itself,
  /// EC-MED-04).
  replaced,

  /// The notes.
  notes,

  /// The attachment list.
  attachments,
}

/// One medicine taken in a dose (`02_FEATURES.md` §6). Every part is
/// optional.
final class DoseItemInput {
  /// Creates a dose item.
  const DoseItemInput({
    this.medicineId,
    this.amount,
    this.actualFoodRelation,
    this.isSubstitute = false,
    this.nameSnapshot,
    this.replacedMedicineIds = const [],
    this.erasedReplacedNames = const [],
  });

  /// The medicine taken (one of this profile's medicines), or `null`.
  final String? medicineId;

  /// The amount taken, e.g. "1 tablet" (up to 40 characters).
  final String? amount;

  /// How the dose really related to food (PD-28); never pre-filled.
  final FoodRelation? actualFoodRelation;

  /// True when this item is a substitute (D-23, "This is a substitute").
  final bool isSubstitute;

  /// The medicines this item was taken instead of ("Instead of", owner
  /// Q-44), at most 10. Only kept while [isSubstitute] is true.
  final List<String> replacedMedicineIds;

  /// The names of "Instead of" medicines of this item that were erased since;
  /// they are kept when the dose is edited (EC-MED-02). Not shown in the form.
  final List<String> erasedReplacedNames;

  /// The name saved with the item. It is only used when [medicineId] is
  /// `null` (the medicine was erased), so an edit keeps the name (EC-MED-02);
  /// otherwise the repository saves the medicine's current name. `null` with
  /// no [medicineId] means no medicine was picked (EC-MED-10).
  final String? nameSnapshot;

  /// True when the row has no medicine, no amount, no food relation and is
  /// not a substitute: it is dropped on save (EC-ENTRY-09).
  bool get isBlank =>
      medicineId == null &&
      nameSnapshot == null &&
      amount == null &&
      actualFoodRelation == null &&
      !isSubstitute &&
      replacedMedicineIds.isEmpty &&
      erasedReplacedNames.isEmpty;
}

/// What the dose form holds (`02_FEATURES.md` §6, `05_DATA_MODEL.md` §2.5).
/// Every field is optional (D-40).
final class DoseInput {
  /// Creates the content of a dose; every argument may be left out.
  const DoseInput({
    this.start,
    this.items = const [],
    this.newMedicines = const {},
    this.notes,
  });

  /// When the dose was taken, or `null`. A dose has no end.
  final EventTime? start;

  /// The medicines taken, at most 10.
  final List<DoseItemInput> items;

  /// True exactly when at least one item is ticked as a substitute
  /// (UT-SUB-01). There is no dose-wide switch (owner Q-44).
  bool get isSubstitution => items.any((item) => item.isSubstitute);

  /// Medicines made with "+ New medicine" in this form, by a temporary id
  /// (for example `new:1`) that the items use as their `medicineId`. The
  /// repository creates them together with the dose, in its transaction, and
  /// swaps in the real ids; a form that is discarded creates nothing (Q-43).
  /// A saved dose never has any.
  final Map<String, MedicineInput> newMedicines;

  /// Free-text notes, up to 5000 characters.
  final String? notes;

  /// True when nothing at all was filled in (D-40): the dose is then shown as
  /// "Took medicine (not specified)".
  bool get isEmpty => start == null && items.isEmpty && notes == null;
}

/// A medicine a substitute item was taken instead of, kept with its name at
/// save time.
final class DoseReplaced {
  /// Creates the value; [medicineId] is `null` once the medicine was erased.
  const DoseReplaced({this.medicineId, required this.name});

  /// The replaced medicine, or `null` when it was erased since (EC-MED-02).
  final String? medicineId;

  /// The name and strength when the dose was saved.
  final String name;
}

/// A saved dose as the screens see it.
final class Dose {
  /// Creates a dose read from the database.
  const Dose({
    required this.id,
    required this.profileId,
    required this.content,
    required this.createdUtcMs,
    required this.updatedUtcMs,
    this.itemNames = const [],
    this.itemReplaced = const [],
  });

  /// The dose id (UUID v4).
  final String id;

  /// The profile the dose belongs to.
  final String profileId;

  /// The dose's fields.
  final DoseInput content;

  /// When the dose was created (UTC ms); shown as "Recorded at …" when it has no
  /// time (D-41).
  final int createdUtcMs;

  /// When the dose was last changed (UTC ms).
  final int updatedUtcMs;

  /// The name and strength of each of `content.items` when the dose was
  /// saved, in the same order; `null` for an item with no medicine picked
  /// (EC-MED-10). They stay readable after the medicine is erased
  /// (EC-MED-02).
  final List<String?> itemNames;

  /// For each of `content.items`, the "Instead of" medicines with their names
  /// at save time. Unlike `replacedMedicineIds` this also holds erased
  /// medicines.
  final List<List<DoseReplaced>> itemReplaced;
}
