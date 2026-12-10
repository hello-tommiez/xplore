import 'package:flutter/material.dart';

import 'xplore_tokens.dart';

/// ThemeData của XPlore, dựng từ [XColors] / [XText].
ThemeData buildXploreTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: XPalette.orange500,
    primary: XColors.backgroundInteractiveDefault,
    onPrimary: XColors.textOnInteractive,
    surface: XColors.backgroundCanvas,
    onSurface: XColors.textDefault,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: XPalette.orange100,
    fontFamily: XFonts.body,
    dividerColor: XColors.borderDivider,
    textTheme: TextTheme(
      titleLarge: XText.heading3,
      titleMedium: XText.heading4,
      bodyLarge: XText.bodyLg,
      bodyMedium: XText.bodyMd,
      bodySmall: XText.bodySm,
      labelLarge: XText.bodyMdEmphasis,
      labelSmall: XText.bodyXsEmphasis,
    ),
  );
}
