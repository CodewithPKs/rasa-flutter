import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';

import '../bloc/location_bloc.dart';
import '../utils/location_failure_message.dart';
import '../utils/location_label.dart';
import 'city_list.dart';

/// "📍 Near you · Indore ▾" — tap to switch location and explore another city.
class LocationChip extends StatelessWidget {
  const LocationChip({super.key});

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.location;
    final label = context.select(
      (LocationBloc b) => locationLabel(words, b.state),
    );
    return GestureDetector(
      key: const Key('location_chip'),
      onTap: () => showLocationSheet(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.place_rounded, size: 16, color: AppColors.accent),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 170),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.fg,
              ),
            ),
          ),
          const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: AppColors.fg,
          ),
        ],
      ),
    );
  }
}

/// The location switcher: use GPS, or explore another live city.
Future<void> showLocationSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.bg,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (sheetContext) => BlocProvider.value(
      value: context.read<LocationBloc>(),
      child: BlocConsumer<LocationBloc, LocationState>(
        listenWhen: (a, b) => a.tick != b.tick,
        listener: (ctx, state) {
          if (state.failure != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(locationFailureMessage(state.failure!, ctx.l10n)),
              ),
            );
          } else {
            Navigator.of(sheetContext).maybePop();
          }
        },
        builder: (ctx, state) => SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.line,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    ctx.l10n.location.exploreWhere,
                    style: const TextStyle(
                      color: AppColors.fg,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  MelaButton(
                    label: ctx.l10n.location.useCurrentLocation,
                    icon: Icons.my_location_rounded,
                    style: MelaButtonStyle.line,
                    isLoading: state.detecting,
                    onPressed: () => ctx.read<LocationBloc>().add(
                      const LocationDetectRequested(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  CityList(
                    current: state.location?.city,
                    onPick: (c) =>
                        ctx.read<LocationBloc>().add(LocationCityChosen(c)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
