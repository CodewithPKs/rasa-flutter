import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/art/page_aura.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';

import '../bloc/location_bloc.dart';
import '../utils/location_failure_message.dart';
import '../widgets/city_list.dart';
import '../widgets/locate_card.dart';

/// Signup step: where are you? Drives every feed in the app. The router moves
/// on by itself once a location is set.
class LocationOnboardingPage extends StatelessWidget {
  const LocationOnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.location;
    final theme = Theme.of(context);
    return Scaffold(
      body: BlocConsumer<LocationBloc, LocationState>(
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
        builder: (context, state) => SingleChildScrollView(
          child: Stack(
            children: [
              const PageAura(height: 360),
              SafeArea(
                minimum: const EdgeInsets.fromLTRB(
                  AppSpace.page,
                  AppSpace.xl,
                  AppSpace.page,
                  AppSpace.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Reveal(
                      child: Text(
                        words.whereAreYou,
                        style: theme.textTheme.displayMedium,
                      ),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    Reveal(
                      order: 1,
                      child: LocateCard(
                        tapKey: const Key('location_useGps'),
                        body: words.whyLocation,
                        detecting: state.detecting,
                        onTap: () => context.read<LocationBloc>().add(
                          const LocationDetectRequested(),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.md,
                          ),
                          child: Text(
                            words.orPickCity,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: AppSpace.lg),
                    CityList(
                      current: state.location?.city,
                      onPick: (c) => context.read<LocationBloc>().add(
                        LocationCityChosen(c),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
