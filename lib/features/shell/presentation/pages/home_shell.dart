import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/features/notifications/presentation/push/widgets/push_listener.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/art/page_aura.dart';
import 'package:rasa/core/widgets/secure_screen.dart';
import 'package:rasa/features/bookings/presentation/pages/my_bookings_page.dart';
import 'package:rasa/features/dating/presentation/bloc/discover_bloc.dart';
import 'package:rasa/features/dating/presentation/pages/chats_page.dart';
import 'package:rasa/features/dating/presentation/pages/discover_page.dart';
import 'package:rasa/features/dost/presentation/bloc/dost_status_bloc.dart';
import 'package:rasa/features/dost/presentation/widgets/dost_home_card.dart';
import 'package:rasa/features/home/presentation/pages/home_tab.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/profile/presentation/bloc/my_profile_bloc.dart';
import 'package:rasa/features/profile/presentation/builder/pages/profile_builder_page.dart';
import 'package:rasa/features/profile/presentation/pages/me_tab.dart';
import 'package:rasa/features/spa/presentation/bloc/spa_list_bloc.dart';

import '../widgets/app_nav_bar.dart';

/// The signed-in app: five tabs behind the bottom bar. Holds the blocs the
/// tabs share (spas, Discover, my profile, Dost) and reloads them whenever
/// the user's location changes.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell>
    with SingleTickerProviderStateMixin {
  ShellTab _tab = ShellTab.explore;

  /// Each tab rises into place when it is opened.
  late final AnimationController _arrive;
  late final Animation<double> _arriving;

  @override
  void initState() {
    super.initState();
    _arrive = AnimationController(
      vsync: this,
      duration: AppMotion.page,
      value: 1,
    );
    _arriving = CurvedAnimation(parent: _arrive, curve: AppMotion.curve);
  }

  @override
  void dispose() {
    _arrive.dispose();
    super.dispose();
  }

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
        BlocProvider<DostStatusBloc>(
          create: (_) => sl<DostStatusBloc>()..add(const DostStatusRequested()),
        ),
      ],
      child: BlocListener<LocationBloc, LocationState>(
        listenWhen: (a, b) => a.location != b.location && b.location != null,
        listener: (context, l) {
          context.read<SpaListBloc>().add(_spaLoad(l));
          context.read<DiscoverBloc>().add(DiscoverRequested(city: l.city));
        },
        child: PushListener(
          child: Builder(
            builder: (context) => PopScope(
              // Back goes to Explore first, then leaves the app.
              canPop: _tab == ShellTab.explore,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) _go(context, ShellTab.explore);
              },
              child: Scaffold(
                extendBody: true,
                body: Stack(
                  children: [
                    const Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      child: PageAura(height: 300),
                    ),
                    SafeArea(
                      bottom: false,
                      child: FadeTransition(
                        opacity: _arriving,
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(0, 0.03),
                            end: Offset.zero,
                          ).animate(_arriving),
                          child: IndexedStack(
                            index: _tab.index,
                            children: [
                              for (final tab in ShellTab.values)
                                _page(context, tab),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                bottomNavigationBar: AppNavBar(
                  current: _tab,
                  onTap: (tab) => _go(context, tab),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _page(BuildContext context, ShellTab tab) => switch (tab) {
    ShellTab.explore => HomeTab(
      onOpenDiscover: () => _go(context, ShellTab.discover),
      onCompleteProfile: () => _openBuilder(context),
    ),
    ShellTab.discover => SecureScreen(
      active: _tab == ShellTab.discover,
      child: DiscoverPage(onCompleteProfile: () => _openBuilder(context)),
    ),
    // These two exist only while open, so every visit shows fresh bookings
    // and messages (and Messages blocks screenshots only while visible).
    ShellTab.bookings =>
      _tab == tab
          ? const MyBookingsPage(showBack: false)
          : const SizedBox.shrink(),
    ShellTab.messages =>
      _tab == tab
          ? DatingChatsPage(
              showBack: false,
              top: const DostHomeCard(),
              onDiscover: () => _go(context, ShellTab.discover),
            )
          : const SizedBox.shrink(),
    ShellTab.profile => MeTab(onEditProfile: () => _openBuilder(context)),
  };

  void _go(BuildContext context, ShellTab tab) {
    // Opening Discover re-checks the gate, so a profile finished elsewhere
    // unlocks the deck straight away.
    if (tab == ShellTab.discover) {
      final d = context.read<DiscoverBloc>().state;
      if (d.status == DiscoverStatus.needsProfile ||
          d.status == DiscoverStatus.failure) {
        context.read<DiscoverBloc>().add(
          DiscoverRequested(city: context.read<LocationBloc>().state.city),
        );
      }
    }
    if (tab != _tab && !MediaQuery.disableAnimationsOf(context)) {
      _arrive.forward(from: 0);
    }
    setState(() => _tab = tab);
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
