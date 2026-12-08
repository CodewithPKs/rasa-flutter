import 'package:flutter/widgets.dart';

/// Distances between things. Page margin is [page].
abstract final class AppSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double page = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double section = 28;

  /// Room under a tab's content, so the navigation bar never covers it.
  static const double tabBottom = 128;
}

/// Corner radii: [sm] small items, [md] inputs, cards and photos,
/// [lg] the top of sheets, [full] buttons, chips and avatars.
abstract final class AppRadius {
  static const double sm = 10;
  static const double md = 18;
  static const double lg = 28;
  static const double full = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius fullAll = BorderRadius.all(Radius.circular(full));
}

/// How things move: no bounce, always easing out.
abstract final class AppMotion {
  static const Duration feedback = Duration(milliseconds: 150);
  static const Duration change = Duration(milliseconds: 250);
  static const Duration page = Duration(milliseconds: 350);
  static const Curve curve = Curves.easeOutCubic;

  /// [duration], or none when the phone asks for less motion.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}
