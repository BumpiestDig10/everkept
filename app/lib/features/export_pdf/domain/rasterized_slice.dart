import 'dart:typed_data';

/// One image of (a part of) a text unit that cannot be written as PDF text
/// (`02_FEATURES.md` §13.1). The slices of one unit, in [sliceIndex] order,
/// make up its whole text.
final class RasterizedSlice {
  /// Creates a slice.
  const RasterizedSlice({
    required this.unitId,
    required this.sliceIndex,
    required this.pngBytes,
    required this.widthPt,
    required this.heightPt,
  });

  /// The id of the text unit in the plan.
  final String unitId;

  /// The position of this slice inside its unit, from 0.
  final int sliceIndex;

  /// The PNG image, at 4 pixels per PDF point.
  final Uint8List pngBytes;

  /// The width on the page, in PDF points: the unit's width.
  final double widthPt;

  /// The height on the page, in PDF points.
  final double heightPt;
}
