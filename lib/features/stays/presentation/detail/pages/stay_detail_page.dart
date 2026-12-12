import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';
import 'package:rasa/features/saved/presentation/widgets/place_photo_header.dart';
import 'package:rasa/core/widgets/app_skeleton.dart';
import 'package:rasa/features/saved/presentation/bloc/saved_bloc.dart';
import 'package:rasa/features/verification/presentation/verify/pages/verify_page.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/web/app_only.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../trips/pages/trip_detail_page.dart';
import '../../widgets/stay_card.dart';
import '../../widgets/stay_format.dart';
import '../../widgets/stays_failure_message.dart';
import '../bloc/stay_detail_bloc.dart';
import '../widgets/stay_about.dart';
import '../widgets/stay_booking.dart';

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
    // The website leaves this to the phone app.
    if (context.inBrowser) return const AppOnlyPage(feature: AppOnly.stays);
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

  void _onOutcome(BuildContext context, StayDetailState s) {
    final trip = s.bookedTrip;
    if (trip != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => TripDetailPage(tripId: trip.id, initial: trip),
        ),
      );
    } else if (s.notice != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_noticeText(context, s))));
    }
  }

  Future<void> _askToVerify(BuildContext context) async {
    final words = context.l10n.stays;
    final navigator = Navigator.of(context);
    final go = await AppInfoSheet.show(
      context,
      title: words.verifyFirstTitle,
      icon: Icons.verified_user_outlined,
      message: words.verifyFirstBody,
      actionLabel: words.verifySelfie,
    );
    if (go) {
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const VerifyPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<StayDetailBloc, StayDetailState>(
          listenWhen: (a, b) => a.tick != b.tick,
          listener: _onOutcome,
        ),
        BlocListener<StayDetailBloc, StayDetailState>(
          listenWhen: (a, b) => a.verifyTick != b.verifyTick,
          listener: (context, _) => _askToVerify(context),
        ),
        BlocListener<StayDetailBloc, StayDetailState>(
          listenWhen: (a, b) => a.detail == null && b.detail != null,
          listener: (context, s) => context.read<SavedBloc?>()?.add(
            PlaceOpened(savedStay(s.detail!.card)),
          ),
        ),
      ],
      child: BlocBuilder<StayDetailBloc, StayDetailState>(
        builder: (context, s) {
          final loading =
              s.status == StayDetailStatus.loading ||
              s.status == StayDetailStatus.initial;
          if (loading) return const Scaffold(body: _Loading());
          final detail = s.detail;
          if (s.status == StayDetailStatus.failure || detail == null) {
            return Scaffold(body: _Failed(state: s));
          }
          return Scaffold(
            body: _Loaded(state: s, detail: detail),
            bottomNavigationBar: StayReserveBar(state: s),
          );
        },
      ),
    );
  }
}

double _photoHeight(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return math.min(size.width * 0.95, size.height * 0.46);
}

class _Failed extends StatelessWidget {
  const _Failed({required this.state});

  final StayDetailState state;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      PageHeader(title: '', onBack: () => Navigator.of(context).maybePop()),
      Expanded(
        child: ReloadWidget(
          errorMessage: staysFailureMessage(
            context.l10n,
            state.failure,
            fallback: context.l10n.stays.loadStayFailed,
          ),
          onReload: () => context.read<StayDetailBloc>().add(
            StayDetailOpened(state.stayId),
          ),
        ),
      ),
    ],
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => CustomScrollView(
    physics: const NeverScrollableScrollPhysics(),
    slivers: [
      PlacePhotoHeader(
        title: '',
        photos: const [],
        height: _photoHeight(context),
        placeholderIcon: Icons.cottage_outlined,
      ),
      const SliverToBoxAdapter(
        child: AppSkeleton(
          child: StayIntro(
            detail: StayDetail(
              card: StayCard(
                id: '',
                title: 'A quiet home',
                area: 'The area',
                city: 'Your city',
                pricePerNightMinor: 150000,
              ),
              description: 'A few words about this home and what is near it.',
              host: StayHost(firstName: 'Host', memberSince: 2026),
            ),
          ),
        ),
      ),
    ],
  );
}

class _Loaded extends StatelessWidget {
  const _Loaded({required this.state, required this.detail});

  final StayDetailState state;
  final StayDetail detail;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final c = detail.card;
    return CustomScrollView(
      slivers: [
        PlacePhotoHeader(
          title: c.title,
          photos: c.photos,
          height: _photoHeight(context),
          place: savedStay(c),
          placeholderIcon: Icons.cottage_outlined,
          shareTooltip: words.share,
          onShare: () => sl<ExternalActions>().share(
            words.shareText(c.title, c.place, inr(c.pricePerNightMinor)),
          ),
        ),
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StayIntro(detail: detail),
              StayBookingBlock(state: state),
              StayAbout(detail: detail),
            ],
          ),
        ),
      ],
    );
  }
}
