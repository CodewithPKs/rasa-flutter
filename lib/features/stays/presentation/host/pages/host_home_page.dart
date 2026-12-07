import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/features/location/domain/entities/user_location.dart';
import 'package:rasa/features/reviews/domain/entities/review_entities.dart';
import 'package:rasa/features/reviews/presentation/rate/widgets/rate_sheet.dart';
import 'package:rasa/features/reviews/presentation/widgets/review_tile.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/verification/presentation/id_verify/pages/id_verify_page.dart';
import 'package:rasa/features/verification/presentation/verify/pages/verify_page.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../host_editor/pages/listing_editor_page.dart';
import '../../widgets/stay_format.dart';
import '../../widgets/stay_words.dart';
import '../../widgets/stays_failure_message.dart';
import '../bloc/host_home_bloc.dart';

/// "Host your home": verify once, list your place, answer guests, get paid.
class HostHomePage extends StatelessWidget {
  const HostHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HostHomeBloc>()..add(const HostHomeOpened()),
      child: const _HostHomeView(),
    );
  }
}

class _HostHomeView extends StatelessWidget {
  const _HostHomeView();

  Future<void> _open(BuildContext context, Widget page) async {
    final bloc = context.read<HostHomeBloc>();
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    bloc.add(const HostHomeOpened());
  }

  /// The snackbar line for [s.notice].
  String _noticeText(BuildContext context, HostHomeState s) {
    final words = context.l10n.stays;
    return switch (s.notice!) {
      HostHomeNotice.failed => staysFailureMessage(
        context.l10n,
        s.noticeFailure,
        fallback: context.l10n.common.somethingBroke,
      ),
      HostHomeNotice.dialerFailed => words.dialerFailed,
      HostHomeNotice.payoutSaved => words.payoutSaved,
      HostHomeNotice.paused => words.listingPausedNotice,
      HostHomeNotice.resumed => words.liveAgain,
      HostHomeNotice.live => words.liveNow,
      HostHomeNotice.inReview => words.inReview,
      HostHomeNotice.accepted => words.bookingAccepted,
      HostHomeNotice.declined => words.bookingDeclined,
      HostHomeNotice.checkedIn => words.guestCheckedIn,
      HostHomeNotice.cancelled => words.bookingCancelledByHost,
    };
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    return MultiBlocListener(
      listeners: [
        BlocListener<HostHomeBloc, HostHomeState>(
          listenWhen: (a, b) => a.tick != b.tick && b.notice != null,
          listener: (context, s) => ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(_noticeText(context, s)))),
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          iconTheme: const IconThemeData(color: AppColors.fg),
          title: Text(
            words.hostYourHome,
            style: const TextStyle(
              color: AppColors.fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: MelaBackground(
          child: BlocBuilder<HostHomeBloc, HostHomeState>(
            builder: (context, s) {
              final bloc = context.read<HostHomeBloc>();
              if (s.status == HostHomeStatus.loading ||
                  s.status == HostHomeStatus.initial) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                );
              }
              if (s.status == HostHomeStatus.failure) {
                return ReloadWidget(
                  errorMessage: staysFailureMessage(
                    context.l10n,
                    s.failure,
                    fallback: words.loadHostingFailed,
                  ),
                  onReload: () => bloc.add(const HostHomeOpened()),
                );
              }
              return RefreshIndicator(
                color: AppColors.accent,
                onRefresh: () async => bloc.add(const HostHomeOpened()),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
                  children: [
                    if (!s.hostStatus.canPublish) ...[
                      _verifySteps(context, s.hostStatus),
                      const SizedBox(height: 14),
                    ],
                    if (s.listings.isNotEmpty) ...[
                      _earnings(context, s.earnings),
                      const SizedBox(height: 10),
                      _payout(context, s),
                      const SizedBox(height: 14),
                    ],
                    if (s.requests.isNotEmpty) ...[
                      _label(context, words.newRequests),
                      for (final b in s.requests) _booking(context, s, b),
                      const SizedBox(height: 8),
                    ],
                    if (s.upcoming.isNotEmpty) ...[
                      _label(context, words.upcomingGuests),
                      for (final b in s.upcoming) _booking(context, s, b),
                      const SizedBox(height: 8),
                    ],
                    if (s.pastWithReviews.isNotEmpty) ...[
                      _label(context, words.pastGuestsReviews),
                      for (final b in s.pastWithReviews) _past(context, b),
                      const SizedBox(height: 8),
                    ],
                    _label(context, words.yourListings),
                    if (s.listings.isEmpty)
                      MelaCard(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          words.noListingsYet,
                          style: MelaText.muted(context),
                        ),
                      ),
                    for (final l in s.listings) _listing(context, s, l),
                    const SizedBox(height: 12),
                    MelaButton(
                      key: const Key('host_addListing'),
                      label: words.addListing,
                      icon: Icons.add_home_rounded,
                      onPressed: () {
                        final city = context.read<LocationBloc>().state.city;
                        final c = cityNamed(city);
                        _open(
                          context,
                          ListingEditorPage(
                            fresh: StayDraft(
                              city: c?.name ?? '',
                              lat: c?.lat,
                              lng: c?.lng,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    Text(
                      words.hostTerms(s.earnings.commissionPercent),
                      style: MelaText.muted(context, size: 11),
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

  Widget _label(BuildContext context, String t) => Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 4),
    child: Text(t.toUpperCase(), style: MelaText.muted(context, size: 12)),
  );

  Widget _verifySteps(BuildContext context, HostStatus st) {
    final words = context.l10n.stays;
    Widget step(Key key, bool done, String title, String sub, Widget page) =>
        ListTile(
          key: key,
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            color: done ? AppColors.leaf : AppColors.muted,
          ),
          title: Text(
            title,
            style: const TextStyle(
              color: AppColors.fg,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(sub, style: MelaText.muted(context, size: 12)),
          trailing: done
              ? null
              : const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          onTap: done ? null : () => _open(context, page),
        );
    return MelaCard(
      key: const Key('host_verifySteps'),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(words.verifyOnceToGoLive, style: MelaText.h3(context)),
          Text(words.verifyWhy, style: MelaText.muted(context, size: 12)),
          step(
            const Key('host_stepSelfie'),
            st.selfieVerified,
            words.stepSelfie,
            words.stepSelfieHint,
            const VerifyPage(),
          ),
          step(
            const Key('host_stepId'),
            st.idVerified,
            words.stepId,
            words.stepIdHint,
            const IdVerifyPage(),
          ),
          Text(
            words.verifyThenPublish,
            style: MelaText.muted(context, size: 11),
          ),
        ],
      ),
    );
  }

  Widget _earnings(BuildContext context, HostEarnings e) {
    Widget cell(String label, int minor) => Expanded(
      child: Column(
        children: [
          Text(
            inr(minor),
            style: const TextStyle(
              color: AppColors.fg,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          Text(label, style: MelaText.muted(context, size: 11)),
        ],
      ),
    );
    return MelaCard(
      key: const Key('host_earnings'),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Row(
        children: [
          cell(context.l10n.stays.earningsUpcoming, e.upcomingMinor),
          cell(context.l10n.stays.earningsDue, e.dueMinor),
          cell(context.l10n.stays.earningsPaid, e.paidMinor),
        ],
      ),
    );
  }

  Widget _payout(BuildContext context, HostHomeState s) {
    final words = context.l10n.stays;
    final p = s.hostStatus.payout;
    final busy = s.busyId == HostHomeBloc.payoutBusyId;
    return MelaCard(
      key: const Key('host_payout'),
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      child: Row(
        children: [
          Icon(
            p.isSet
                ? Icons.account_balance_wallet_rounded
                : Icons.error_outline_rounded,
            color: p.isSet ? AppColors.leaf : AppColors.accent,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.isSet ? words.paidTo(p.upiId) : words.addUpiToGetPaid,
                  key: const Key('host_payoutTitle'),
                  style: const TextStyle(
                    color: AppColors.fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  p.isSet ? p.accountName : words.payoutAfterCheckout,
                  style: MelaText.muted(context, size: 12),
                ),
              ],
            ),
          ),
          busy
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.accent,
                    ),
                  ),
                )
              : TextButton(
                  key: const Key('host_payoutEdit'),
                  onPressed: () async {
                    final bloc = context.read<HostHomeBloc>();
                    final next = await _PayoutSheet.show(context, p);
                    if (next != null) bloc.add(HostPayoutSaved(next));
                  },
                  child: Text(
                    p.isSet ? words.change : words.add,
                    style: const TextStyle(color: AppColors.accent),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _listing(BuildContext context, HostHomeState s, HostListing l) {
    final words = context.l10n.stays;
    final bloc = context.read<HostHomeBloc>();
    final busy = s.busyId == l.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MelaCard(
        key: Key('host_listing_${l.id}'),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: ArtImage(
                      url: l.draft.photos.isEmpty ? null : l.draft.photos.first,
                      seed: l.draft.title.length,
                      icon: Icons.house_rounded,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.draft.title.isEmpty ? words.untitled : l.draft.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.fg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        [
                          words.pricePerNight(inr(l.draft.pricePerNightMinor)),
                          words.bookingCount(l.bookingCount),
                        ].join(' · '),
                        style: MelaText.muted(context, size: 12),
                      ),
                      const SizedBox(height: 4),
                      MelaPill(
                        label: words.listingStatus(l.status),
                        tone: l.status == StayListingStatus.live
                            ? PillTone.leaf
                            : l.status == StayListingStatus.suspended
                            ? PillTone.rose
                            : PillTone.glass,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (l.moderationNote.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l.moderationNote,
                  style: const TextStyle(color: AppColors.accent, fontSize: 12),
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: MelaButton(
                    key: Key('host_edit_${l.id}'),
                    label: words.edit,
                    style: MelaButtonStyle.line,
                    height: 40,
                    onPressed: () =>
                        _open(context, ListingEditorPage(listing: l)),
                  ),
                ),
                const SizedBox(width: 8),
                if (l.status == StayListingStatus.draft)
                  Expanded(
                    child: MelaButton(
                      key: Key('host_publish_${l.id}'),
                      label: words.publish,
                      height: 40,
                      isLoading: busy,
                      onPressed: () =>
                          _open(context, ListingEditorPage(listing: l)),
                    ),
                  ),
                if (l.status == StayListingStatus.live ||
                    l.status == StayListingStatus.paused)
                  Expanded(
                    child: MelaButton(
                      key: Key('host_pause_${l.id}'),
                      label: l.status == StayListingStatus.live
                          ? words.pause
                          : words.resume,
                      style: MelaButtonStyle.line,
                      height: 40,
                      isLoading: busy,
                      onPressed: () => bloc.add(
                        HostListingPauseToggled(
                          l.id,
                          paused: l.status == StayListingStatus.live,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// A finished stay: review the guest, see what they said about the home.
  Widget _past(BuildContext context, HostBooking b) {
    final words = context.l10n.stays;
    final r = b.review;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MelaCard(
        key: Key('host_past_${b.id}'),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${b.guestFirstName} · ${b.stayTitle}',
              style: const TextStyle(
                color: AppColors.fg,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              words.stayRange(b.checkIn, b.checkOut),
              style: MelaText.muted(context, size: 12),
            ),
            if (r.canReview) ...[
              const SizedBox(height: 8),
              MelaButton(
                key: Key('host_review_${b.id}'),
                label: words.reviewGuest(b.guestFirstName),
                style: MelaButtonStyle.line,
                height: 40,
                onPressed: () async {
                  final bloc = context.read<HostHomeBloc>();
                  final messenger = ScaffoldMessenger.of(context);
                  final saved = await RateSheet.show(
                    context,
                    target: ReviewTarget.guest,
                    id: b.id,
                    title: words.howWasGuest(b.guestFirstName),
                    subtitle:
                        '${b.stayTitle} · ${words.stayRange(b.checkIn, b.checkOut)}',
                  );
                  if (saved == null) return;
                  bloc.add(const HostHomeOpened());
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        saved.publishedAt != null
                            ? words.reviewsPublic
                            : words.reviewShowsAfterGuest,
                      ),
                    ),
                  );
                },
              ),
            ],
            if (r.mine != null) ...[
              const SizedBox(height: 8),
              Text(
                r.mine!.publishedAt == null
                    ? words.youRatedHidden(
                        b.guestFirstName,
                        '★' * r.mine!.rating,
                      )
                    : words.youRated(b.guestFirstName, '★' * r.mine!.rating),
                style: MelaText.muted(context, size: 12),
              ),
            ],
            if (r.theirs != null) ...[
              const SizedBox(height: 10),
              Text(
                words.guestSaidAboutHome(b.guestFirstName),
                style: MelaText.muted(context, size: 12),
              ),
              const SizedBox(height: 6),
              ReviewTile(review: r.theirs!, target: ReviewTarget.stay),
            ],
          ],
        ),
      ),
    );
  }

  Widget _booking(BuildContext context, HostHomeState s, HostBooking b) {
    final words = context.l10n.stays;
    final bloc = context.read<HostHomeBloc>();
    final busy = s.busyId == b.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MelaCard(
        key: Key('host_booking_${b.id}'),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${b.guestFirstName}${b.guestVerified ? ' ✓' : ''} · ${words.guestCount(b.guests)}',
              style: const TextStyle(
                color: AppColors.fg,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${b.stayTitle} · ${words.stayRange(b.checkIn, b.checkOut)}',
              style: MelaText.muted(context, size: 12),
            ),
            Text(
              b.guestRatingCount > 0
                  ? words.guestRating(
                      b.guestRatingAvg.toStringAsFixed(1),
                      b.guestRatingCount,
                    )
                  : words.newGuestNoReviews,
              key: Key('host_guestRating_${b.id}'),
              style: MelaText.muted(context, size: 12),
            ),
            Text(
              [
                words.youEarn(inr(b.hostEarningMinor)),
                words.tripStatus(b.status),
              ].join(' · '),
              style: MelaText.muted(context, size: 12),
            ),
            if (b.note.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '“${b.note}”',
                  style: const TextStyle(color: AppColors.fg),
                ),
              ),
            const SizedBox(height: 8),
            if (b.status == TripStatus.requested)
              Row(
                children: [
                  Expanded(
                    child: MelaButton(
                      key: Key('host_decline_${b.id}'),
                      label: words.decline,
                      style: MelaButtonStyle.line,
                      height: 40,
                      onPressed: busy
                          ? null
                          : () async {
                              final reason = await _ReasonSheet.show(
                                context,
                                title: words.declineQuestion,
                                hint: words.declineReasonHint,
                                action: words.declineFullRefund,
                                required: false,
                              );
                              if (reason != null) {
                                bloc.add(HostBookingDeclined(b.id, reason));
                              }
                            },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: MelaButton(
                      key: Key('host_accept_${b.id}'),
                      label: words.accept,
                      height: 40,
                      isLoading: busy,
                      onPressed: () => bloc.add(HostBookingAccepted(b.id)),
                    ),
                  ),
                ],
              ),
            if (b.status == TripStatus.confirmed)
              Row(
                children: [
                  if (b.guestPhone.isNotEmpty)
                    Expanded(
                      child: MelaButton(
                        label: words.call,
                        icon: Icons.call_rounded,
                        style: MelaButtonStyle.line,
                        height: 40,
                        onPressed: () =>
                            bloc.add(HostCallGuestPressed(b.guestPhone)),
                      ),
                    ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: MelaButton(
                      key: Key('host_checkIn_${b.id}'),
                      label: words.checkIn,
                      height: 40,
                      isLoading: busy,
                      onPressed: () async {
                        final code = await _CodeSheet.show(context);
                        if (code != null) {
                          bloc.add(HostGuestCheckedIn(b.id, code));
                        }
                      },
                    ),
                  ),
                  IconButton(
                    tooltip: words.cancelThisStay,
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      color: AppColors.muted,
                    ),
                    onPressed: () async {
                      final reason = await _ReasonSheet.show(
                        context,
                        title: words.hostCancelQuestion,
                        hint: words.hostCancelReasonHint,
                        action: words.hostCancelFullRefund,
                        required: true,
                      );
                      if (reason != null) {
                        bloc.add(HostBookingCancelled(b.id, reason));
                      }
                    },
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// UPI ID + the name on the account; null when dismissed.
class _PayoutSheet extends StatefulWidget {
  const _PayoutSheet(this.current);
  final HostPayout current;

  static Future<HostPayout?> show(BuildContext context, HostPayout current) =>
      showModalBottomSheet<HostPayout>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        backgroundColor: AppColors.surface,
        builder: (_) => _PayoutSheet(current),
      );

  @override
  State<_PayoutSheet> createState() => _PayoutSheetState();
}

class _PayoutSheetState extends State<_PayoutSheet> {
  late String _upi = widget.current.upiId;
  late String _name = widget.current.accountName;
  bool _touched = false;

  bool get _upiOk => HostPayout.validUpi(_upi);
  bool get _ok => _upiOk && _name.trim().length >= 2;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(words.payoutTitle, style: MelaText.h3(context)),
          const SizedBox(height: 4),
          Text(words.payoutBody, style: MelaText.muted(context, size: 12)),
          const SizedBox(height: 12),
          KeyedSubtree(
            key: const Key('host_payoutUpiField'),
            child:
                UniversalFormField(
                  fieldType: UFFType.text,
                  label: words.upiId,
                  initialValue: _upi,
                  onChanged: (v) => setState(() {
                    _upi = '${v ?? ''}'.trim();
                    _touched = true;
                  }),
                ).build(
                  textInputConfig: TextInputConfig(
                    hintText: words.upiIdHint,
                    textInputType: TextInputType.emailAddress,
                    maxLength: 120,
                    errorText: _touched && _upi.isNotEmpty && !_upiOk
                        ? words.upiIdInvalid
                        : null,
                  ),
                ),
          ),
          const SizedBox(height: 8),
          KeyedSubtree(
            key: const Key('host_payoutNameField'),
            child:
                UniversalFormField(
                  fieldType: UFFType.text,
                  label: words.accountName,
                  initialValue: _name,
                  onChanged: (v) => setState(() => _name = '${v ?? ''}'),
                ).build(
                  textInputConfig: TextInputConfig(
                    hintText: words.accountNameHint,
                    maxLength: 80,
                  ),
                ),
          ),
          const SizedBox(height: 12),
          MelaButton(
            key: const Key('host_payoutSave'),
            label: context.l10n.common.save,
            onPressed: _ok
                ? () => Navigator.of(context).pop(
                    HostPayout(upiId: _upi.trim(), accountName: _name.trim()),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

/// Ask for the guest's 4-digit check-in code; null when dismissed.
class _CodeSheet extends StatefulWidget {
  const _CodeSheet();

  static Future<String?> show(BuildContext context) =>
      showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        backgroundColor: AppColors.surface,
        builder: (_) => const _CodeSheet(),
      );

  @override
  State<_CodeSheet> createState() => _CodeSheetState();
}

class _CodeSheetState extends State<_CodeSheet> {
  String _code = '';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.l10n.stays.guestCodeTitle, style: MelaText.h3(context)),
          const SizedBox(height: 4),
          Text(
            context.l10n.stays.guestCodeBody,
            style: MelaText.muted(context, size: 12),
          ),
          const SizedBox(height: 12),
          KeyedSubtree(
            key: const Key('host_codeField'),
            child:
                UniversalFormField(
                  fieldType: UFFType.text,
                  label: context.l10n.stays.codeLabel,
                  initialValue: '',
                  onChanged: (v) => setState(() => _code = '${v ?? ''}'),
                ).build(
                  textInputConfig: TextInputConfig(
                    hintText: '1234',
                    textInputType: TextInputType.number,
                    maxLength: 4,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
          ),
          const SizedBox(height: 12),
          MelaButton(
            key: const Key('host_codeConfirm'),
            label: context.l10n.stays.checkIn,
            onPressed: _code.length == 4
                ? () => Navigator.of(context).pop(_code)
                : null,
          ),
        ],
      ),
    );
  }
}

/// Ask for a reason; null when dismissed.
class _ReasonSheet extends StatefulWidget {
  const _ReasonSheet({
    required this.title,
    required this.hint,
    required this.action,
    required this.required,
  });
  final String title;
  final String hint;
  final String action;
  final bool required;

  static Future<String?> show(
    BuildContext context, {
    required String title,
    required String hint,
    required String action,
    required bool required,
  }) => showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (_) => _ReasonSheet(
      title: title,
      hint: hint,
      action: action,
      required: required,
    ),
  );

  @override
  State<_ReasonSheet> createState() => _ReasonSheetState();
}

class _ReasonSheetState extends State<_ReasonSheet> {
  String _reason = '';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.title, style: MelaText.h3(context)),
          const SizedBox(height: 12),
          UniversalFormField(
            fieldType: UFFType.text,
            label: context.l10n.stays.reason,
            initialValue: '',
            onChanged: (v) => setState(() => _reason = '${v ?? ''}'),
          ).build(
            textInputConfig: TextInputConfig(
              hintText: widget.hint,
              maxLines: 3,
              maxLength: 300,
            ),
          ),
          const SizedBox(height: 12),
          MelaButton(
            label: widget.action,
            style: MelaButtonStyle.pink,
            onPressed: widget.required && _reason.trim().isEmpty
                ? null
                : () => Navigator.of(context).pop(_reason.trim()),
          ),
        ],
      ),
    );
  }
}
