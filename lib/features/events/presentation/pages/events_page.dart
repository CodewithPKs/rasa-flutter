import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../../domain/entities/event_entities.dart';
import '../bloc/events_list_bloc.dart';
import 'event_detail_page.dart';
import 'organise_page.dart';

const _mon = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
const _wd = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
String _inr(int m) => '₹${(m / 100).round()}';
String _time(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final ap = d.hour >= 12 ? 'PM' : 'AM';
  return '$h:${d.minute.toString().padLeft(2, '0')} $ap';
}

class EventsPage extends StatelessWidget {
  const EventsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<EventsListBloc>()..add(const EventsRequested(null)),
      child: const _EventsView(),
    );
  }
}

class _EventsView extends StatelessWidget {
  const _EventsView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EventsListBloc, EventsListState>(
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
          children: [
            Text('Party scene 🎉', style: MelaText.h1(context)),
            const SizedBox(height: 6),
            Text(
              'Meetups and parties at licensed venues. Every ticket is checked against a photo ID at the door.',
              style: MelaText.muted(context),
            ),
            const SizedBox(height: 14),
            MelaCard(
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const OrganisePage())),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.pink,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Organise your own event',
                          style: TextStyle(
                            color: AppColors.fg,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Become an organiser for ₹9 and host anything',
                          style: MelaText.muted(context, size: 12),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.muted,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                for (final c in const ['All', 'Indore', 'Bhopal'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: MelaChip(
                      label: c,
                      selected: state.filter == c,
                      onTap: () => context.read<EventsListBloc>().add(
                        EventsCityFilterChanged(c),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (state.status == EventsListStatus.loading ||
                state.status == EventsListStatus.initial)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                ),
              )
            else if (state.status == EventsListStatus.failure)
              Padding(
                padding: const EdgeInsets.only(top: 30),
                child: Column(
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      color: AppColors.muted,
                      size: 40,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      state.failure?.message ?? 'Could not load events',
                      style: MelaText.muted(context),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => context.read<EventsListBloc>().add(
                        EventsCityFilterChanged(state.filter),
                      ),
                      child: const Text(
                        'Retry',
                        style: TextStyle(color: AppColors.accent),
                      ),
                    ),
                  ],
                ),
              )
            else if (state.events.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 30),
                child: Text(
                  'No events here yet — check back soon.',
                  textAlign: TextAlign.center,
                  style: MelaText.muted(context),
                ),
              )
            else
              for (var i = 0; i < state.events.length; i++) ...[
                _card(context, state.events[i], i),
                if (i != state.events.length - 1) const SizedBox(height: 14),
              ],
          ],
        );
      },
    );
  }

  Widget _card(BuildContext context, Event e, int seed) {
    return MelaCard(
      clip: true,
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => EventDetailPage(eventId: e.id))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 110,
            child: ArtImage(
              url: e.firstPhoto,
              seed: seed + 2,
              icon: Icons.celebration_rounded,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 52,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.pink,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _mon[e.startAt.month - 1],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${e.startAt.day}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.fg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${e.city} · ${_wd[e.startAt.weekday - 1]} ${_time(e.startAt)}',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          MelaPill(
                            label: '${e.ticketsSold} going',
                            tone: PillTone.leaf,
                          ),
                          if (e.nearbyEnabled) ...[
                            const SizedBox(width: 6),
                            const MelaPill(
                              label: 'Nearby',
                              icon: Icons.radar_rounded,
                              tone: PillTone.rose,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Text(
                  _inr(e.priceMinor),
                  style: const TextStyle(
                    color: AppColors.fg,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
