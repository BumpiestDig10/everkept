import 'package:flutter/services.dart';

/// The bytes of the bundled fonts: Noto Sans, and Noto Sans Symbols as its
/// fallback for "→", which Noto Sans lacks (owner, Q-58). They are read on the
/// UI isolate (assets are not available to the builder's isolate) and never
/// fetched from the network.
final class ReportFonts {
  /// Creates the value from the four TrueType files.
  const ReportFonts({
    required this.regular,
    required this.bold,
    required this.symbolsRegular,
    required this.symbolsBold,
  });

  /// Reads the fonts from [bundle].
  static Future<ReportFonts> load(AssetBundle bundle) async => ReportFonts(
    regular: await bundle.load('assets/fonts/NotoSans-Regular.ttf'),
    bold: await bundle.load('assets/fonts/NotoSans-Bold.ttf'),
    symbolsRegular: await bundle.load(
      'assets/fonts/NotoSansSymbols-Regular.ttf',
    ),
    symbolsBold: await bundle.load('assets/fonts/NotoSansSymbols-Bold.ttf'),
  );

  /// Noto Sans Regular.
  final ByteData regular;

  /// Noto Sans Bold.
  final ByteData bold;

  /// Noto Sans Symbols Regular.
  final ByteData symbolsRegular;

  /// Noto Sans Symbols Bold.
  final ByteData symbolsBold;
}
