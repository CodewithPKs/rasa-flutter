import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_avatar.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/empty_state.dart';
import 'package:rasa/core/widgets/heat_ring.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/secure_screen.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/web/app_only.dart';

import '../../domain/entities/event_entities.dart';
import '../bloc/nearby_bloc.dart';
import '../utils/events_failure_message.dart';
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
    // The website leaves this to the phone app.
    if (context.inBrowser) return const AppOnlyPage(feature: AppOnly.dating);
    return BlocProvider(
      create: (_) => sl<NearbyBloc>(),
      child: SecureScreen(
        child: Scaffold(
          body: Column(
            children: [
              PageHeader(
                title: context.l10n.events.nearby,
                subtitle: eventTitle,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: BlocConsumer<NearbyBloc, NearbyState>(
                  listenWhen: (a, b) => a.tick != b.tick && b.failure != null,
                  listener: (context, state) =>
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            eventsFailureMessage(state.failure!, context.l10n),
                          ),
                        ),
                      ),
                  builder: (context, state) => _NearbyBody(
                    state: state,
                    onToggle: () => context.read<NearbyBloc>().add(
                      NearbyToggled(eventId: eventId, lng: lng, lat: lat),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NearbyBody extends StatelessWidget {
  const _NearbyBody({required this.state, required this.onToggle});

  final NearbyState state;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    final theme = Theme.of(context);
    final people = state.people;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.sm,
        AppSpace.page,
        AppSpace.section,
      ),
      children: [
        Reveal(
          child: _Stage(state: state, onToggle: onToggle),
        ),
        const SizedBox(height: AppSpace.lg),
        if (!state.on)
          Reveal(
            order: 2,
            child: AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.lg,
                vertical: AppSpace.sm,
              ),
              child: Column(
                children: [
                  for (final (i, rule) in words.nearbyRules.indexed)
                    FireFact(icon: _ruleIcons[i % 4], title: rule),
                ],
              ),
            ),
          )
        else ...[
          if (people.isEmpty)
            EmptyState(
              icon: Icons.nightlife_rounded,
              title: words.nobodyVisibleTitle,
              message: words.nobodyVisible,
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
            )
          else
            for (var i = 0; i < people.length; i += 2) ...[
              if (i > 0) const SizedBox(height: AppSpace.md),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Reveal(order: i + 1, child: _Person(people[i])),
                    ),
                    if (i + 1 < people.length) ...[
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: Reveal(
                          order: i + 2,
                          child: _Person(people[i + 1]),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          const SizedBox(height: AppSpace.lg),
          Text(
            words.distancesRounded,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// One for each of `nearbyRules`, in their order.
const _ruleIcons = [
  Icons.local_activity_rounded,
  Icons.visibility_rounded,
  Icons.near_me_disabled_rounded,
  Icons.timer_rounded,
];

/// The radar and the one switch that matters, in wine.
class _Stage extends StatelessWidget {
  const _Stage({required this.state, required this.onToggle});

  final NearbyState state;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    return WinePanel(
      focus: const Alignment(0, -0.35),
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.page,
        AppSpace.md,
        AppSpace.lg,
      ),
      child: Builder(
        builder: (context) {
          final text = Theme.of(context).textTheme;
          final tones = AppTones.of(context);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpace.sm),
                child: RadarView(
                  blips: state.people.length,
                  active: state.on || state.loading,
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              MergeSemantics(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.on ? words.youAreVisible : words.youAreHidden,
                            style: text.headlineSmall?.copyWith(
                              color: tones.art.champagne,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            state.on
                                ? words.turnsOffIn3Hours
                                : words.onlyMutualSee,
                            style: text.bodySmall?.copyWith(
                              color: tones.onPhoto,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.md),
                    Switch(
                      value: state.on,
                      onChanged: state.loading ? null : (_) => onToggle(),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Someone who is also visible; the nearer they are, the fuller their ring.
class _Person extends StatelessWidget {
  const _Person(this.person);

  final NearbyPerson person;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    // "Someone" when the server sent no name.
    final name = person.name.trim().isEmpty ? words.someone : person.name;
    return MergeSemantics(
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            HeatRing(
              size: 84,
              value: (1 - person.distanceMeters / 400).clamp(0.15, 1),
              child: AppAvatar(name: name, url: person.photo, size: 68),
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.headlineSmall,
            ),
            Text(
              words.metresAway(person.distanceMeters),
              textAlign: TextAlign.center,
              style: muted,
            ),
            if (person.job.isNotEmpty)
              Text(
                person.job,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
          ],
        ),
      ),
    );
  }
}
