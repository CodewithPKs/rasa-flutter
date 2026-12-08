import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/sticky_action_bar.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../bloc/profile_builder_bloc.dart';
import '../utils/profile_failure_message.dart';
import '../widgets/about_step.dart';
import '../widgets/basics_step.dart';
import '../widgets/builder_header.dart';
import '../widgets/photos_step.dart';
import '../widgets/prompts_step.dart';
import '../widgets/vibes_step.dart';

/// Step-by-step profile builder. Pops `true` once saved.
class ProfileBuilderPage extends StatelessWidget {
  const ProfileBuilderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProfileBuilderBloc>()..add(const BuilderStarted()),
      child: const _BuilderView(),
    );
  }
}

class _BuilderView extends StatelessWidget {
  const _BuilderView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<ProfileBuilderBloc, BuilderState>(
        listenWhen: (a, b) => a.tick != b.tick,
        listener: (context, state) {
          if (state.status == BuilderStatus.saved) {
            final words = context.l10n.profile;
            final msg = state.draft.isComplete
                ? words.savedLive
                : words.savedNeedsMore;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(msg)));
            Navigator.of(context).pop(true);
          } else if (state.failure != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    profileFailureMessage(state.failure!, context.l10n),
                  ),
                ),
              );
          }
        },
        builder: (context, state) {
          final loading = state.status == BuilderStatus.loading;
          return Column(
            children: [
              BuilderHeader(state: state),
              Expanded(
                // The fields take their text from the draft when they are
                // first built, so the loading ones are never reused.
                child: loading
                    ? const IgnorePointer(
                        child: Skeletonizer(child: BasicsStep()),
                      )
                    : _StepSlider(
                        step: state.step,
                        child: switch (state.step) {
                          0 => const BasicsStep(),
                          1 => const PhotosStep(),
                          2 => const AboutStep(),
                          3 => const VibesStep(),
                          _ => const PromptsStep(),
                        },
                      ),
              ),
              if (!loading) _Footer(state: state),
            ],
          );
        },
      ),
    );
  }
}

/// Slides from one step to the next the way the header's marker moves.
class _StepSlider extends StatefulWidget {
  const _StepSlider({required this.step, required this.child});
  final int step;
  final Widget child;

  @override
  State<_StepSlider> createState() => _StepSliderState();
}

class _StepSliderState extends State<_StepSlider> {
  bool _forward = true;

  @override
  void didUpdateWidget(_StepSlider old) {
    super.didUpdateWidget(old);
    if (old.step != widget.step) _forward = widget.step > old.step;
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: AppMotion.of(context, AppMotion.page),
    switchInCurve: AppMotion.curve,
    transitionBuilder: (child, t) {
      final arriving = child.key == ValueKey(widget.step);
      final side = arriving == _forward ? 0.25 : -0.25;
      return FadeTransition(
        opacity: t,
        child: SlideTransition(
          position: Tween(begin: Offset(side, 0), end: Offset.zero).animate(t),
          child: child,
        ),
      );
    },
    child: KeyedSubtree(key: ValueKey(widget.step), child: widget.child),
  );
}

class _Footer extends StatelessWidget {
  const _Footer({required this.state});
  final BuilderState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProfileBuilderBloc>();
    final last = state.step == BuilderState.lastStep;
    return StickyActionBar(
      action: Row(
        children: [
          if (state.step > 0) ...[
            SecondaryButton(
              label: context.l10n.common.back,
              expand: false,
              onPressed: () => bloc.add(BuilderStepTo(state.step - 1)),
            ),
            const SizedBox(width: AppSpace.md),
          ],
          Expanded(
            child: PrimaryButton(
              key: Key(last ? 'builder_done' : 'builder_next'),
              label: last
                  ? context.l10n.profile.goLive
                  : context.l10n.profile.next,
              isLoading: state.status == BuilderStatus.saving,
              onPressed: last
                  ? () => bloc.add(const BuilderSaveRequested())
                  : state.stepValid
                  ? () => bloc.add(BuilderStepTo(state.step + 1))
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
