import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/spa/presentation/widgets/spa_photo_gallery.dart';
import 'package:rasa/features/verification/presentation/verify/pages/verify_page.dart';
import 'package:rasa/features/reviews/domain/entities/review_entities.dart';
import 'package:rasa/features/reviews/presentation/reviews_list/widgets/reviews_section.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../trips/pages/trip_detail_page.dart';
import '../../widgets/stay_format.dart';
import '../bloc/stay_detail_bloc.dart';

class StayDetailPage extends StatelessWidget {
  const StayDetailPage({
    super.key,
    required this.stayId,
    this.checkIn,
    this.checkOut,
    this.guests = 2,
  });
  final String stayId;
  final String? checkIn;
  final String? checkOut;
  final int guests;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final bloc = sl<StayDetailBloc>()..add(StayDetailOpened(stayId));
        bloc.add(StayGuestsPicked(guests));
        if (checkIn != null && checkOut != null) {
          bloc.add(StayDatesPicked(checkIn!, checkOut!));
        }
        return bloc;
      },
      child: const _StayDetailView(),
    );
  }
}

class _StayDetailView extends StatelessWidget {
  const _StayDetailView();

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<StayDetailBloc, StayDetailState>(
          listenWhen: (a, b) => a.tick != b.tick,
          listener: (context, s) {
            final trip = s.bookedTrip;
            if (trip != null) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) =>
                      TripDetailPage(tripId: trip.id, initial: trip),
                ),
              );
            } else if (s.notice.isNotEmpty) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(s.notice)));
            }
          },
        ),
        BlocListener<StayDetailBloc, StayDetailState>(
          listenWhen: (a, b) => a.verifyTick != b.verifyTick,
          listener: (context, s) async {
            final navigator = Navigator.of(context);
            final go = await AppInfoSheet.show(
              context,
              title: 'One quick check first',
              icon: Icons.verified_rounded,
              message:
                  'Hosts are letting you into their home, so guests need a '
                  'verified selfie. It takes 30 seconds and a person at Rasa '
                  'checks it.',
              actionLabel: 'Verify my selfie',
            );
            if (go) {
              navigator.push(
                MaterialPageRoute(builder: (_) => const VerifyPage()),
              );
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          iconTheme: const IconThemeData(color: AppColors.fg),
          title: const Text(
            'Stay',
            style: TextStyle(color: AppColors.fg, fontWeight: FontWeight.w700),
          ),
        ),
        body: MelaBackground(
          child: BlocBuilder<StayDetailBloc, StayDetailState>(
            builder: (context, s) {
              if (s.status == StayDetailStatus.loading ||
                  s.status == StayDetailStatus.initial) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                );
              }
              if (s.status == StayDetailStatus.failure || s.detail == null) {
                return ReloadWidget(
                  errorMessage: s.failure?.message ?? 'Couldn’t load this home',
                  onReload: () => context.read<StayDetailBloc>().add(
                    StayDetailOpened(s.stayId),
                  ),
                );
              }
              final d = s.detail!;
              return Column(
                children: [
                  Expanded(child: _body(context, d)),
                  _ReserveBar(state: s),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, StayDetail d) {
    final c = d.card;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        SpaPhotoGallery(photos: c.photos, height: 260),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(c.title, style: MelaText.h2(context)),
              const SizedBox(height: 4),
              Text(
                '${c.kind.label} in ${c.place}',
                style: MelaText.muted(context),
              ),
              const SizedBox(height: 4),
              Text(
                '${c.maxGuests} guests · ${c.bedrooms} bedroom${c.bedrooms == 1 ? '' : 's'} · ${c.beds} bed${c.beds == 1 ? '' : 's'} · ${c.bathrooms} bath${c.bathrooms == 1 ? '' : 's'}',
                style: MelaText.muted(context, size: 12),
              ),
              const SizedBox(height: 14),
              _HostCard(host: d.host),
              if (d.description.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  d.description,
                  style: const TextStyle(color: AppColors.fg, height: 1.45),
                ),
              ],
              if (d.amenities.isNotEmpty) ...[
                const SizedBox(height: 16),
                _label(context, 'What’s there'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final a in d.amenities)
                      MelaPill(label: a, tone: PillTone.leaf),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              _label(context, 'House rules'),
              const SizedBox(height: 6),
              _rule(
                Icons.login_rounded,
                'Check-in from ${clock12(d.rules.checkInFrom)} · check-out by ${clock12(d.rules.checkOutBy)}',
              ),
              _rule(
                d.rules.coupleFriendly
                    ? Icons.favorite_rounded
                    : Icons.info_outline_rounded,
                d.rules.coupleFriendly
                    ? 'Couples welcome'
                    : 'Ask the host about couples',
              ),
              _rule(
                Icons.badge_rounded,
                d.rules.localIdsAccepted
                    ? 'Local IDs accepted'
                    : 'Guests from this city may not be accepted',
              ),
              _rule(
                Icons.smoke_free_rounded,
                d.rules.smokingAllowed ? 'Smoking allowed' : 'No smoking',
              ),
              _rule(
                Icons.pets_rounded,
                d.rules.petsAllowed ? 'Pets welcome' : 'No pets',
              ),
              _rule(Icons.celebration_rounded, 'No parties or events'),
              _rule(
                Icons.nights_stay_rounded,
                d.minNights > 1
                    ? 'At least ${d.minNights} nights'
                    : 'Overnight stays only',
              ),
              if (d.rules.extra.isNotEmpty)
                _rule(Icons.notes_rounded, d.rules.extra),
              const SizedBox(height: 16),
              _label(context, 'Cancellation'),
              const SizedBox(height: 6),
              Text(d.cancellationLine, style: MelaText.muted(context)),
              const SizedBox(height: 16),
              _label(context, 'Reviews'),
              const SizedBox(height: 6),
              ReviewsSection(place: ReviewPlace.stay, id: d.card.id),
              const SizedBox(height: 16),
              MelaCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(Icons.shield_rounded, color: AppColors.leaf),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Exact address and the host’s number come after you '
                        'book. Every host is selfie + ID verified, and has '
                        'promised no cameras inside rooms or bathrooms.',
                        style: MelaText.muted(context, size: 12),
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
  }

  Widget _label(BuildContext context, String t) => Text(
    t.toUpperCase(),
    style: MelaText.muted(
      context,
      size: 11,
    ).copyWith(fontWeight: FontWeight.w800, letterSpacing: 0.8),
  );

  Widget _rule(IconData icon, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.accent),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: const TextStyle(color: AppColors.fg)),
        ),
      ],
    ),
  );
}

class _HostCard extends StatelessWidget {
  const _HostCard({required this.host});
  final StayHost host;

  @override
  Widget build(BuildContext context) {
    return MelaCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.accentSoft,
            child: Text(
              host.firstName.isEmpty ? '?' : host.firstName[0],
              style: const TextStyle(
                color: AppColors.accent,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hosted by ${host.firstName}',
                  style: const TextStyle(
                    color: AppColors.fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  [
                    if (host.selfieVerified && host.idVerified)
                      'Selfie + ID verified ✓',
                    if (host.memberSince != null)
                      'On Rasa since ${host.memberSince}',
                  ].join(' · '),
                  style: MelaText.muted(context, size: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dates, guests, the live price, and Reserve.
class _ReserveBar extends StatelessWidget {
  const _ReserveBar({required this.state});
  final StayDetailState state;

  Future<void> _pickDates(BuildContext context) async {
    final bloc = context.read<StayDetailBloc>();
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final unavailable = state.detail?.unavailable ?? const <NightRange>[];
    bool taken(DateTime day) {
      final d = isoDay(day);
      return unavailable.any(
        (r) => d.compareTo(r.from) >= 0 && d.compareTo(r.to) < 0,
      );
    }

    final picked = await showDateRangePicker(
      context: context,
      firstDate: start,
      lastDate: start.add(const Duration(days: 365)),
      helpText: 'Pick your nights',
      saveText: 'Done',
      selectableDayPredicate: (day, from, to) =>
          !taken(day) || (from != null && to == null),
    );
    if (picked == null || !picked.end.isAfter(picked.start)) return;
    bloc.add(StayDatesPicked(isoDay(picked.start), isoDay(picked.end)));
  }

  @override
  Widget build(BuildContext context) {
    final s = state;
    final d = s.detail!;
    final q = s.quote;
    final bloc = context.read<StayDetailBloc>();
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  key: const Key('stay_pickDates'),
                  onTap: () => _pickDates(context),
                  child: Text(
                    s.checkIn == null
                        ? 'Pick dates 📅'
                        : stayRange(s.checkIn!, s.checkOut!),
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Fewer guests',
                icon: const Icon(
                  Icons.remove_circle_outline,
                  color: AppColors.muted,
                ),
                onPressed: s.guests > 1
                    ? () => bloc.add(StayGuestsPicked(s.guests - 1))
                    : null,
              ),
              Text(
                '${s.guests} 👤',
                style: const TextStyle(color: AppColors.fg),
              ),
              IconButton(
                tooltip: 'More guests',
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: AppColors.muted,
                ),
                onPressed: s.guests < d.card.maxGuests
                    ? () => bloc.add(StayGuestsPicked(s.guests + 1))
                    : null,
              ),
            ],
          ),
          if (q != null && q.available) ...[
            _line(
              '${inr(q.price.nightlyMinor)} × ${q.price.nights} night${q.price.nights == 1 ? '' : 's'}',
              inr(q.price.subtotalMinor),
            ),
            if (q.price.cleaningFeeMinor > 0)
              _line('Cleaning', inr(q.price.cleaningFeeMinor)),
            if (q.price.gstMinor > 0) _line('GST', inr(q.price.gstMinor)),
          ],
          if (s.quoteError != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                s.quoteError!,
                key: const Key('stay_quoteError'),
                style: const TextStyle(color: AppColors.danger, fontSize: 12),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  q != null && q.available
                      ? '${inr(q.price.totalMinor)} total'
                      : '${inr(d.card.pricePerNightMinor)} / night',
                  style: const TextStyle(
                    color: AppColors.fg,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              MelaButton(
                key: const Key('stay_reserve'),
                label: d.isMine
                    ? 'Your listing'
                    : (q?.instantBook ?? d.card.instantBook)
                    ? 'Reserve'
                    : 'Request to book',
                expand: false,
                isLoading: s.reserving || s.quoting,
                onPressed: s.canReserve
                    ? () => bloc.add(
                        StayReservePressed(contact: _contact(context)),
                      )
                    : (s.checkIn == null ? () => _pickDates(context) : null),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String? _contact(BuildContext context) {
    final phone = context.read<AuthBloc>().state.user?.phone;
    return phone == null ? null : '+$phone';
  }

  Widget _line(String a, String b) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Row(
      children: [
        Expanded(
          child: Text(
            a,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
        ),
        Text(b, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
      ],
    ),
  );
}
