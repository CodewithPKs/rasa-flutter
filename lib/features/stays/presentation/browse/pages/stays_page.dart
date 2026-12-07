import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/location/presentation/widgets/location_chip.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../detail/pages/stay_detail_page.dart';
import '../../host/pages/host_home_page.dart';
import '../../trips/pages/trips_page.dart';
import '../../widgets/stay_card.dart';
import '../../widgets/stay_format.dart';
import '../../widgets/stay_words.dart';
import '../../widgets/stays_failure_message.dart';
import '../bloc/stays_browse_bloc.dart';

/// Homes to stay in, nearest first, from verified hosts.
class StaysPage extends StatelessWidget {
  const StaysPage({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.read<LocationBloc>().state;
    return BlocProvider(
      create: (_) => sl<StaysBrowseBloc>()
        ..add(
          StaysBrowseOpened(
            lat: loc.location?.lat,
            lng: loc.location?.lng,
            city: loc.location?.city,
          ),
        ),
      child: const _StaysView(),
    );
  }
}

class _StaysView extends StatelessWidget {
  const _StaysView();

  Future<void> _pickDates(BuildContext context, StaySearch s) async {
    final bloc = context.read<StaysBrowseBloc>();
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: start,
      lastDate: start.add(const Duration(days: 365)),
      initialDateRange:
          parseDay(s.checkIn) != null && parseDay(s.checkOut) != null
          ? DateTimeRange(
              start: parseDay(s.checkIn)!,
              end: parseDay(s.checkOut)!,
            )
          : null,
      helpText: context.l10n.stays.whenIsTheTrip,
      saveText: context.l10n.common.done,
    );
    if (picked == null) return;
    if (!picked.end.isAfter(picked.start)) return;
    bloc.add(StaysDatesChanged(isoDay(picked.start), isoDay(picked.end)));
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    return BlocListener<LocationBloc, LocationState>(
      listenWhen: (a, b) => a.location != b.location,
      listener: (context, loc) => context.read<StaysBrowseBloc>().add(
        StaysBrowseOpened(
          lat: loc.location?.lat,
          lng: loc.location?.lng,
          city: loc.location?.city,
        ),
      ),
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          iconTheme: const IconThemeData(color: AppColors.fg),
          title: Text(
            words.pageTitle,
            style: const TextStyle(
              color: AppColors.fg,
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            TextButton.icon(
              key: const Key('stays_myTrips'),
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const TripsPage())),
              icon: const Icon(Icons.luggage_rounded, color: AppColors.accent),
              label: Text(
                words.myTrips,
                style: const TextStyle(color: AppColors.accent),
              ),
            ),
          ],
        ),
        body: MelaBackground(
          child: BlocBuilder<StaysBrowseBloc, StaysBrowseState>(
            builder: (context, state) {
              final bloc = context.read<StaysBrowseBloc>();
              final s = state.search;
              return RefreshIndicator(
                color: AppColors.accent,
                onRefresh: () async => bloc.add(const StaysRefreshed()),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
                  children: [
                    const Row(children: [LocationChip()]),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _SearchBox(
                            key: const Key('stays_dates'),
                            icon: Icons.calendar_month_rounded,
                            label: s.checkIn == null
                                ? words.anyDates
                                : '${prettyDay(s.checkIn!)} → ${prettyDay(s.checkOut!)}',
                            onTap: () => _pickDates(context, s),
                            onClear: s.checkIn == null
                                ? null
                                : () => bloc.add(
                                    const StaysDatesChanged(null, null),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _GuestsBox(
                          guests: s.guests,
                          onChanged: (g) => bloc.add(StaysGuestsChanged(g)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        MelaChip(
                          key: const Key('stays_filterCouple'),
                          label: words.coupleFriendly,
                          selected: s.coupleFriendly,
                          onTap: () => bloc.add(
                            StaysFilterChanged(
                              coupleFriendly: !s.coupleFriendly,
                              kind: s.kind,
                            ),
                          ),
                        ),
                        for (final k in StayKind.values)
                          MelaChip(
                            label: words.kind(k),
                            selected: s.kind == k,
                            onTap: () => bloc.add(
                              StaysFilterChanged(
                                coupleFriendly: s.coupleFriendly,
                                kind: s.kind == k ? null : k,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ..._results(context, state),
                    const SizedBox(height: 18),
                    _HostCta(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const HostHomePage()),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _results(BuildContext context, StaysBrowseState state) {
    final words = context.l10n.stays;
    switch (state.status) {
      case StaysBrowseStatus.initial:
      case StaysBrowseStatus.loading:
        return const [
          Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            ),
          ),
        ];
      case StaysBrowseStatus.failure:
        return [
          const SizedBox(height: 24),
          Text(
            staysFailureMessage(
              context.l10n,
              state.failure,
              fallback: words.loadStaysFailed,
            ),
            textAlign: TextAlign.center,
            style: MelaText.muted(context),
          ),
          const SizedBox(height: 12),
          Center(
            child: MelaButton(
              label: context.l10n.common.tryAgain,
              expand: false,
              style: MelaButtonStyle.line,
              onPressed: () =>
                  context.read<StaysBrowseBloc>().add(const StaysRefreshed()),
            ),
          ),
        ];
      case StaysBrowseStatus.ready:
        if (state.stays.isEmpty) {
          return [
            MelaCard(
              key: const Key('stays_empty'),
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const Icon(
                    Icons.house_siding_rounded,
                    color: AppColors.accent,
                    size: 36,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.search.checkIn == null
                        ? words.emptyNearby
                        : words.emptyForDates,
                    style: MelaText.h3(context),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    words.emptyHint,
                    style: MelaText.muted(context),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ];
        }
        return [
          for (final stay in state.stays)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: StayCardTile(
                stay: stay,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => StayDetailPage(
                      stayId: stay.id,
                      checkIn: state.search.checkIn,
                      checkOut: state.search.checkOut,
                      guests: state.search.guests,
                    ),
                  ),
                ),
              ),
            ),
        ];
    }
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.onClear,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.accent, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: const Icon(
                  Icons.close_rounded,
                  color: AppColors.muted,
                  size: 18,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GuestsBox extends StatelessWidget {
  const _GuestsBox({required this.guests, required this.onChanged});
  final int guests;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          IconButton(
            key: const Key('stays_guestsMinus'),
            tooltip: context.l10n.stays.fewerGuests,
            icon: const Icon(Icons.remove_rounded, color: AppColors.fg),
            onPressed: guests > 1 ? () => onChanged(guests - 1) : null,
          ),
          Text(
            '$guests 👤',
            style: const TextStyle(
              color: AppColors.fg,
              fontWeight: FontWeight.w700,
            ),
          ),
          IconButton(
            key: const Key('stays_guestsPlus'),
            tooltip: context.l10n.stays.moreGuests,
            icon: const Icon(Icons.add_rounded, color: AppColors.fg),
            onPressed: guests < 16 ? () => onChanged(guests + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _HostCta extends StatelessWidget {
  const _HostCta({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MelaCard(
      key: const Key('stays_hostCta'),
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(Icons.vpn_key_rounded, color: AppColors.accent, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.stays.hostYourHome,
                  style: MelaText.h3(context),
                ),
                Text(
                  context.l10n.stays.hostCtaBody,
                  style: MelaText.muted(context, size: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    );
  }
}
