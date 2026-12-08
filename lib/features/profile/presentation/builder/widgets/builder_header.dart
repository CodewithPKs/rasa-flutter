import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/heat_ring.dart';
import 'package:rasa/core/widgets/page_header.dart';

import '../bloc/profile_builder_bloc.dart';
import 'step_track.dart';

/// The builder's header: how complete the profile is as a ring, and the steps
/// to jump between.
class BuilderHeader extends StatelessWidget {
  const BuilderHeader({super.key, required this.state});
  final BuilderState state;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.profile;
    final names = words.steps;
    final d = state.draft;
    final done = d.completion;
    return PageHeader(
      title: words.builderTitle,
      subtitle:
          '${words.stepOf(state.step + 1, names.length)} · '
          '${words.percentDone(done)}',
      onBack: () => Navigator.of(context).maybePop(),
      trailing: ExcludeSemantics(
        child: HeatRing(
          value: done / 100,
          size: 44,
          gap: 2,
          child: Icon(
            done == 100
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            size: 20,
            color: AppTones.of(context).accentText,
          ),
        ),
      ),
      bottom: StepTrack(
        current: state.step,
        onStep: (i) => context.read<ProfileBuilderBloc>().add(BuilderStepTo(i)),
        steps: [
          (label: names[0], icon: Icons.person_rounded, filled: d.hasBasics),
          (
            label: names[1],
            icon: Icons.photo_camera_rounded,
            filled: d.hasPhoto,
          ),
          (label: names[2], icon: Icons.format_quote_rounded, filled: d.hasBio),
          (
            label: names[3],
            icon: Icons.auto_awesome_rounded,
            filled: d.hasInterests,
          ),
          (label: names[4], icon: Icons.forum_rounded, filled: d.hasPrompts),
        ],
      ),
    );
  }
}
