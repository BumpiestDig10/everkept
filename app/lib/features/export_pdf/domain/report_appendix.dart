import 'dart:typed_data';

import 'report_plan.dart';
import 'report_texts.dart';

/// Why an attachment is only named in the appendix (`02_FEATURES.md` §13
/// item 6).
enum AttachmentProblem {
  /// A password-protected PDF.
  protectedFile,

  /// The stored file is missing, or can't be decrypted or decoded (Q-57).
  unreadable,
}

/// What was read of one attachment.
sealed class AttachmentContent {
  const AttachmentContent();
}

/// The pictures of an attachment: the image itself, or one per PDF page.
final class AttachmentImages extends AttachmentContent {
  /// Creates the value; [images] are JPEG or PNG files, in page order.
  const AttachmentImages(this.images);

  /// One per appendix page.
  final List<Uint8List> images;
}

/// An attachment that can't be included.
final class AttachmentNotIncluded extends AttachmentContent {
  /// Creates the value.
  const AttachmentNotIncluded(this.problem);

  /// The reason.
  final AttachmentProblem problem;
}

/// One page of the appendix: a caption, then a picture or the reason there is
/// none. Both texts are units like any other, so a Hindi file name is drawn as
/// an image.
final class AppendixPage {
  /// Creates the page.
  const AppendixPage({required this.caption, this.image, this.note});

  /// The caption, with "· Page n of N" on the pages of a PDF.
  final TextUnit caption;

  /// The picture, scaled to the page; null on a caption-only page.
  final Uint8List? image;

  /// "Attachment could not be included (…)" on a caption-only page.
  final TextUnit? note;
}

/// The appendix pages of each attachment slot, by attachment id.
typedef ReportAppendix = Map<String, List<AppendixPage>>;

/// The appendix pages of [slot] for what was read of it.
List<AppendixPage> appendixPagesFor(
  ReportAttachmentSlot slot,
  AttachmentContent content,
  ReportTexts texts,
) {
  final caption = slot.caption;
  TextUnit unit(String suffix, String text) => TextUnit(
    id: '${caption.id}-$suffix',
    text: text,
    style: caption.style,
    widthPt: caption.widthPt,
  );
  switch (content) {
    case AttachmentNotIncluded(:final problem):
      return [
        AppendixPage(
          caption: caption,
          note: unit('note', switch (problem) {
            AttachmentProblem.protectedFile => texts.attachmentProtected,
            AttachmentProblem.unreadable => texts.attachmentUnreadable,
          }),
        ),
      ];
    case AttachmentImages(:final images):
      return [
        for (var i = 0; i < images.length; i++)
          AppendixPage(
            // Only a PDF's pages are numbered (Q-57).
            caption: slot.isPdf
                ? unit(
                    'p${i + 1}',
                    texts.attachmentPageCaption(
                      caption.text,
                      i + 1,
                      images.length,
                    ),
                  )
                : caption,
            image: images[i],
          ),
      ];
  }
}

/// Every text unit the builder will place: the plan's units, with each slot's
/// caption replaced by the texts of its appendix pages. These are what the
/// rasterizer reads.
Iterable<TextUnit> reportUnits(ReportPlan plan, ReportAppendix appendix) sync* {
  final slotCaptions = {for (final slot in plan.slots) slot.caption.id};
  for (final unit in plan.units) {
    if (!slotCaptions.contains(unit.id)) yield unit;
  }
  // A caption used on several pages is drawn only once.
  final seen = <String>{};
  for (final pages in appendix.values) {
    for (final page in pages) {
      for (final unit in [page.caption, ?page.note]) {
        if (seen.add(unit.id)) yield unit;
      }
    }
  }
}
