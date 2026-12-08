import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/sheets/app_picker_sheet.dart';

import '../bloc/location_bloc.dart';
import '../utils/location_failure_message.dart';
import '../utils/location_label.dart';
import 'city_list.dart';
import 'locate_card.dart';

/// "Near you · Indore ⌄" — tap to switch location and explore another city.
class LocationChip extends StatelessWidget {
  const LocationChip({super.key});

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.location;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final label = context.select(
      (LocationBloc b) => locationLabel(words, b.state),
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const Key('location_chip'),
            onTap: () => showLocationSheet(context),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.place_rounded,
                      size: 18,
                      color: AppTones.of(context).accentText,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 200),
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(Icons.expand_more_rounded, size: 18, color: muted),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The location switcher: use GPS, or explore another live city.
Future<void> showLocationSheet(BuildContext context) {
  final bloc = context.read<LocationBloc>();
  return AppPickerSheet.show<void>(
    context,
    builder: (_) =>
        BlocProvider.value(value: bloc, child: const _LocationSheet()),
  );
}

class _LocationSheet extends StatefulWidget {
  const _LocationSheet();

  @override
  State<_LocationSheet> createState() => _LocationSheetState();
}

class _LocationSheetState extends State<_LocationSheet> {
  /// What went wrong since the sheet opened. Shown here because the sheet
  /// covers the page's snackbars.
  Failure? _failure;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.location;
    final theme = Theme.of(context);
    final failure = _failure;
    return BlocConsumer<LocationBloc, LocationState>(
      listenWhen: (a, b) => a.tick != b.tick,
      listener: (context, state) {
        if (state.failure != null) {
          setState(() => _failure = state.failure);
        } else {
          Navigator.of(context).maybePop();
        }
      },
      builder: (context, state) => AppPickerSheet(
        title: words.exploreWhere,
        child: CityListFrame(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LocateCard(
                detecting: state.detecting,
                onTap: () => context.read<LocationBloc>().add(
                  const LocationDetectRequested(),
                ),
              ),
              if (failure != null) ...[
                const SizedBox(height: AppSpace.md),
                Text(
                  locationFailureMessage(failure, context.l10n),
                  key: const Key('locationSheet_error'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpace.lg),
              CityList(
                current: state.location?.city,
                onPick: (c) =>
                    context.read<LocationBloc>().add(LocationCityChosen(c)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
