import 'package:flutter/material.dart';

import 'tokens.dart';

/// The colours [ColorScheme] has no slot for.
@immutable
class ShellColors extends ThemeExtension<ShellColors> {
  const ShellColors({
    required this.canvas,
    required this.surface,
    required this.menu,
    required this.menuShadow,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.line,
    required this.hover,
    required this.fill,
    required this.thumb,
    required this.brand,
    required this.brandTint,
    required this.onBrand,
    required this.danger,
  });

  factory ShellColors.light() => ShellColors(
    canvas: ColorTokens.canvasLight,
    surface: ColorTokens.surfaceLight,
    menu: ColorTokens.menuLight,
    menuShadow: ColorTokens.menuShadowLight,
    ink: ColorTokens.inkLight,
    ink2: ColorTokens.inkLight.withValues(alpha: .60),
    ink3: ColorTokens.inkLight.withValues(alpha: .40),
    line: ColorTokens.inkLight.withValues(alpha: .08),
    hover: ColorTokens.inkLight.withValues(alpha: .05),
    fill: ColorTokens.inkLight.withValues(alpha: .06),
    thumb: ColorTokens.surfaceLight,
    brand: seedColor,
    brandTint: seedColor.withValues(alpha: .10),
    onBrand: Colors.white,
    danger: ColorTokens.dangerLight,
  );

  factory ShellColors.dark() {
    final Color brand = _darkBrand();
    return ShellColors(
      canvas: ColorTokens.canvasDark,
      surface: ColorTokens.surfaceDark,
      menu: ColorTokens.menuDark,
      menuShadow: ColorTokens.menuShadowDark,
      ink: ColorTokens.inkDark,
      ink2: Colors.white.withValues(alpha: .60),
      ink3: Colors.white.withValues(alpha: .40),
      line: Colors.white.withValues(alpha: .08),
      hover: Colors.white.withValues(alpha: .07),
      fill: Colors.white.withValues(alpha: .10),
      thumb: ColorTokens.thumbDark,
      brand: brand,
      brandTint: brand.withValues(alpha: .20),
      onBrand: ColorTokens.onBrandDark,
      danger: ColorTokens.dangerDark,
    );
  }

  /// The seed with its HSL lightness raised to at least 62 %, readable on black.
  static Color _darkBrand() {
    final HSLColor hsl = HSLColor.fromColor(seedColor);
    return hsl.lightness >= .62 ? seedColor : hsl.withLightness(.62).toColor();
  }

  final Color canvas;
  final Color surface;
  final Color menu;
  final Color menuShadow;
  final Color ink;
  final Color ink2;
  final Color ink3;
  final Color line;
  final Color hover;
  final Color fill;

  /// The selected segment of a segmented control.
  final Color thumb;
  final Color brand;
  final Color brandTint;
  final Color onBrand;
  final Color danger;

  static ShellColors of(BuildContext context) => Theme.of(context).extension<ShellColors>()!;

  @override
  ShellColors copyWith({
    Color? canvas,
    Color? surface,
    Color? menu,
    Color? menuShadow,
    Color? ink,
    Color? ink2,
    Color? ink3,
    Color? line,
    Color? hover,
    Color? fill,
    Color? thumb,
    Color? brand,
    Color? brandTint,
    Color? onBrand,
    Color? danger,
  }) => ShellColors(
    canvas: canvas ?? this.canvas,
    surface: surface ?? this.surface,
    menu: menu ?? this.menu,
    menuShadow: menuShadow ?? this.menuShadow,
    ink: ink ?? this.ink,
    ink2: ink2 ?? this.ink2,
    ink3: ink3 ?? this.ink3,
    line: line ?? this.line,
    hover: hover ?? this.hover,
    fill: fill ?? this.fill,
    thumb: thumb ?? this.thumb,
    brand: brand ?? this.brand,
    brandTint: brandTint ?? this.brandTint,
    onBrand: onBrand ?? this.onBrand,
    danger: danger ?? this.danger,
  );

  @override
  ShellColors lerp(ShellColors? other, double t) {
    if (other == null) return this;
    return ShellColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      menu: Color.lerp(menu, other.menu, t)!,
      menuShadow: Color.lerp(menuShadow, other.menuShadow, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      ink2: Color.lerp(ink2, other.ink2, t)!,
      ink3: Color.lerp(ink3, other.ink3, t)!,
      line: Color.lerp(line, other.line, t)!,
      hover: Color.lerp(hover, other.hover, t)!,
      fill: Color.lerp(fill, other.fill, t)!,
      thumb: Color.lerp(thumb, other.thumb, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      brandTint: Color.lerp(brandTint, other.brandTint, t)!,
      onBrand: Color.lerp(onBrand, other.onBrand, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}
