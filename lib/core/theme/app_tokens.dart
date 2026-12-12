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

/// Widths of the website on a big screen (`context.wideWeb`). Below [wide]
/// the website looks exactly like the phone app, and the phone app always
/// does.
abstract final class AppLayout {
  /// From here a side bar takes the place of the bottom bar.
  static const double wide = 760;

  /// From here the side bar shows its words beside the icons.
  static const double desktop = 1100;

  /// From here a column about the phone app sits on the right.
  static const double aside = 1320;

  /// The column every page lies in, about two phones wide at most.
  static const double column = 640;

  /// The side bar with icons only, and with words.
  static const double rail = 92;
  static const double sidebar = 252;

  /// The column about the phone app.
  static const double asideWidth = 300;

  /// The sign-in side of the welcome screen.
  static const double gate = 480;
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
