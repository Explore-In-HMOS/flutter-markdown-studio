import 'package:flutter/material.dart';

/// Every duration and curve the app uses.
///
/// Values come from the OpenHarmony UX design page "Animation attributes".
/// Where the page gives no value, the Material default is kept and named so.
abstract final class AppMotion {
  /// "Simple animation": a status change shown only by a colour change.
  static const Duration colorChange = Duration(milliseconds: 100);

  /// "Movement in a small range", such as a toggle.
  static const Duration smallMove = Duration(milliseconds: 150);

  /// "Movement in some areas", such as deleting a list item.
  static const Duration partialMove = Duration(milliseconds: 200);

  static const Duration hover = colorChange;
  static const Duration selection = colorChange;
  static const Duration dividerHover = smallMove;
  static const Duration crossFade = partialMove;
  static const Duration dialog = partialMove;
  static const Duration snackBar = partialMove;

  /// What dialogs use instead when motion is reduced.
  static const Duration reducedFade = colorChange;

  /// Standard curve: objects that stay in view.
  static const Curve standard = Cubic(0.40, 0.00, 0.20, 1.00);

  /// Deceleration curve: objects that appear, such as dialogs.
  static const Curve deceleration = Cubic(0.00, 0.00, 0.40, 1.00);

  /// The page names an acceleration curve for objects that leave but gives
  /// no value, so leaving keeps Material's.
  static const Curve exit = Easing.emphasizedAccelerate;

  /// True when the system asks for less motion.
  static bool reduced(BuildContext context) => MediaQuery.disableAnimationsOf(context);

  /// [duration], or zero when motion is reduced.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;

  /// How dialogs open: a deceleration fade, or a short standard fade when
  /// motion is reduced.
  static AnimationStyle dialogStyle(BuildContext context) => reduced(context)
      ? const AnimationStyle(duration: reducedFade, curve: standard)
      : const AnimationStyle(duration: dialog, curve: deceleration, reverseCurve: exit);

  static AnimationStyle snackBarStyle(BuildContext context) => reduced(context)
      ? const AnimationStyle(duration: Duration.zero, reverseDuration: Duration.zero)
      : const AnimationStyle(duration: snackBar, curve: deceleration, reverseCurve: exit);
}
