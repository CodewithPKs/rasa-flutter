import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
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

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<HostHomeBloc, HostHomeState>(
          listenWhen: (a, b) => a.tick != b.tick && b.notice.isNotEmpty,
          listener: (context, s) => ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(s.notice))),
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          iconTheme: const IconThemeData(color: AppColors.fg),
          title: const Text(
            'Host your home',
            style: TextStyle(color: AppColors.fg, fontWeight: FontWeight.w700),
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
                  errorMessage: s.failure?.message ?? 'Couldn’t load',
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
                      _label(context, 'NEW REQUESTS — ANSWER WITHIN 24 HOURS'),
                      for (final b in s.requests) _booking(context, s, b),
                      const SizedBox(height: 8),
                    ],
                    if (s.upcoming.isNotEmpty) ...[
                      _label(context, 'UPCOMING GUESTS'),
                      for (final b in s.upcoming) _booking(context, s, b),
                      const SizedBox(height: 8),
                    ],
                    if (s.pastWithReviews.isNotEmpty) ...[
                      _label(context, 'PAST GUESTS — REVIEWS'),
                      for (final b in s.pastWithReviews) _past(context, b),
                      const SizedBox(height: 8),
                    ],
                    _label(context, 'YOUR LISTINGS'),
                    if (s.listings.isEmpty)
                      MelaCard(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'List a spare room or your whole place. Overnight '
                          'stays only; you set the price, rules and dates.',
                          style: MelaText.muted(context),
                        ),
                      ),
                    for (final l in s.listings) _listing(context, s, l),
                    const SizedBox(height: 12),
                    MelaButton(
                      key: const Key('host_addListing'),
                      label: 'Add a listing',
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
                      'Rasa keeps ${s.earnings.commissionPercent}% of each stay. '
                      'Your share is paid after the guest checks out. Some '
                      'states ask homestays to register and to report guests '
                      '(foreign guests need Form C within 24 hours) — '
                      'check your local rules.',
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
    child: Text(t, style: MelaText.muted(context, size: 12)),
  );

  Widget _verifySteps(BuildContext context, HostStatus st) {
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
          Text('Verify once to go live', style: MelaText.h3(context)),
          Text(
            'Guests are trusting your home and you’re trusting them. A person '
            'at Rasa checks both — it’s free.',
            style: MelaText.muted(context, size: 12),
          ),
          step(
            const Key('host_stepSelfie'),
            st.selfieVerified,
            '1. Selfie check',
            '30 seconds — copy a pose',
            const VerifyPage(),
          ),
          step(
            const Key('host_stepId'),
            st.idVerified,
            '2. Government ID',
            'Photo deleted after the check',
            const IdVerifyPage(),
          ),
          Text(
            'You can fill in your listing now and publish once both are ✓.',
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
          cell('Upcoming', e.upcomingMinor),
          cell('Due to you', e.dueMinor),
          cell('Paid', e.paidMinor),
        ],
      ),
    );
  }

  Widget _payout(BuildContext context, HostHomeState s) {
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
                  p.isSet
                      ? 'Paid to ${p.upiId}'
                      : 'Add your UPI ID to get paid',
                  key: const Key('host_payoutTitle'),
                  style: const TextStyle(
                    color: AppColors.fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  p.isSet
                      ? p.accountName
                      : 'Your share is sent here after each checkout.',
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
                    p.isSet ? 'Change' : 'Add',
                    style: const TextStyle(color: AppColors.accent),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _listing(BuildContext context, HostHomeState s, HostListing l) {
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
                        l.draft.title.isEmpty ? 'Untitled' : l.draft.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.fg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${inr(l.draft.pricePerNightMinor)} / night · ${l.bookingCount} booking${l.bookingCount == 1 ? '' : 's'}',
                        style: MelaText.muted(context, size: 12),
                      ),
                      const SizedBox(height: 4),
                      MelaPill(
                        label: l.status.label,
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
                    label: 'Edit',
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
                      label: 'Publish',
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
                          ? 'Pause'
                          : 'Resume',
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
              stayRange(b.checkIn, b.checkOut),
              style: MelaText.muted(context, size: 12),
            ),
            if (r.canReview) ...[
              const SizedBox(height: 8),
              MelaButton(
                key: Key('host_review_${b.id}'),
                label: 'Review ${b.guestFirstName}',
                style: MelaButtonStyle.line,
                height: 40,
                onPressed: () async {
                  final bloc = context.read<HostHomeBloc>();
                  final messenger = ScaffoldMessenger.of(context);
                  final saved = await RateSheet.show(
                    context,
                    target: ReviewTarget.guest,
                    id: b.id,
                    title: 'How was ${b.guestFirstName}?',
                    subtitle:
                        '${b.stayTitle} · ${stayRange(b.checkIn, b.checkOut)}',
                  );
                  if (saved == null) return;
                  bloc.add(const HostHomeOpened());
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        saved.publishedAt != null
                            ? 'Thanks! Both reviews are public now ⭐'
                            : 'Thanks! It shows once the guest reviews too, or in 14 days.',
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
                    ? 'You rated ${b.guestFirstName} ${'★' * r.mine!.rating} — hidden until they review too'
                    : 'You rated ${b.guestFirstName} ${'★' * r.mine!.rating}',
                style: MelaText.muted(context, size: 12),
              ),
            ],
            if (r.theirs != null) ...[
              const SizedBox(height: 10),
              Text(
                'What ${b.guestFirstName} said about your home',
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
              '${b.guestFirstName}${b.guestVerified ? ' ✓' : ''} · ${b.guests} guest${b.guests == 1 ? '' : 's'}',
              style: const TextStyle(
                color: AppColors.fg,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${b.stayTitle} · ${stayRange(b.checkIn, b.checkOut)}',
              style: MelaText.muted(context, size: 12),
            ),
            Text(
              b.guestRatingCount > 0
                  ? '★ ${b.guestRatingAvg.toStringAsFixed(1)} from ${b.guestRatingCount} host${b.guestRatingCount == 1 ? '' : 's'}'
                  : 'New guest — no host reviews yet',
              key: Key('host_guestRating_${b.id}'),
              style: MelaText.muted(context, size: 12),
            ),
            Text(
              'You earn ${inr(b.hostEarningMinor)} · ${b.status.label}',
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
                      label: 'Decline',
                      style: MelaButtonStyle.line,
                      height: 40,
                      onPressed: busy
                          ? null
                          : () async {
                              final reason = await _ReasonSheet.show(
                                context,
                                title: 'Decline this request?',
                                hint: 'Optional: tell the guest why',
                                action: 'Decline — full refund',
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
                      label: 'Accept',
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
                        label: 'Call',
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
                      label: 'Check in',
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
                    tooltip: 'Cancel this stay',
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      color: AppColors.muted,
                    ),
                    onPressed: () async {
                      final reason = await _ReasonSheet.show(
                        context,
                        title: 'Cancel this confirmed stay?',
                        hint: 'Tell the guest why (required)',
                        action: 'Cancel — guest fully refunded',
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

/// Ask for the guest's 4-digit check-in code.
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
          Text('Where should we pay you?', style: MelaText.h3(context)),
          const SizedBox(height: 4),
          Text(
            'Your share of each stay is sent to this UPI ID after the guest '
            'checks out. Check it twice — money sent to a wrong ID is hard '
            'to get back.',
            style: MelaText.muted(context, size: 12),
          ),
          const SizedBox(height: 12),
          KeyedSubtree(
            key: const Key('host_payoutUpiField'),
            child:
                UniversalFormField(
                  fieldType: UFFType.text,
                  label: 'UPI ID',
                  initialValue: _upi,
                  onChanged: (v) => setState(() {
                    _upi = '${v ?? ''}'.trim();
                    _touched = true;
                  }),
                ).build(
                  textInputConfig: TextInputConfig(
                    hintText: 'name@okaxis',
                    textInputType: TextInputType.emailAddress,
                    maxLength: 120,
                    errorText: _touched && _upi.isNotEmpty && !_upiOk
                        ? 'That doesn’t look like a UPI ID (name@bank)'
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
                  label: 'Name on the account',
                  initialValue: _name,
                  onChanged: (v) => setState(() => _name = '${v ?? ''}'),
                ).build(
                  textInputConfig: TextInputConfig(
                    hintText: 'As your bank shows it',
                    maxLength: 80,
                  ),
                ),
          ),
          const SizedBox(height: 12),
          MelaButton(
            key: const Key('host_payoutSave'),
            label: 'Save',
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
          Text('Guest’s check-in code', style: MelaText.h3(context)),
          const SizedBox(height: 4),
          Text(
            'Ask the guest for the 4 digits on their trip screen.',
            style: MelaText.muted(context, size: 12),
          ),
          const SizedBox(height: 12),
          KeyedSubtree(
            key: const Key('host_codeField'),
            child:
                UniversalFormField(
                  fieldType: UFFType.text,
                  label: 'Code',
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
            label: 'Check in',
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
            label: 'Reason',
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
