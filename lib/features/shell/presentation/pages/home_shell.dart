import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/widgets/secure_screen.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/features/dating/presentation/bloc/discover_bloc.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/profile/presentation/bloc/my_profile_bloc.dart';
import 'package:rasa/features/profile/presentation/builder/pages/profile_builder_page.dart';
import 'package:rasa/features/spa/presentation/bloc/spa_list_bloc.dart';

import '../../../dating/presentation/pages/discover_page.dart';
import '../../../events/presentation/pages/events_page.dart';
import '../../../home/presentation/pages/home_tab.dart';
import '../../../profile/presentation/pages/me_tab.dart';
import '../../../spa/presentation/pages/spa_list_tab.dart';
import '../widgets/mela_tab_bar.dart';

/// The signed-in home: five tabs in an IndexedStack behind a floating Mela tab
/// bar. Holds the blocs the tabs share (spas, Discover, my profile) and
/// reloads them whenever the user's location changes.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _discoverTab = 2;
  int _index = 0;

  SpaListRequested _spaLoad(LocationState l) =>
      SpaListRequested(l.city, lng: l.location?.lng, lat: l.location?.lat);

  @override
  Widget build(BuildContext context) {
    final loc = context.read<LocationBloc>().state;
    return MultiBlocProvider(
      providers: [
        BlocProvider<SpaListBloc>(
          create: (_) => sl<SpaListBloc>()..add(_spaLoad(loc)),
        ),
        BlocProvider<DiscoverBloc>(
          create: (_) =>
              sl<DiscoverBloc>()..add(DiscoverRequested(city: loc.city)),
        ),
        BlocProvider<MyProfileBloc>(
          create: (_) => sl<MyProfileBloc>()..add(const MyProfileRequested()),
        ),
      ],
      child: BlocListener<LocationBloc, LocationState>(
        listenWhen: (a, b) => a.location != b.location && b.location != null,
        listener: (context, l) {
          context.read<SpaListBloc>().add(_spaLoad(l));
          context.read<DiscoverBloc>().add(DiscoverRequested(city: l.city));
        },
        child: Builder(
          builder: (context) {
            final tabs = [
              HomeTab(
                onGoTab: (i) => _go(context, i),
                onCompleteProfile: () => _openBuilder(context),
              ),
              const SpaListTab(),
              SecureScreen(
                active: _index == _discoverTab,
                child: DiscoverPage(
                  onCompleteProfile: () => _openBuilder(context),
                ),
              ),
              const EventsPage(),
              MeTab(onEditProfile: () => _openBuilder(context)),
            ];
            return Scaffold(
              extendBody: true,
              body: MelaBackground(
                child: SafeArea(
                  bottom: false,
                  child: IndexedStack(index: _index, children: tabs),
                ),
              ),
              bottomNavigationBar: MelaTabBar(
                index: _index,
                onTap: (i) => _go(context, i),
              ),
            );
          },
        ),
      ),
    );
  }

  void _go(BuildContext context, int i) {
    // Opening Discover re-checks the gate, so a profile finished elsewhere
    // unlocks the deck straight away.
    if (i == _discoverTab) {
      final d = context.read<DiscoverBloc>().state;
      if (d.status == DiscoverStatus.needsProfile ||
          d.status == DiscoverStatus.failure) {
        context.read<DiscoverBloc>().add(
          DiscoverRequested(city: context.read<LocationBloc>().state.city),
        );
      }
    }
    setState(() => _index = i);
  }

  /// The profile builder, from anywhere. On save, refresh everything that
  /// depends on the profile.
  Future<void> _openBuilder(BuildContext context) async {
    final saved = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const ProfileBuilderPage()));
    if (saved != true || !context.mounted) return;
    context.read<MyProfileBloc>().add(const MyProfileRequested());
    context.read<DiscoverBloc>().add(
      DiscoverRequested(city: context.read<LocationBloc>().state.city),
    );
  }
}
