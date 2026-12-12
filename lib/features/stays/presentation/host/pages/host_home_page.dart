import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/assets/app_assets.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/photo_card.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/section_header.dart';
import 'package:rasa/core/widgets/app_skeleton.dart';
import 'package:rasa/features/location/domain/entities/user_location.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/web/app_only.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../host_editor/pages/listing_editor_page.dart';
import '../../widgets/stays_failure_message.dart';
import '../bloc/host_home_bloc.dart';
import '../widgets/host_booking_card.dart';
import '../widgets/host_listing_row.dart';
import '../widgets/host_money.dart';
import '../widgets/host_past_guest.dart';
import '../widgets/host_verify_steps.dart';

/// "Host your home": verify once, list your place, answer guests, get paid.
class HostHomePage extends StatelessWidget {
  const HostHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // The website leaves this to the phone app.
    if (context.inBrowser) return const AppOnlyPage(feature: AppOnly.stays);
    return BlocProvider(
      create: (_) => sl<HostHomeBloc>()..add(const HostHomeOpened()),
      child: const _HostHomeView(),
    );
  }
}

class _HostHomeView extends StatelessWidget {
  const _HostHomeView();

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
    return BlocListener<HostHomeBloc, HostHomeState>(
      listenWhen: (a, b) => a.tick != b.tick && b.notice != null,
      listener: (context, s) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_noticeText(context, s)))),
      child: Scaffold(
        body: Column(
          children: [
            PageHeader(
              title: words.hostYourHome,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: BlocBuilder<HostHomeBloc, HostHomeState>(
                builder: (context, s) {
                  final bloc = context.read<HostHomeBloc>();
                  return switch (s.status) {
                    HostHomeStatus.initial || HostHomeStatus.loading =>
                      const AppSkeleton(child: _Dashboard(state: _placeholder)),
                    HostHomeStatus.failure => ReloadWidget(
                      errorMessage: staysFailureMessage(
                        context.l10n,
                        s.failure,
                        fallback: words.loadHostingFailed,
                      ),
                      onReload: () => bloc.add(const HostHomeOpened()),
                    ),
                    HostHomeStatus.ready => RefreshIndicator(
                      onRefresh: () async => bloc.add(const HostHomeOpened()),
                      child: _Dashboard(state: s),
                    ),
                  };
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fills the skeleton while the page loads; its words are never readable.
const _placeholder = HostHomeState(
  hostStatus: HostStatus(selfieVerified: true, idVerified: true),
  listings: [
    HostListing(
      id: '',
      status: StayListingStatus.live,
      draft: StayDraft(title: 'A quiet home', pricePerNightMinor: 150000),
    ),
  ],
);

class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.state});

  final HostHomeState state;

  Future<void> _open(BuildContext context, Widget page) async {
    final bloc = context.read<HostHomeBloc>();
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => page));
    bloc.add(const HostHomeOpened());
  }

  void _addListing(BuildContext context) {
    final c = cityNamed(context.read<LocationBloc>().state.city);
    _open(
      context,
      ListingEditorPage(
        fresh: StayDraft(city: c?.name ?? '', lat: c?.lat, lng: c?.lng),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final theme = Theme.of(context);
    final s = state;
    final isNew = s.listings.isEmpty;

    final sections = <List<Widget>>[
      // The till first, then whoever is waiting for an answer, then the rest.
      if (!s.hostStatus.canPublish)
        [
          HostVerifySteps(
            status: s.hostStatus,
            onOpen: (page) => _open(context, page),
          ),
        ],
      if (!isNew)
        [
          HostMoney(
            earnings: s.earnings,
            payout: s.hostStatus.payout,
            savingPayout: s.busyId == HostHomeBloc.payoutBusyId,
          ),
        ],
      if (s.requests.isNotEmpty)
        [
          _Counted(title: words.requestsTitle, count: s.requests.length),
          Text(
            words.answerIn24Hours,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          for (final b in s.requests)
            HostBookingCard(booking: b, busy: s.busyId == b.id),
        ],
      if (s.upcoming.isNotEmpty)
        [
          _Counted(title: words.upcomingGuests, count: s.upcoming.length),
          for (final b in s.upcoming)
            HostBookingCard(booking: b, busy: s.busyId == b.id),
        ],
      [
        if (isNew)
          _FirstListing(onAdd: () => _addListing(context))
        else ...[
          _Counted(title: words.yourListings, count: s.listings.length),
          for (final l in s.listings)
            HostListingRow(
              listing: l,
              busy: s.busyId == l.id,
              onEdit: () => _open(context, ListingEditorPage(listing: l)),
            ),
          const SizedBox(height: AppSpace.sm),
          PrimaryButton(
            key: const Key('host_addListing'),
            label: words.addListing,
            leadingIcon: Icons.add_rounded,
            onPressed: () => _addListing(context),
          ),
        ],
      ],
      if (s.pastWithReviews.isNotEmpty)
        [
          SectionHeader(title: words.pastGuestsReviews),
          for (final b in s.pastWithReviews) HostPastGuest(booking: b),
        ],
    ];

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.sm,
        AppSpace.page,
        AppSpace.section,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, section) in sections.indexed) ...[
            Reveal(
              order: i,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: section,
              ),
            ),
            const SizedBox(height: AppSpace.xl),
          ],
          Text(
            words.hostTerms(s.earnings.commissionPercent),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// A section's title with how many it holds at the end.
class _Counted extends StatelessWidget {
  const _Counted({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: SectionHeader(title: title)),
      const SizedBox(width: AppSpace.md),
      FireTile(number: count, size: 36),
    ],
  );
}

/// Before the first listing: what hosting is, and where it starts.
class _FirstListing extends StatelessWidget {
  const _FirstListing({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 230,
          child: PhotoCard(
            url: null,
            asset: AppAssets.staysPhoto,
            title: words.hostYourHome,
            large: true,
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        Text(words.noListingsYet, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: AppSpace.page),
        PrimaryButton(
          key: const Key('host_addListing'),
          label: words.addListing,
          onPressed: onAdd,
        ),
      ],
    );
  }
}
