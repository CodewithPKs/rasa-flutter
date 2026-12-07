import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/payments/presentation/utils/payment_failure_message.dart';

import '../bloc/event_detail_bloc.dart';
import '../utils/events_failure_message.dart';
import 'nearby_page.dart';

String _inr(int m) => '₹${(m / 100).round()}';

class EventDetailPage extends StatelessWidget {
  const EventDetailPage({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<EventDetailBloc>()..add(EventDetailRequested(eventId)),
      child: const _EventDetailView(),
    );
  }
}

class _EventDetailView extends StatelessWidget {
  const _EventDetailView();

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocConsumer<EventDetailBloc, EventDetailState>(
        listenWhen: (a, b) => a.tick != b.tick,
        listener: (context, state) {
          if (state.stage == TicketStage.done) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(words.ticketBooked)));
            Navigator.of(context).maybePop();
          } else if (state.stage == TicketStage.failed &&
              state.failure != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  paymentFailureMessage(state.failure!, context.l10n),
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.status != EventDetailStatus.ready || state.event == null) {
            if (state.status == EventDetailStatus.failure) {
              return Center(
                child: Text(
                  state.failure == null
                      ? words.detailLoadFailed
                      : eventsFailureMessage(state.failure!, context.l10n),
                  style: MelaText.muted(context),
                ),
              );
            }
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );
          }
          final e = state.event!;
          return MelaBackground(
            child: Stack(
              children: [
                ListView(
                  padding: const EdgeInsets.only(bottom: 110),
                  children: [
                    SizedBox(
                      height: 220,
                      child: ArtImage(
                        url: e.firstPhoto,
                        seed: 3,
                        icon: Icons.celebration_rounded,
                        overlay: true,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MelaPill(
                            label: DateFormat('EEE d MMM').format(e.startAt),
                            tone: PillTone.rose,
                          ),
                          const SizedBox(height: 8),
                          Text(e.title, style: MelaText.h2(context)),
                          const SizedBox(height: 4),
                          Text(
                            '${e.venue}, ${e.city}',
                            style: MelaText.muted(context),
                          ),
                          const SizedBox(height: 16),
                          MelaCard(
                            child: Column(
                              children: [
                                _row(
                                  Icons.group_rounded,
                                  words.going(e.ticketsSold),
                                  words.ageRange(e.minAge, e.maxAge),
                                ),
                                const Divider(height: 1, color: AppColors.line),
                                _row(
                                  Icons.badge_rounded,
                                  words.photoIdAtDoor,
                                  words.nameMustMatch,
                                ),
                                if (e.nearbyEnabled) ...[
                                  const Divider(
                                    height: 1,
                                    color: AppColors.line,
                                  ),
                                  _row(
                                    Icons.radar_rounded,
                                    words.nearbyWorksHere,
                                    words.nearbyWorksHereHint,
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => NearbyPage(
                                          eventId: e.id,
                                          lng: e.lng,
                                          lat: e.lat,
                                          eventTitle: e.title,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (e.houseRules.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            Text(
                              words.houseRules.toUpperCase(),
                              style: MelaText.muted(context, size: 12),
                            ),
                            const SizedBox(height: 8),
                            MelaCard(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (final r in e.houseRules)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 5,
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Icon(
                                            Icons.check_rounded,
                                            size: 16,
                                            color: AppColors.leaf,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              r,
                                              style: const TextStyle(
                                                color: AppColors.fg,
                                                height: 1.4,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: MediaQuery.of(context).padding.top + 8,
                  left: 14,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0x59000000),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _foot(context, state),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _row(IconData icon, String title, String sub, {VoidCallback? onTap}) =>
      InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.leafSoft,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: AppColors.leaf, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.fg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      sub,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
            ],
          ),
        ),
      );

  Widget _foot(BuildContext context, EventDetailState s) {
    final words = context.l10n.events;
    final e = s.event!;
    final total = e.priceMinor * s.quantity;
    final contact = context.read<AuthBloc>().state.user?.phone;
    return Container(
      padding: EdgeInsets.fromLTRB(
        18,
        12,
        18,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: Color(0xF2341143),
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _inr(total),
                  style: const TextStyle(
                    color: AppColors.fg,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  words.ticketCount(s.quantity),
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          _qtyBtn(context, Icons.remove_rounded, -1),
          const SizedBox(width: 8),
          _qtyBtn(context, Icons.add_rounded, 1),
          const SizedBox(width: 12),
          MelaButton(
            label: words.book,
            expand: false,
            isLoading: s.stage == TicketStage.processing,
            onPressed: () => context.read<EventDetailBloc>().add(
              EventBookPressed(
                contact: contact == null ? null : '+$contact',
                describePayment: words.ticketPaymentDescription,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyBtn(BuildContext context, IconData icon, int delta) =>
      GestureDetector(
        onTap: () =>
            context.read<EventDetailBloc>().add(EventQtyChanged(delta)),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0x14FFFFFF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.line),
          ),
          child: Icon(icon, color: AppColors.fg, size: 20),
        ),
      );
}
