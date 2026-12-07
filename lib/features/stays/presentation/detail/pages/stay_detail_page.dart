import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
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
import '../../widgets/stay_words.dart';
import '../../widgets/stays_failure_message.dart';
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

  /// The snackbar line for [s.notice].
  String _noticeText(BuildContext context, StayDetailState s) {
    final words = context.l10n.stays;
    return switch (s.notice!) {
      StayDetailNotice.bookingFailed ||
      StayDetailNotice.paymentRefused => staysFailureMessage(
        context.l10n,
        s.noticeFailure,
        fallback: context.l10n.common.somethingBroke,
      ),
      StayDetailNotice.paymentCancelled => words.paymentCancelledHeld,
      StayDetailNotice.paymentFailed => words.paymentFailedHeld,
      StayDetailNotice.paidCheckTrips => words.paidSeeTrips,
    };
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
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
            } else if (s.notice != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(_noticeText(context, s))));
            }
          },
        ),
        BlocListener<StayDetailBloc, StayDetailState>(
          listenWhen: (a, b) => a.verifyTick != b.verifyTick,
          listener: (context, s) async {
            final navigator = Navigator.of(context);
            final go = await AppInfoSheet.show(
              context,
              title: words.verifyFirstTitle,
              icon: Icons.verified_rounded,
              message: words.verifyFirstBody,
              actionLabel: words.verifySelfie,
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
          title: Text(
            words.detailTitle,
            style: const TextStyle(
              color: AppColors.fg,
              fontWeight: FontWeight.w700,
            ),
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
                  errorMessage: staysFailureMessage(
                    context.l10n,
                    s.failure,
                    fallback: words.loadStayFailed,
                  ),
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
    final words = context.l10n.stays;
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
                words.kindIn(words.kind(c.kind), c.place),
                style: MelaText.muted(context),
              ),
              const SizedBox(height: 4),
              Text(
                [
                  words.guestCount(c.maxGuests),
                  words.bedroomCount(c.bedrooms),
                  words.bedCount(c.beds),
                  words.bathCount(c.bathrooms),
                ].join(' · '),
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
                _label(context, words.amenitiesTitle),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final a in d.amenities)
                      MelaPill(
                        label: words.amenityNamed(a),
                        tone: PillTone.leaf,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              _label(context, words.houseRules),
              const SizedBox(height: 6),
              _rule(
                Icons.login_rounded,
                words.checkInOut(
                  clock12(d.rules.checkInFrom),
                  clock12(d.rules.checkOutBy),
                ),
              ),
              _rule(
                d.rules.coupleFriendly
                    ? Icons.favorite_rounded
                    : Icons.info_outline_rounded,
                d.rules.coupleFriendly
                    ? words.couplesWelcome
                    : words.askAboutCouples,
              ),
              _rule(
                Icons.badge_rounded,
                d.rules.localIdsAccepted
                    ? words.localIdsAccepted
                    : words.localIdsMaybeNot,
              ),
              _rule(
                Icons.smoke_free_rounded,
                d.rules.smokingAllowed ? words.smokingAllowed : words.noSmoking,
              ),
              _rule(
                Icons.pets_rounded,
                d.rules.petsAllowed ? words.petsWelcome : words.noPets,
              ),
              _rule(Icons.celebration_rounded, words.noParties),
              _rule(
                Icons.nights_stay_rounded,
                d.minNights > 1
                    ? words.minNightsRule(d.minNights)
                    : words.overnightOnly,
              ),
              if (d.rules.extra.isNotEmpty)
                _rule(Icons.notes_rounded, d.rules.extra),
              const SizedBox(height: 16),
              _label(context, words.cancellationPolicy),
              const SizedBox(height: 6),
              Text(d.cancellationLine, style: MelaText.muted(context)),
              const SizedBox(height: 16),
              _label(context, words.reviews),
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
                        words.privacyNote,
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
    final words = context.l10n.stays;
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
                  words.hostedBy(host.firstName),
                  style: const TextStyle(
                    color: AppColors.fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  [
                    if (host.selfieVerified && host.idVerified)
                      words.selfieIdVerified,
                    if (host.memberSince != null)
                      words.onRasaSince(host.memberSince!),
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
      helpText: context.l10n.stays.pickYourNights,
      saveText: context.l10n.common.done,
      selectableDayPredicate: (day, from, to) =>
          !taken(day) || (from != null && to == null),
    );
    if (picked == null || !picked.end.isAfter(picked.start)) return;
    bloc.add(StayDatesPicked(isoDay(picked.start), isoDay(picked.end)));
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final s = state;
    final d = s.detail!;
    final q = s.quote;
    final bloc = context.read<StayDetailBloc>();
    final quoteProblem = s.quoteFailure != null
        ? staysFailureMessage(
            context.l10n,
            s.quoteFailure,
            fallback: context.l10n.common.somethingBroke,
          )
        : s.datesTaken
        ? words.datesTaken
        : null;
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
                        ? words.pickDates
                        : words.stayRange(s.checkIn!, s.checkOut!),
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: words.fewerGuests,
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
                tooltip: words.moreGuests,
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
              words.nightsTimesPrice(inr(q.price.nightlyMinor), q.price.nights),
              inr(q.price.subtotalMinor),
            ),
            if (q.price.cleaningFeeMinor > 0)
              _line(words.cleaningFee, inr(q.price.cleaningFeeMinor)),
            if (q.price.gstMinor > 0) _line(words.gst, inr(q.price.gstMinor)),
          ],
          if (quoteProblem != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                quoteProblem,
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
                      ? words.priceTotal(inr(q.price.totalMinor))
                      : words.pricePerNight(inr(d.card.pricePerNightMinor)),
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
                    ? words.yourListing
                    : (q?.instantBook ?? d.card.instantBook)
                    ? words.reserve
                    : words.requestToBook,
                expand: false,
                isLoading: s.reserving || s.quoting,
                onPressed: s.canReserve
                    ? () => bloc.add(
                        StayReservePressed(
                          contact: _contact(context),
                          description: words.paymentDescription(d.card.title),
                        ),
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
