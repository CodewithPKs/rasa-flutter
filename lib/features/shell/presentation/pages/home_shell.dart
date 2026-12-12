import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/features/notifications/presentation/push/widgets/push_listener.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/web/app_download.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/art/page_aura.dart';
import 'package:rasa/core/widgets/secure_screen.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';
import 'package:rasa/core/widgets/web/get_app_card.dart';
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
import '../widgets/shell_side_nav.dart';

/// The signed-in app: five tabs behind the bottom bar. Holds the blocs the
/// tabs share (spas, Discover, my profile, Dost) and reloads them whenever
/// the user's location changes.
///
/// On the website in a wide window (`context.wideWeb`) the bar becomes a side
/// bar, the tabs lie in a column of [AppLayout.column], and pages open inside
/// that column, so the side bar stays. From [AppLayout.aside] a card about the
/// phone app sits on the right.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell>
    with SingleTickerProviderStateMixin {
  ShellTab _tab = ShellTab.explore;

  /// The pages opened inside the column on a wide website, and their
  /// heroes.
  final _pages = GlobalKey<NavigatorState>();
  final _heroes = MaterialApp.createMaterialHeroController();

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
    _heroes.dispose();
    _arrive.dispose();
    super.dispose();
  }

  SpaListRequested _spaLoad(LocationState l) =>
      SpaListRequested(l.city, lng: l.location?.lng, lat: l.location?.lat);

  @override
  Widget build(BuildContext context) {
    final loc = context.read<LocationBloc>().state;
    // The website leaves Discover to the phone app, so it loads no deck.
    final swipes = !context.inBrowser;
    return MultiBlocProvider(
      providers: [
        BlocProvider<SpaListBloc>(
          create: (_) => sl<SpaListBloc>()..add(_spaLoad(loc)),
        ),
        BlocProvider<DiscoverBloc>(
          create: (_) {
            final bloc = sl<DiscoverBloc>();
            if (swipes) bloc.add(DiscoverRequested(city: loc.city));
            return bloc;
          },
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
          if (swipes) {
            context.read<DiscoverBloc>().add(DiscoverRequested(city: l.city));
          }
        },
        child: PushListener(
          child: Builder(
            builder: (context) => PopScope(
              // Back goes to Explore first, then leaves the app.
              canPop: _tab == ShellTab.explore,
              onPopInvokedWithResult: (didPop, _) {
                // A page open in the column closes first (NavigatorPopHandler).
                if (didPop || (_pages.currentState?.canPop() ?? false)) return;
                _go(context, ShellTab.explore);
              },
              child: context.wideWeb ? _wide(context) : _compact(context),
            ),
          ),
        ),
      ),
    );
  }

  /// The tabs, rising into place when one is opened.
  Widget _tabs(BuildContext context) => FadeTransition(
    opacity: _arriving,
    child: SlideTransition(
      position: Tween(
        begin: const Offset(0, 0.03),
        end: Offset.zero,
      ).animate(_arriving),
      child: IndexedStack(
        index: _tab.index,
        children: [for (final tab in ShellTab.values) _page(context, tab)],
      ),
    ),
  );

  /// The phone app, and the website in a narrow window.
  Widget _compact(BuildContext context) => Scaffold(
    extendBody: true,
    body: Stack(
      children: [
        const Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: PageAura(height: 300),
        ),
        SafeArea(bottom: false, child: _tabs(context)),
      ],
    ),
    bottomNavigationBar: AppNavBar(
      current: _tab,
      onTap: (tab) => _go(context, tab),
    ),
  );

  /// The website in a wide window: side bar, column, and the app card.
  Widget _wide(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final aside = width >= AppLayout.aside;
    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShellSideNav(
            current: _tab,
            extended: width >= AppLayout.desktop,
            onTap: (tab) => _go(context, tab),
            onGetApp: aside || !appDownloadOn ? null : () => _getApp(context),
          ),
          Expanded(child: _column(context)),
          if (aside)
            SizedBox(
              width: AppLayout.asideWidth + AppSpace.xxl,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  0,
                  AppSpace.xxl,
                  AppSpace.xxl,
                  AppSpace.xxl,
                ),
                child: const GetAppCard(),
              ),
            ),
        ],
      ),
    );
  }

  /// The column the tabs and every page opened from them lie in, between two
  /// hairlines, with the page's aura in it. Pages lay themselves out for the
  /// column's width, not the window's.
  Widget _column(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final media = MediaQuery.of(context);
      final width = math.min(AppLayout.column, box.maxWidth);
      final edge = BorderSide(
        color: Theme.of(context).colorScheme.outlineVariant,
      );
      return Center(
        child: Container(
          width: width,
          foregroundDecoration: width < box.maxWidth
              ? BoxDecoration(
                  border: Border(left: edge, right: edge),
                )
              : null,
          child: ClipRect(
            child: MediaQuery(
              data: media.copyWith(size: Size(width, box.maxHeight)),
              child: Stack(
                children: [
                  const Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: PageAura(height: 300),
                  ),
                  NavigatorPopHandler<Object?>(
                    onPopWithResult: (_) => _pages.currentState?.maybePop(),
                    child: HeroControllerScope(
                      controller: _heroes,
                      child: Navigator(
                        key: _pages,
                        pages: [
                          MaterialPage<void>(
                            key: const ValueKey('tabs'),
                            child: SafeArea(
                              bottom: false,
                              child: _tabs(context),
                            ),
                          ),
                        ],
                        onDidRemovePage: (_) {},
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  /// The phone app's QR code, from the side bar when the card is not shown.
  Future<void> _getApp(BuildContext context) => AppInfoSheet.show(
    context,
    title: context.l10n.web.cardTitle,
    message: context.l10n.web.cardBody,
    icon: Icons.download_rounded,
    extra: const Center(child: GetAppQr()),
  );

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
    // On a wide website a place in the side bar closes what is open in the
    // column, so the place itself shows.
    _pages.currentState?.popUntil((route) => route.isFirst);
    // Opening Discover re-checks the gate, so a profile finished elsewhere
    // unlocks the deck straight away.
    if (tab == ShellTab.discover && !context.inBrowser) {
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
    final saved = await (_pages.currentState ?? Navigator.of(context))
        .push<bool>(
          MaterialPageRoute(builder: (_) => const ProfileBuilderPage()),
        );
    if (saved != true || !context.mounted) return;
    context.read<MyProfileBloc>().add(const MyProfileRequested());
    if (context.inBrowser) return;
    context.read<DiscoverBloc>().add(
      DiscoverRequested(city: context.read<LocationBloc>().state.city),
    );
  }
}
