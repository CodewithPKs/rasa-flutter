import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/features/events/presentation/bloc/events_list_bloc.dart';
import 'package:rasa/features/events/presentation/pages/events_page.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/location/presentation/widgets/location_chip.dart';
import 'package:rasa/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:rasa/features/safety/presentation/safety_center/pages/safety_center_page.dart';
import 'package:rasa/features/spa/presentation/pages/spa_list_tab.dart';
import 'package:rasa/features/stays/presentation/browse/bloc/stays_browse_bloc.dart';
import 'package:rasa/features/stays/presentation/browse/pages/stays_page.dart';

import '../widgets/explore_sections.dart';
import '../widgets/for_you_view.dart';
import 'explore_search_page.dart';

/// The Explore tab: where you are at the top, then a page for you, and all
/// spas, events and stays in the city.
class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.onOpenDiscover,
    required this.onCompleteProfile,
  });

  final VoidCallback onOpenDiscover;
  final VoidCallback onCompleteProfile;

  static EventsRequested _events(LocationState l) =>
      EventsRequested(l.city, lng: l.location?.lng, lat: l.location?.lat);

  static StaysBrowseOpened _stays(LocationState l) => StaysBrowseOpened(
    lat: l.location?.lat,
    lng: l.location?.lng,
    city: l.city,
  );

  @override
  Widget build(BuildContext context) {
    final loc = context.read<LocationBloc>().state;
    return MultiBlocProvider(
      providers: [
        // "For you" keeps its own lists, so the filters of the Events and
        // Stays sections don't change what it shows. Loaded at once, for search.
        BlocProvider(
          lazy: false,
          create: (_) => sl<EventsListBloc>()..add(_events(loc)),
        ),
        BlocProvider(
          lazy: false,
          create: (_) => sl<StaysBrowseBloc>()..add(_stays(loc)),
        ),
      ],
      child: BlocListener<LocationBloc, LocationState>(
        listenWhen: (a, b) => a.location != b.location && b.location != null,
        listener: (context, l) {
          context.read<EventsListBloc>().add(_events(l));
          context.read<StaysBrowseBloc>().add(_stays(l));
        },
        child: _ExploreView(
          onOpenDiscover: onOpenDiscover,
          onCompleteProfile: onCompleteProfile,
        ),
      ),
    );
  }
}

class _ExploreView extends StatefulWidget {
  const _ExploreView({
    required this.onOpenDiscover,
    required this.onCompleteProfile,
  });

  final VoidCallback onOpenDiscover;
  final VoidCallback onCompleteProfile;

  @override
  State<_ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<_ExploreView> {
  ExploreSection _section = ExploreSection.forYou;

  /// Sections load the first time they are opened and then stay.
  final Set<ExploreSection> _opened = {ExploreSection.forYou};

  void _show(ExploreSection section) => setState(() {
    _section = section;
    _opened.add(section);
  });

  Widget _page(ExploreSection section) => switch (section) {
    ExploreSection.forYou => ForYouView(
      onShow: _show,
      onOpenDiscover: widget.onOpenDiscover,
      onCompleteProfile: widget.onCompleteProfile,
    ),
    ExploreSection.spas => const SpaListTab(showHeader: false),
    ExploreSection.events => const EventsPage(showHeader: false),
    ExploreSection.stays => const StaysPage(embedded: true),
  };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final round = IconButton.styleFrom(
      fixedSize: const Size.square(42),
      iconSize: 21,
      backgroundColor: colors.onSurface.withValues(alpha: 0.08),
      foregroundColor: colors.onSurface,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.page,
            AppSpace.xs,
            AppSpace.md,
            0,
          ),
          child: Row(
            children: [
              const Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: LocationChip(),
                ),
              ),
              IconButton(
                key: const Key('home_search'),
                tooltip: context.l10n.common.search,
                style: round,
                icon: const Icon(Icons.search_rounded),
                onPressed: () => ExploreSearchPage.open(context),
              ),
              IconButton(
                key: const Key('home_safety'),
                tooltip: context.l10n.home.safety,
                style: round,
                icon: const Icon(Icons.shield_outlined),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SafetyCenterPage()),
                ),
              ),
              NotificationBell(style: round),
            ],
          ),
        ),
        ExploreSwitch(current: _section, onChanged: _show),
        Expanded(
          child: IndexedStack(
            index: _section.index,
            children: [
              for (final section in ExploreSection.values)
                _opened.contains(section)
                    ? _page(section)
                    : const SizedBox.shrink(),
            ],
          ),
        ),
      ],
    );
  }
}
