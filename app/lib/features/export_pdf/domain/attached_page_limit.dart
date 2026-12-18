/// The most pages of attached PDFs one export can hold, all PDFs of the report
/// added up; photos don't count (`02_FEATURES.md` §13, owner Q-64).
const int maxAttachedPdfPages = 100;

/// The report's attached PDFs have more than [maxAttachedPdfPages] pages. The
/// user is asked whether to make the PDF without attachments.
final class TooManyAttachedPages implements Exception {
  /// Creates the value.
  const TooManyAttachedPages();
}
