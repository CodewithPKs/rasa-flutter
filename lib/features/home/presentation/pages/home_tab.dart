import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/features/dating/presentation/pages/chats_page.dart';
import 'package:rasa/features/dost/presentation/bloc/dost_status_bloc.dart';
import 'package:rasa/features/dost/presentation/widgets/dost_home_card.dart';
import 'package:rasa/features/events/presentation/bloc/events_list_bloc.dart';
import 'package:rasa/features/events/presentation/pages/event_detail_page.dart';
import 'package:rasa/features/events/presentation/pages/organise_page.dart';
import 'package:rasa/features/events/presentation/widgets/event_mini_card.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/location/presentation/widgets/location_chip.dart';
import 'package:rasa/features/plus/domain/entities/plus_entities.dart';
import 'package:rasa/features/safety/presentation/safety_center/pages/safety_center_page.dart';
import 'package:rasa/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:rasa/features/stays/presentation/browse/pages/stays_page.dart';
import 'package:rasa/features/profile/presentation/bloc/my_profile_bloc.dart';
import 'package:rasa/features/spa/presentation/bloc/spa_list_bloc.dart';
import 'package:rasa/features/spa/presentation/pages/spa_detail_page.dart';
import 'package:rasa/features/spa/presentation/widgets/spa_card.dart';

/// Home = "what's happening near me": spas, parties and rooms in the user's
/// city, plus the two money hooks — finish your profile (→ Discover) and host
/// your own event (₹9).
class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.onGoTab,
    required this.onCompleteProfile,
  });

  final ValueChanged<int> onGoTab;
  final VoidCallback onCompleteProfile;

  @override
  Widget build(BuildContext context) {
    final loc = context.read<LocationBloc>().state;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          // Home keeps its own events list so the Events tab's filter chips
          // don't change what "near you" shows.
          create: (_) => sl<EventsListBloc>()
            ..add(
              EventsRequested(
                loc.city,
                lng: loc.location?.lng,
                lat: loc.location?.lat,
              ),
            ),
        ),
        // Held by the tab (not the card) so scrolling never reloads it.
        BlocProvider(
          create: (_) => sl<DostStatusBloc>()..add(const DostStatusRequested()),
        ),
      ],
      child: BlocListener<LocationBloc, LocationState>(
        listenWhen: (a, b) => a.location != b.location && b.location != null,
        listener: (context, l) => context.read<EventsListBloc>().add(
          EventsRequested(l.city, lng: l.location?.lng, lat: l.location?.lat),
        ),
        child: _HomeView(
          onGoTab: onGoTab,
          onCompleteProfile: onCompleteProfile,
        ),
      ),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({required this.onGoTab, required this.onCompleteProfile});

  final ValueChanged<int> onGoTab;
  final VoidCallback onCompleteProfile;

  @override
  Widget build(BuildContext context) {
    final city = context.select((LocationBloc b) => b.state.city);
    final name = context.select(
      (MyProfileBloc b) => b.state.profile.name.trim().split(' ').first,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 120),
      children: [
        // Rasa Dost, above everything else; hidden unless the server has it on.
        const DostHomeCard(),
        Row(
          children: [
            const Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: LocationChip(),
              ),
            ),
            const NotificationBell(),
            const SizedBox(width: 10),
            _iconBtn(
              Icons.shield_outlined,
              () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SafetyCenterPage()),
              ),
            ),
            const SizedBox(width: 10),
            _iconBtn(
              Icons.chat_bubble_outline_rounded,
              () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DatingChatsPage()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          name.isEmpty ? 'Kya scene hai? 😎' : 'Kya scene hai, $name? 😎',
          style: MelaText.h1(context),
        ),
        const SizedBox(height: 4),
        Text('Aaj $city mein kya plan hai?', style: MelaText.muted(context)),
        const SizedBox(height: 16),
        _ProfileNudge(onTap: onCompleteProfile),
        Row(
          children: [
            Expanded(
              child: _tile(
                color: AppColors.pink,
                shadow: AppColors.pinkDeep,
                icon: Icons.favorite_rounded,
                title: 'Match dhoondo',
                sub: '$city ke naye log',
                onTap: () => onGoTab(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _tile(
                color: const Color(0xFF4A1E7A),
                shadow: const Color(0xFF2A0E3F),
                icon: Icons.spa_rounded,
                title: 'Spa time',
                sub: 'Licensed spas near you',
                onTap: () => onGoTab(1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _tile(
          color: const Color(0xFFC2185B),
          shadow: const Color(0xFF7B1E3C),
          icon: Icons.confirmation_number_rounded,
          title: 'Party scene',
          sub: '$city ki parties, mixers aur meetups',
          onTap: () => onGoTab(3),
          wide: true,
        ),
        const SizedBox(height: 24),
        SectionHeader(
          title: 'Spas near you 🌿',
          actionLabel: 'See all',
          onAction: () => onGoTab(1),
        ),
        const SizedBox(height: 12),
        _SpasRail(city: city),
        const SizedBox(height: 24),
        SectionHeader(
          title: 'Parties near you 🎉',
          actionLabel: 'See all',
          onAction: () => onGoTab(3),
        ),
        const SizedBox(height: 12),
        _PartiesRail(city: city),
        const SizedBox(height: 16),
        _HostBanner(
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const OrganisePage())),
        ),
        const SizedBox(height: 24),
        SectionHeader(
          title: 'Rooms near you 🛏️',
          actionLabel: 'See all',
          onAction: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const StaysPage())),
        ),
        const SizedBox(height: 12),
        _RoomsRail(city: city),
      ],
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0x14FFFFFF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Icon(icon, color: AppColors.fg, size: 22),
      ),
    );
  }

  Widget _tile({
    required Color color,
    required Color shadow,
    required IconData icon,
    required String title,
    required String sub,
    required VoidCallback onTap,
    bool wide = false,
  }) {
    final content = Container(
      padding: const EdgeInsets.all(18),
      constraints: BoxConstraints(minHeight: wide ? 96 : 150),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: shadow, offset: const Offset(0, 5))],
      ),
      child: wide
          ? Row(
              children: [
                Icon(icon, color: Colors.white, size: 28),
                const SizedBox(width: 16),
                Expanded(child: _tileText(title, sub)),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: Colors.white, size: 28),
                _tileText(title, sub),
              ],
            ),
    );
    return GestureDetector(onTap: onTap, child: content);
  }

  Widget _tileText(String title, String sub) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 20,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        sub,
        style: const TextStyle(
          color: Color(0xE6FFFFFF),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    ],
  );
}

/// "Profile 40% done — finish it to unlock Discover". Hidden once complete.
class _ProfileNudge extends StatelessWidget {
  const _ProfileNudge({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<MyProfileBloc>().state;
    if (s.status != MyProfileStatus.ready || s.profile.isComplete) {
      return const SizedBox.shrink();
    }
    final pct = s.profile.completion;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: MelaCard(
        key: const Key('home_profileNudge'),
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            SizedBox(
              width: 46,
              height: 46,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: pct / 100,
                    strokeWidth: 5,
                    backgroundColor: AppColors.bg,
                    color: AppColors.accent,
                  ),
                  Text(
                    '$pct%',
                    style: const TextStyle(
                      color: AppColors.fg,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Profile complete kar, matching unlock kar 🔓',
                    style: TextStyle(
                      color: AppColors.fg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Pics + bio + vibes = zyada matches',
                    style: MelaText.muted(context, size: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

class _SpasRail extends StatelessWidget {
  const _SpasRail({required this.city});
  final String city;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SpaListBloc, SpaListState>(
      builder: (context, state) {
        if (state.status == SpaListStatus.loading ||
            state.status == SpaListStatus.initial) {
          return const SizedBox(
            height: 210,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            ),
          );
        }
        if (state.status == SpaListStatus.failure) {
          return _RailMessage(
            text: state.failure?.message ?? 'Spas load nahi hue 😵',
            onRetry: () {
              final l = context.read<LocationBloc>().state;
              context.read<SpaListBloc>().add(
                SpaListRequested(
                  l.city,
                  lng: l.location?.lng,
                  lat: l.location?.lat,
                ),
              );
            },
          );
        }
        if (state.spas.isEmpty) {
          return _RailMessage(
            text: '$city mein abhi koi spa nahi — jald aa rahe hain 🌱',
          );
        }
        return SizedBox(
          height: 210,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: state.spas.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) => SpaMiniCard(
              spa: state.spas[i],
              seed: i,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SpaDetailPage(spaId: state.spas[i].id),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PartiesRail extends StatelessWidget {
  const _PartiesRail({required this.city});
  final String city;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EventsListBloc, EventsListState>(
      builder: (context, state) {
        if (state.status == EventsListStatus.loading ||
            state.status == EventsListStatus.initial) {
          return const SizedBox(
            height: 190,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            ),
          );
        }
        if (state.status == EventsListStatus.failure) {
          return _RailMessage(
            text: state.failure?.message ?? 'Events load nahi hue 😵',
            onRetry: () {
              final l = context.read<LocationBloc>().state;
              context.read<EventsListBloc>().add(
                EventsRequested(
                  l.city,
                  lng: l.location?.lng,
                  lat: l.location?.lat,
                ),
              );
            },
          );
        }
        if (state.events.isEmpty) {
          return _RailMessage(
            text: '$city mein abhi koi party nahi 😴 — pehli tu hi host kar!',
          );
        }
        return SizedBox(
          height: 190,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: state.events.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) => EventMiniCard(
              event: state.events[i],
              seed: i,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => EventDetailPage(eventId: state.events[i].id),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RoomsRail extends StatelessWidget {
  const _RoomsRail({required this.city});
  final String city;

  @override
  Widget build(BuildContext context) {
    final stays = staysFor(city);
    if (stays.isEmpty) {
      return MelaCard(
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const StaysPage())),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Text('🛏️', style: TextStyle(fontSize: 26)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Homes & rooms near you 🏡',
                    style: TextStyle(
                      color: AppColors.fg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Verified hosts · book a night, or host your own',
                    style: MelaText.muted(context, size: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      );
    }
    return SizedBox(
      height: 196,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: stays.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final s = stays[i];
          return GestureDetector(
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const StaysPage())),
            child: Container(
              width: 200,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ArtImage(
                    url: s.photoUrl,
                    seed: i + 5,
                    icon: Icons.king_bed_rounded,
                    height: 112,
                    width: 200,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.fg,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          s.area,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '₹${(s.nowMinor / 100).round()} / night · Plus',
                          style: const TextStyle(
                            color: AppColors.accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// ₹9 organiser pass — anyone can host.
class _HostBanner extends StatelessWidget {
  const _HostBanner({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MelaCard(
      key: const Key('home_hostBanner'),
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.goldSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(
              child: Text('🎤', style: TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Khud ki party host kar — sirf ₹9',
                  style: TextStyle(
                    color: AppColors.fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Open mic, game night, trek — apna crowd bana 🎉',
                  style: MelaText.muted(context, size: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    );
  }
}

class _RailMessage extends StatelessWidget {
  const _RailMessage({required this.text, this.onRetry});
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return MelaCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(child: Text(text, style: MelaText.muted(context))),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: const Text(
                'Retry',
                style: TextStyle(color: AppColors.accent),
              ),
            ),
        ],
      ),
    );
  }
}
