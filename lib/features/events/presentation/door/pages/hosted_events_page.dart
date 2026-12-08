import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_skeleton.dart';
import 'package:rasa/core/widgets/empty_state.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/section_header.dart';
import 'package:rasa/core/widgets/ticket_border.dart';

import '../../../domain/entities/door_entities.dart';
import '../../pages/organise_page.dart';
import '../../utils/events_failure_message.dart';
import '../../widgets/event_mini_card.dart';
import '../bloc/hosted_events_bloc.dart';
import 'door_page.dart';

/// "Your events": the nights this person hosts, each opening its door.
class HostedEventsPage extends StatelessWidget {
  const HostedEventsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<HostedEventsBloc>()..add(const HostedEventsRequested()),
    child: const _HostedEventsView(),
  );
}

class _HostedEventsView extends StatelessWidget {
  const _HostedEventsView();

  static Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<HostedEventsBloc>();
    final before = bloc.state.refreshes;
    bloc.add(const HostedEventsRequested());
    await bloc.stream.firstWhere(
      (s) => s.refreshes != before,
      orElse: () => bloc.state,
    );
  }

  /// Opens [page]; the numbers are read again on the way back.
  static Future<void> _open(BuildContext context, Widget page) async {
    final bloc = context.read<HostedEventsBloc>();
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => page));
    if (!bloc.isClosed) bloc.add(const HostedEventsRequested());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        PageHeader(
          title: context.l10n.events.myEvents,
          onBack: () => Navigator.of(context).maybePop(),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _refresh(context),
            child: BlocBuilder<HostedEventsBloc, HostedEventsState>(
              builder: _content,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _content(BuildContext context, HostedEventsState state) {
    final words = context.l10n.events;
    switch (state.status) {
      case HostedEventsStatus.failure:
        return ReloadWidget(
          errorMessage: eventsFailureMessage(state.failure!, context.l10n),
          onReload: () => context.read<HostedEventsBloc>().add(
            const HostedEventsRequested(),
          ),
        );
      case HostedEventsStatus.loading:
        final blank = HostedEvent(
          id: '',
          title: 'An evening somewhere',
          startAt: DateTime(2030, 1, 10, 19),
          venue: 'The venue',
        );
        return AppSkeleton(
          child: _list([
            for (var i = 0; i < 4; i++) _HostedCard(event: blank, onTap: null),
          ]),
        );
      case HostedEventsStatus.ready:
        break;
    }
    if (state.events.isEmpty) {
      return ListView(
        padding: const EdgeInsets.only(top: 64),
        children: [
          EmptyState(
            icon: Icons.celebration_rounded,
            title: words.noHosted,
            message: words.noHostedHint,
            actionKey: const Key('hosted_organise'),
            actionLabel: words.organiseTitle,
            onAction: () => _open(context, const OrganisePage()),
          ),
        ],
      );
    }
    final now = DateTime.now();
    Widget card(HostedEvent e) => _HostedCard(
      key: Key('hosted_${e.id}'),
      event: e,
      onTap: () => _open(context, DoorPage(event: e)),
    );
    final past = state.events.where((e) => e.isOver(now)).toList().reversed;
    return _list([
      for (final e in state.events)
        if (!e.isOver(now)) card(e),
      if (past.isNotEmpty) SectionHeader(title: words.hostedPast),
      for (final e in past) card(e),
    ]);
  }

  static Widget _list(List<Widget> rows) => ListView.separated(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(
      AppSpace.page,
      AppSpace.sm,
      AppSpace.page,
      AppSpace.xxl,
    ),
    itemCount: rows.length,
    separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
    itemBuilder: (_, i) => Reveal(order: i.clamp(0, 4), child: rows[i]),
  );
}

/// A hosted event as its ticket: the day on fire, then how many are inside.
class _HostedCard extends StatelessWidget {
  const _HostedCard({super.key, required this.event, required this.onTap});

  final HostedEvent event;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final stub = MediaQuery.textScalerOf(context).scale(74);
    return PressScale(
      child: Semantics(
        button: true,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: TicketBorder(stub: stub),
            shadows: tones.lifted,
          ),
          child: Material(
            color: colors.surfaceContainerLow,
            clipBehavior: Clip.antiAlias,
            shape: TicketBorder(
              stub: stub,
              side: BorderSide(color: colors.outlineVariant),
            ),
            child: InkWell(
              onTap: onTap,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: stub,
                      child: EventDateStub(day: event.startAt),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.headlineSmall,
                            ),
                            const SizedBox(height: AppSpace.xs),
                            Text(
                              DateFormat('EEEE, h:mm a').format(event.startAt),
                              style: muted,
                            ),
                            if (event.venue.isNotEmpty)
                              Text(
                                event.venue,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: muted,
                              ),
                            const SizedBox(height: AppSpace.sm),
                            Text(
                              context.l10n.events.insideOf(
                                event.checkedIn,
                                event.sold,
                              ),
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: tones.accentText,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpace.md),
                      child: Icon(
                        Icons.chevron_right_rounded,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
