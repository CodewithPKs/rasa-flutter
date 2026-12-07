import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../bloc/location_bloc.dart';
import '../utils/location_failure_message.dart';
import '../widgets/city_list.dart';

/// Signup step: where are you? Drives every feed in the app. The router moves
/// on by itself once a location is set.
class LocationOnboardingPage extends StatelessWidget {
  const LocationOnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.location;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: MelaBackground(
        child: SafeArea(
          child: BlocConsumer<LocationBloc, LocationState>(
            listenWhen: (a, b) => a.tick != b.tick && b.failure != null,
            listener: (context, state) => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    locationFailureMessage(state.failure!, context.l10n),
                  ),
                ),
              ),
            builder: (context, state) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.pink,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.place_rounded,
                      color: Colors.white,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(words.whereAreYou, style: MelaText.h1(context)),
                  const SizedBox(height: 8),
                  Text(
                    words.whyLocation,
                    style: MelaText.muted(context, size: 14),
                  ),
                  const SizedBox(height: 24),
                  MelaButton(
                    key: const Key('location_useGps'),
                    label: words.useCurrentLocation,
                    icon: Icons.my_location_rounded,
                    isLoading: state.detecting,
                    onPressed: () => context.read<LocationBloc>().add(
                      const LocationDetectRequested(),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const Expanded(child: Divider(color: AppColors.line)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          words.orPickCity,
                          style: MelaText.muted(context, size: 12),
                        ),
                      ),
                      const Expanded(child: Divider(color: AppColors.line)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CityList(
                    current: state.location?.city,
                    onPick: (c) =>
                        context.read<LocationBloc>().add(LocationCityChosen(c)),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
