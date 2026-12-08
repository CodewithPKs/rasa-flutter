import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

import '../../domain/entities/saved_place.dart';
import '../bloc/saved_bloc.dart';

/// The heart that saves a spa, event or stay. Shows nothing when there is no
/// app-wide [SavedBloc] above it.
class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.place, this.onPhoto = true});

  final SavedPlace place;

  /// Whether it sits on a photo (a dark round backing) or on the page.
  final bool onPhoto;

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<SavedBloc?>();
    if (bloc == null) return const SizedBox.shrink();
    final saved = bloc.state.shelf.isSaved(place.kind, place.id);
    final colors = Theme.of(context).colorScheme;
    final tones = AppTones.of(context);
    final words = context.l10n.saved;
    return IconButton(
      key: Key('save_${place.kind.name}_${place.id}'),
      tooltip: saved ? words.remove : words.save,
      isSelected: saved,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(44),
        backgroundColor: onPhoto
            ? tones.photoShade.withValues(alpha: 0.5)
            : colors.onSurface.withValues(alpha: 0.08),
        foregroundColor: onPhoto ? tones.onPhoto : colors.onSurface,
      ),
      // The heart grows as it fills.
      icon: AnimatedSwitcher(
        duration: AppMotion.of(context, AppMotion.change),
        switchInCurve: AppMotion.curve,
        transitionBuilder: (heart, shown) =>
            ScaleTransition(scale: shown, child: heart),
        child: saved
            ? Icon(
                Icons.favorite_rounded,
                key: const ValueKey(true),
                size: 24,
                color: onPhoto ? tones.art.pink : tones.accentText,
              )
            : const Icon(
                Icons.favorite_border_rounded,
                key: ValueKey(false),
                size: 22,
              ),
      ),
      onPressed: () {
        HapticFeedback.selectionClick();
        bloc.add(SavedToggled(place));
      },
    );
  }
}
