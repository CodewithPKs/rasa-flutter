import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/plus/presentation/pages/plus_page.dart';
import 'package:rasa/features/plus/presentation/pages/safety_page.dart';
import 'package:rasa/features/partner/presentation/pages/list_spa_page.dart';

import 'profile_edit_page.dart';

class MeTab extends StatelessWidget {
  const MeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthBloc b) => b.state.user);
    final phone = user?.phone ?? '';
    final pretty = phone.length > 2 ? '+$phone' : phone;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 120),
      children: [
        Center(
          child: Column(
            children: [
              const MelaAvatar(initial: 'R', size: 96, seed: 4),
              const SizedBox(height: 10),
              Text(
                pretty.isEmpty ? 'Your profile' : pretty,
                style: MelaText.h2(context),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.place_rounded,
                    size: 15,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 4),
                  Text('Indore', style: MelaText.muted(context)),
                  const SizedBox(width: 8),
                  const MelaPill(
                    label: 'Verified',
                    icon: Icons.verified_user_rounded,
                    tone: PillTone.leaf,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        MelaCard(
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const PlusPage())),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: AppColors.accent,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Get Plus for ₹49',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.fg,
                      ),
                    ),
                    Text(
                      'See who likes you, 10% off spas',
                      style: MelaText.muted(context, size: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
            ],
          ),
        ),
        const SizedBox(height: 14),
        MelaCard(
          child: Column(
            children: [
              _row(
                context,
                Icons.person_outline_rounded,
                'Edit profile',
                'Photos, bio, prompts',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProfileEditPage()),
                ),
              ),
              _divider(),
              _row(
                context,
                Icons.calendar_today_rounded,
                'My bookings',
                'Spa and event tickets',
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Your bookings appear here.')),
                ),
              ),
              _divider(),
              _row(
                context,
                Icons.storefront_rounded,
                'List your spa',
                'For spa & salon owners',
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const ListSpaPage())),
              ),
              _divider(),
              _row(
                context,
                Icons.shield_outlined,
                'Safety center',
                'SOS, trusted contacts',
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const SafetyPage())),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        MelaCard(
          onTap: () =>
              context.read<AuthBloc>().add(const AuthSignOutRequested()),
          padding: const EdgeInsets.all(16),
          child: const Row(
            children: [
              Icon(Icons.logout_rounded, color: AppColors.pink),
              SizedBox(width: 12),
              Text(
                'Log out',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.fg,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _divider() => const Divider(height: 1, color: AppColors.line);

  Widget _row(
    BuildContext context,
    IconData icon,
    String title,
    String sub, {
    VoidCallback? onTap,
  }) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.accentSoft,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: AppColors.accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.fg,
                  ),
                ),
                Text(
                  sub,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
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
