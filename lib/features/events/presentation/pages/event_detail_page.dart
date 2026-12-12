import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/sticky_action_bar.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/payments/presentation/utils/payment_failure_message.dart';
import 'package:rasa/features/saved/domain/entities/saved_place.dart';
import 'package:rasa/features/saved/presentation/bloc/saved_bloc.dart';

import '../../domain/entities/event_entities.dart';
import '../bloc/event_detail_bloc.dart';
import '../utils/events_failure_message.dart';
import '../widgets/event_detail_body.dart';
import '../widgets/event_format.dart';
import '../widgets/event_poster.dart';
import 'package:rasa/features/saved/presentation/widgets/place_photo_header.dart';
import 'package:rasa/core/widgets/app_skeleton.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/web/app_only.dart';

class EventDetailPage extends StatelessWidget {
  const EventDetailPage({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<EventDetailBloc>()..add(EventDetailRequested(eventId)),
      child: _EventDetailView(eventId: eventId),
    );
  }
}

SavedPlace _saved(Event e) => SavedPlace(
  kind: PlaceKind.event,
  id: e.id,
  title: e.title,
  place: [e.venue, e.city].where((s) => s.isNotEmpty).join(', '),
  photo: e.firstPhoto ?? '',
);

class _EventDetailView extends StatelessWidget {
  const _EventDetailView({required this.eventId});

  final String eventId;

  void _onOutcome(BuildContext context, EventDetailState state) {
    final messenger = ScaffoldMessenger.of(context);
    if (state.stage == TicketStage.done) {
      messenger.showSnackBar(
        SnackBar(content: Text(context.l10n.events.ticketBooked)),
      );
      Navigator.of(context).maybePop();
    } else if (state.stage == TicketStage.failed && state.failure != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(paymentFailureMessage(state.failure!, context.l10n)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    return MultiBlocListener(
      listeners: [
        BlocListener<EventDetailBloc, EventDetailState>(
          listenWhen: (a, b) => a.tick != b.tick,
          listener: _onOutcome,
        ),
        BlocListener<EventDetailBloc, EventDetailState>(
          listenWhen: (a, b) =>
              a.status != b.status && b.status == EventDetailStatus.ready,
          listener: (context, state) => context.read<SavedBloc?>()?.add(
            PlaceOpened(_saved(state.event!)),
          ),
        ),
      ],
      child: BlocBuilder<EventDetailBloc, EventDetailState>(
        builder: (context, state) {
          if (state.status == EventDetailStatus.failure) {
            return Scaffold(
              body: Column(
                children: [
                  PageHeader(
                    title: '',
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: ReloadWidget(
                      errorMessage: state.failure == null
                          ? words.detailLoadFailed
                          : eventsFailureMessage(state.failure!, context.l10n),
                      onReload: () => context.read<EventDetailBloc>().add(
                        EventDetailRequested(eventId),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          final event = state.event;
          return Scaffold(
            body: event == null
                ? const _Loading()
                : _Loaded(event: event, quantity: state.quantity),
            bottomNavigationBar: event == null
                ? null
                : _BuyBar(event: event, state: state),
          );
        },
      ),
    );
  }
}

double _photoHeight(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return math.min(size.width * 0.95, size.height * 0.42);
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
        placeholderIcon: Icons.local_activity_outlined,
      ),
      SliverToBoxAdapter(
        child: AppSkeleton(
          child: EventDetailBody(event: eventPlaceholder, quantity: 1),
        ),
      ),
    ],
  );
}

class _Loaded extends StatelessWidget {
  const _Loaded({required this.event, required this.quantity});

  final Event event;
  final int quantity;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    final e = event;
    return CustomScrollView(
      slivers: [
        PlacePhotoHeader(
          title: e.title,
          photos: e.photos,
          height: e.photos.isEmpty
              ? MediaQuery.paddingOf(context).top + 200
              : _photoHeight(context),
          place: _saved(e),
          placeholder: EventPoster(day: e.startAt),
          shareTooltip: words.share,
          onShare: () => sl<ExternalActions>().share(
            words.shareText(
              e.title,
              DateFormat('EEE d MMM, h:mm a').format(e.startAt),
              _saved(e).place,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: EventDetailBody(event: e, quantity: quantity),
        ),
      ],
    );
  }
}

/// The price for the chosen number of tickets, and the way to buy them.
class _BuyBar extends StatelessWidget {
  const _BuyBar({required this.event, required this.state});

  final Event event;
  final EventDetailState state;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    final contact = context.read<AuthBloc>().state.user?.phone;
    final soldOut = event.capacity > 0 && event.ticketsSold >= event.capacity;
    return StickyActionBar(
      title: eventPrice(words, event.priceMinor * state.quantity),
      caption: words.ticketCount(state.quantity),
      action: PrimaryButton(
        key: const Key('event_book'),
        label: soldOut ? words.soldOut : words.book,
        isLoading: state.stage == TicketStage.processing,
        onPressed: soldOut
            ? null
            // The website leaves payments to the phone app.
            : context.inBrowser
            ? () => showAppOnlySheet(context, AppOnly.payment)
            : () => context.read<EventDetailBloc>().add(
                EventBookPressed(
                  contact: contact == null ? null : '+$contact',
                  describePayment: words.ticketPaymentDescription,
                ),
              ),
      ),
    );
  }
}
