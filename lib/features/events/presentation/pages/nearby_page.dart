import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/events_strings.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/core/widgets/secure_screen.dart';

import '../../domain/entities/event_entities.dart';
import '../bloc/nearby_bloc.dart';
import '../widgets/radar_view.dart';

class NearbyPage extends StatelessWidget {
  const NearbyPage({
    super.key,
    required this.eventId,
    required this.lng,
    required this.lat,
    required this.eventTitle,
  });
  final String eventId;
  final double lng;
  final double lat;
  final String eventTitle;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    return BlocProvider(
      create: (_) => sl<NearbyBloc>(),
      child: SecureScreen(
        child: Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            iconTheme: const IconThemeData(color: AppColors.fg),
            title: Text(
              words.nearby,
              style: const TextStyle(
                color: AppColors.fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          body: MelaBackground(
            child: BlocBuilder<NearbyBloc, NearbyState>(
              builder: (context, state) {
                return ListView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                  children: [
                    MelaCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: state.on
                                  ? AppColors.leafSoft
                                  : AppColors.accentSoft,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(
                              Icons.radar_rounded,
                              color: state.on
                                  ? AppColors.leaf
                                  : AppColors.accent,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.on
                                      ? words.youAreVisible
                                      : words.youAreHidden,
                                  style: const TextStyle(
                                    color: AppColors.fg,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  state.on
                                      ? words.turnsOffIn3Hours
                                      : words.onlyMutualSee,
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: state.on,
                            activeThumbColor: AppColors.accentInk,
                            activeTrackColor: AppColors.accent,
                            onChanged: (_) => context.read<NearbyBloc>().add(
                              NearbyToggled(
                                eventId: eventId,
                                lng: lng,
                                lat: lat,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (state.loading)
                      const Padding(
                        padding: EdgeInsets.only(top: 30),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.accent,
                          ),
                        ),
                      )
                    else if (state.on) ...[
                      RadarView(blips: state.people.length),
                      const SizedBox(height: 12),
                      if (state.people.isEmpty)
                        Text(
                          words.nobodyVisible,
                          style: MelaText.muted(context),
                          textAlign: TextAlign.center,
                        )
                      else
                        MelaCard(
                          child: Column(
                            children: [
                              for (var i = 0; i < state.people.length; i++) ...[
                                if (i != 0)
                                  const Divider(
                                    height: 1,
                                    color: AppColors.line,
                                  ),
                                ListTile(
                                  leading: MelaAvatar(
                                    url: state.people[i].photo,
                                    initial: _name(words, state.people[i])[0],
                                    size: 44,
                                    seed: i,
                                  ),
                                  title: Text(
                                    _name(words, state.people[i]),
                                    style: const TextStyle(
                                      color: AppColors.fg,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: Text(
                                    [
                                      words.metresAway(
                                        state.people[i].distanceMeters,
                                      ),
                                      if (state.people[i].job.isNotEmpty)
                                        state.people[i].job,
                                    ].join(' · '),
                                    style: const TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      const SizedBox(height: 12),
                      Text(
                        words.distancesRounded,
                        textAlign: TextAlign.center,
                        style: MelaText.muted(context, size: 12),
                      ),
                    ] else
                      MelaCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final t in words.nearbyRules)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 5,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.check_rounded,
                                      size: 16,
                                      color: AppColors.leaf,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        t,
                                        style: const TextStyle(
                                          color: AppColors.fg,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// The person's name, or "Someone" when the server sent none.
  static String _name(EventsStrings words, NearbyPerson person) =>
      person.name.trim().isEmpty ? words.someone : person.name;
}
