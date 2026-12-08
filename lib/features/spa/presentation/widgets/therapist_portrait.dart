import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/art/deco_pattern.dart';
import 'package:rasa/core/l10n/strings/spa_strings.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_network_image.dart';

import '../../domain/entities/spa_detail.dart';

/// The words for the gender the spa listed; null for anything else.
String? therapistGender(SpaStrings words, String gender) => switch (gender) {
  'female' => words.female,
  'male' => words.male,
  _ => null,
};

/// A therapist's photo, or their initial in champagne on hotel wallpaper.
/// Fills the box it is given.
class TherapistPortrait extends StatelessWidget {
  const TherapistPortrait({
    super.key,
    required this.therapist,
    this.letter = 88,
    this.letterAt = const Alignment(0, -0.45),
  });

  final Therapist therapist;

  /// Size of the initial.
  final double letter;
  final Alignment letterAt;

  @override
  Widget build(BuildContext context) {
    final art = AppTones.of(context).art;
    final name = therapist.name.trim();
    return AppNetworkImage(
      url: therapist.photo,
      alignment: const Alignment(0, -0.6),
      placeholder: ColoredBox(
        color: art.wine,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoPattern(color: art.champagne.withValues(alpha: 0.16)),
            Align(
              alignment: letterAt,
              child: ExcludeSemantics(
                child: Text(
                  name.isEmpty ? '·' : name.characters.first.toUpperCase(),
                  textScaler: TextScaler.noScaling,
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: letter,
                    height: 1,
                    color: art.champagne,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A doorway: round above, softly rounded below, with a thin champagne line
/// just inside its edge. How every therapist is framed.
class ArchFrame extends StatelessWidget {
  const ArchFrame({
    super.key,
    required this.width,
    required this.child,
    this.line = true,
  });

  final double width;
  final Widget child;
  final bool line;

  static BorderRadius radiusFor(double width, [double inset = 0]) =>
      BorderRadius.vertical(
        top: Radius.circular(width / 2 - inset),
        bottom: Radius.circular(20 - inset),
      );

  @override
  Widget build(BuildContext context) {
    final champagne = AppTones.of(context).art.champagne;
    return ClipRRect(
      borderRadius: radiusFor(width),
      child: Stack(
        fit: StackFit.expand,
        children: [
          child,
          if (line)
            IgnorePointer(
              child: Container(
                margin: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  borderRadius: radiusFor(width, 6),
                  border: Border.all(
                    color: champagne.withValues(alpha: 0.7),
                    width: 1.2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
