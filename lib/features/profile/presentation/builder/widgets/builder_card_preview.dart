import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/name_plate.dart';
import 'package:rasa/core/widgets/photo_card.dart';

import '../bloc/profile_builder_bloc.dart';

/// Your card as others will see it, a little crooked, filling in while you
/// type. Decoration: a screen reader reads the fields instead.
class BuilderCardPreview extends StatelessWidget {
  const BuilderCardPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final d = context.select((ProfileBuilderBloc b) => b.state.draft);
    final name = d.name.trim();
    final age = d.age;
    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: AppMotion.of(context, const Duration(milliseconds: 700)),
          curve: AppMotion.curve,
          builder: (_, t, child) => Transform.rotate(
            angle: math.pi / 36 * t,
            child: Transform.scale(scale: 0.8 + 0.2 * t, child: child),
          ),
          child: SizedBox(
            width: 104,
            height: 136,
            child: PhotoCard(
              url: d.photos.firstOrNull,
              title: name.isEmpty
                  ? context.l10n.profile.yourProfile
                  : age == null
                  ? '$name, …'
                  : '$name, $age',
              placeholder: name.isEmpty
                  ? null
                  : NamePlate(
                      name: name,
                      scale: 0.5,
                      alignment: const Alignment(0, -0.4),
                    ),
              placeholderIcon: Icons.person_rounded,
            ),
          ),
        ),
      ),
    );
  }
}
