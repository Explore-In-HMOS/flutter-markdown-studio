import 'package:flutter/painting.dart';

/// Brand colour. Change it to rebrand the app; light and dark derive from it.
const Color seedColor = Color(0xFFB45309);

/// Raw colour values for light and dark. Widgets read them through [ShellColors].
abstract final class ColorTokens {
  static const Color canvasLight = Color(0xFFF1F3F5);
  static const Color canvasDark = Color(0xFF000000);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1C1D1F);
  static const Color menuLight = Color(0xFFFFFFFF);
  static const Color menuDark = Color(0xFF2A2B2E);
  static const Color menuShadowLight = Color(0x29182431);
  static const Color menuShadowDark = Color(0x99000000);
  static const Color thumbDark = Color(0xFF3A3B3E);
  static const Color inkLight = Color(0xFF182431);
  static const Color inkDark = Color(0xE6FFFFFF);
  static const Color dangerLight = Color(0xFFE84026);
  static const Color dangerDark = Color(0xFFF76B57);

  /// Text on a brand fill in dark mode, where the brand is light.
  static const Color onBrandDark = Color(0xFF1F1206);
}

/// Radii, sizes and spacing.
abstract final class Sizes {
  static const double cardRadius = 20;
  static const double navItemRadius = 14;
  static const double rowRadius = 12;
  static const double menuRadius = 16;
  static const double controlHeight = 40;

  static const double rowHeight = 52;
  static const double documentRowHeight = 64;
  static const double documentRowHeightCompact = 72;
  static const double pinIcon = 14;
  static const double emptyIcon = 48;
  static const double progressHeight = 2;
  static const double feedbackWidth = 420;
  static const double searchWidth = 240;
  static const double inlineFilterMinWidth = 720;
  static const double textMenuWidth = 160;

  static const double toolbarHeight = 48;
  static const double statusLineHeight = 32;
  static const double splitGap = 12;
  static const double splitLineActive = 3;
  static const double minPaneWidth = 320;
  static const double editorPadding = 24;
  static const double editorPaddingCompact = 16;
  static const double previewPadding = 32;
  static const double previewMaxWidth = 720;
  static const double editorFontSmall = 13;
  static const double editorFontMedium = 15;
  static const double editorFontLarge = 17;
  static const double editorLineHeight = 1.6;
  static const double sideNavWidth = 256;
  static const double sideNavItemHeight = 48;
  static const double railWidth = 80;
  static const double railChipWidth = 56;
  static const double railChipHeight = 32;
  static const double bottomBarHeight = 64;

  static const double pagePadding = 24;
  static const double pagePaddingCompact = 16;
  static const double contentMaxWidth = 1120;

  static const double iconTile = 32;
  static const double icon = 20;
  static const double focusRingWidth = 2;
  static const double scrollbarThickness = 4;
  static const double menuWidth = 220;
  static const double dialogWidth = 400;
  static const double settingsColumnGap = 24;
  static const double settingsSideColumnWidth = 320;

  static const double gap4 = 4;
  static const double gap8 = 8;
  static const double gap12 = 12;
  static const double gap16 = 16;
  static const double gap24 = 24;
}
