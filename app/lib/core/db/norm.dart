/// The normalised form of [text] (`05_DATA_MODEL.md` §5): trimmed, lower
/// case, with runs of whitespace collapsed to one space. Used for labels,
/// uniqueness and duplicate detection.
String normalize(String text) =>
    text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
