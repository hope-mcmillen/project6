import 'package:flutter/material.dart';

/// The FitCheck AI logo: a word-search grid with FIT highlighted.
///
/// The source artwork is docs/brand/FitCheckAI.png; the bundled copy has
/// transparent corners so it works on light and dark backgrounds.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 40});

  static const assetPath = 'assets/brand/fitcheck_logo.png';
  static const semanticLabel = 'FitCheck AI logo';

  /// Width and height, in logical pixels.
  final double size;

  @override
  Widget build(BuildContext context) {
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).ceil();
    return Image.asset(
      assetPath,
      width: size,
      height: size,
      cacheWidth: pixels,
      semanticLabel: semanticLabel,
    );
  }
}
