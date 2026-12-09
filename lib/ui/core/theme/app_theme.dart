import 'package:flutter/material.dart';

import 'shell_colors.dart';
import 'tokens.dart';

/// Light and dark [ThemeData] in the HarmonyOS look: grey canvas, white grouped
/// cards, no borders, no shadows except menus. The system font, no `fontFamily`.
abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light, ShellColors.light());

  static ThemeData dark() => _build(Brightness.dark, ShellColors.dark());

  static ThemeData _build(Brightness brightness, ShellColors c) {
    final bool dark = brightness == Brightness.dark;
    // fromSeed gives sane defaults; every slot a widget here can reach is then
    // pinned to the tokens, so no tonal (or purple) tint leaks in.
    final ColorScheme scheme = ColorScheme.fromSeed(seedColor: seedColor, brightness: brightness)
        .copyWith(
          primary: c.brand,
          onPrimary: c.onBrand,
          primaryContainer: c.brandTint,
          onPrimaryContainer: c.brand,
          secondary: c.brand,
          onSecondary: c.onBrand,
          secondaryContainer: c.brandTint,
          onSecondaryContainer: c.brand,
          tertiary: c.brand,
          onTertiary: c.onBrand,
          error: c.danger,
          onError: Colors.white,
          surface: c.surface,
          onSurface: c.ink,
          onSurfaceVariant: c.ink2,
          surfaceTint: Colors.transparent,
          surfaceContainerLowest: c.surface,
          surfaceContainerLow: c.surface,
          surfaceContainer: c.menu,
          surfaceContainerHigh: c.menu,
          surfaceContainerHighest: c.menu,
          outline: c.ink3,
          outlineVariant: c.line,
          inverseSurface: dark ? ColorTokens.menuDark : ColorTokens.inkLight,
          onInverseSurface: dark ? ColorTokens.inkDark : Colors.white,
          inversePrimary: c.brand,
          shadow: c.menuShadow,
          scrim: Colors.black.withValues(alpha: .4),
        );

    final TextTheme base =
        (dark ? Typography.material2021().white : Typography.material2021().black).apply(
          bodyColor: c.ink,
          displayColor: c.ink,
        );
    final TextTheme text = base.copyWith(
      headlineSmall: base.headlineSmall!.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w500,
        height: 1.3,
      ),
      titleLarge: base.titleLarge!.copyWith(fontSize: 20, fontWeight: FontWeight.w500),
      titleMedium: base.titleMedium!.copyWith(fontSize: 16, fontWeight: FontWeight.w500),
      bodyLarge: base.bodyLarge!.copyWith(fontSize: 16, fontWeight: FontWeight.w400),
      bodyMedium: base.bodyMedium!.copyWith(fontSize: 14, fontWeight: FontWeight.w400),
      bodySmall: base.bodySmall!.copyWith(fontSize: 12, fontWeight: FontWeight.w400),
      labelLarge: base.labelLarge!.copyWith(fontSize: 14, fontWeight: FontWeight.w500),
      labelMedium: base.labelMedium!.copyWith(fontSize: 13, fontWeight: FontWeight.w400),
      labelSmall: base.labelSmall!.copyWith(fontSize: 12, fontWeight: FontWeight.w400),
    );

    const StadiumBorder capsule = StadiumBorder();
    final RoundedRectangleBorder cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Sizes.cardRadius),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: text,
      extensions: <ThemeExtension<ShellColors>>[c],
      scaffoldBackgroundColor: c.canvas,
      canvasColor: c.canvas,
      cardColor: c.surface,
      dividerColor: c.line,
      hoverColor: c.hover,
      focusColor: c.hover,
      highlightColor: c.fill,
      splashColor: Colors.transparent,
      splashFactory: NoSplash.splashFactory,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.standard,
      iconTheme: IconThemeData(color: c.ink2, size: Sizes.icon),
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: cardShape,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: cardShape,
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium!.copyWith(color: c.ink2),
      ),
      menuTheme: MenuThemeData(style: _menuStyle(c)),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(Sizes.rowRadius / 1.5),
        ),
        textStyle: text.labelMedium!.copyWith(color: scheme.onInverseSurface),
        padding: const EdgeInsets.symmetric(horizontal: Sizes.gap12, vertical: Sizes.gap8),
        waitDuration: const Duration(milliseconds: 500),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.brand,
          foregroundColor: c.onBrand,
          disabledBackgroundColor: c.fill,
          minimumSize: const Size(Sizes.controlHeight, Sizes.controlHeight),
          padding: const EdgeInsets.symmetric(horizontal: Sizes.gap16),
          shape: capsule,
          elevation: 0,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.brand,
          minimumSize: const Size(Sizes.controlHeight, Sizes.controlHeight),
          padding: const EdgeInsets.symmetric(horizontal: Sizes.gap16),
          shape: capsule,
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: c.ink,
          minimumSize: const Size(Sizes.controlHeight, Sizes.controlHeight),
          fixedSize: const Size(Sizes.controlHeight, Sizes.controlHeight),
          iconSize: Sizes.icon,
          shape: capsule,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.fill,
        hoverColor: Colors.transparent,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: Sizes.gap16, vertical: Sizes.gap12),
        hintStyle: text.bodyLarge!.copyWith(color: c.ink3),
        errorStyle: text.labelMedium!.copyWith(color: c.danger),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.rowRadius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.rowRadius),
          borderSide: BorderSide(color: c.brand, width: Sizes.focusRingWidth),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.rowRadius),
          borderSide: BorderSide(color: c.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.rowRadius),
          borderSide: BorderSide(color: c.danger, width: Sizes.focusRingWidth),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.brand,
        selectionColor: c.brand.withValues(alpha: .25),
        selectionHandleColor: c.brand,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll<Color>(c.ink3),
        thickness: const WidgetStatePropertyAll<double>(Sizes.scrollbarThickness),
        radius: const Radius.circular(Sizes.scrollbarThickness / 2),
        crossAxisMargin: Sizes.gap4 / 2,
        mainAxisMargin: Sizes.gap8,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.brand),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.ohos: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.canvas,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: text.titleLarge,
      ),
    );
  }

  static MenuStyle _menuStyle(ShellColors c) => MenuStyle(
    backgroundColor: WidgetStatePropertyAll<Color>(c.menu),
    surfaceTintColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
    shadowColor: WidgetStatePropertyAll<Color>(c.menuShadow),
    elevation: const WidgetStatePropertyAll<double>(12),
    padding: const WidgetStatePropertyAll<EdgeInsets>(EdgeInsets.all(Sizes.gap4)),
    shape: WidgetStatePropertyAll<OutlinedBorder>(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(Sizes.menuRadius)),
    ),
  );
}
