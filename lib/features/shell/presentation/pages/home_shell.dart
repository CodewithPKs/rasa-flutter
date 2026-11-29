import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/features/spa/presentation/bloc/spa_list_bloc.dart';

import '../../../spa/presentation/pages/spa_list_tab.dart';
import '../../../home/presentation/pages/home_tab.dart';
import '../../../dating/presentation/pages/discover_page.dart';
import '../../../events/presentation/pages/events_tab.dart';
import '../../../profile/presentation/pages/me_tab.dart';
import '../widgets/mela_tab_bar.dart';

/// The signed-in home: five tabs in an IndexedStack behind a floating Mela tab
/// bar. City is held here and shared with the spa feed.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  String _city = 'Indore';

  void _toggleCity() {
    setState(() => _city = _city == 'Indore' ? 'Bhopal' : 'Indore');
    context.read<SpaListBloc>().add(SpaListRequested(_city));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SpaListBloc>(
      create: (_) => sl<SpaListBloc>()..add(SpaListRequested(_city)),
      child: Builder(
        builder: (context) {
          final tabs = [
            HomeTab(city: _city, onCityTap: _toggleCity, onGoTab: _go),
            SpaListTab(city: _city, onCityTap: _toggleCity),
            const DiscoverPage(),
            EventsTab(city: _city),
            const MeTab(),
          ];
          return Scaffold(
            extendBody: true,
            body: MelaBackground(
              child: SafeArea(
                bottom: false,
                child: IndexedStack(index: _index, children: tabs),
              ),
            ),
            bottomNavigationBar: MelaTabBar(index: _index, onTap: _go),
          );
        },
      ),
    );
  }

  void _go(int i) => setState(() => _index = i);
}
