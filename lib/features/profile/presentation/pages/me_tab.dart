import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/events/presentation/pages/organise_page.dart';
import 'package:rasa/features/language/presentation/widgets/language_sheet.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/location/presentation/utils/location_label.dart';
import 'package:rasa/features/location/presentation/widgets/location_chip.dart';
import 'package:rasa/features/plus/presentation/pages/plus_page.dart';
import 'package:rasa/features/safety/presentation/privacy/pages/privacy_page.dart';
import 'package:rasa/features/safety/presentation/safety_center/pages/safety_center_page.dart';
import 'package:rasa/features/verification/presentation/verify/pages/verify_page.dart';
import 'package:rasa/features/stays/presentation/host/pages/host_home_page.dart';
import 'package:rasa/features/stays/presentation/trips/pages/trips_page.dart';
import 'package:rasa/features/bookings/presentation/pages/my_bookings_page.dart';

import '../bloc/my_profile_bloc.dart';
import '../widgets/profile_gaps.dart';

class MeTab extends StatelessWidget {
  const MeTab({super.key, required this.onEditProfile});

  /// Opens the profile builder (owned by the shell).
  final VoidCallback onEditProfile;

  @override
  Widget build(BuildContext context) {
    final phone = context.select((AuthBloc b) => b.state.user?.phone ?? '');
    final pretty = phone.length > 2 ? '+$phone' : phone;
    final s = context.watch<MyProfileBloc>().state;
    final p = s.profile;
    final words = context.l10n.profile;
    final placeWords = context.l10n.location;
    final where = context.select(
      (LocationBloc b) => locationLabel(placeWords, b.state),
    );
    final title = p.name.trim().isEmpty
        ? (pretty.isEmpty ? words.yourProfile : pretty)
        : '${p.name.trim()}${p.age != null ? ', ${p.age}' : ''}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 120),
      children: [
        Center(
          child: Column(
            children: [
              GestureDetector(
                onTap: onEditProfile,
                child: MelaAvatar(
                  url: p.photos.isEmpty ? null : p.photos.first,
                  initial: p.name.trim().isEmpty
                      ? 'R'
                      : p.name.trim()[0].toUpperCase(),
                  size: 96,
                  seed: 4,
                ),
              ),
              const SizedBox(height: 10),
              Text(title, style: MelaText.h2(context)),
              if (p.job.trim().isNotEmpty)
                Text(p.job.trim(), style: MelaText.muted(context)),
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
                  // A long place name shortens instead of overflowing.
                  Flexible(
                    child: Text(
                      where,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: MelaText.muted(context),
                    ),
                  ),
                  const SizedBox(width: 8),
                  MelaPill(
                    label: words.phoneVerified,
                    icon: Icons.verified_user_rounded,
                    tone: PillTone.leaf,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (s.status == MyProfileStatus.ready)
          _CompletionCard(
            completion: p.completion,
            complete: p.isComplete,
            missing: p.missing,
            onTap: onEditProfile,
          ),
        const SizedBox(height: 14),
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
                    Text(
                      words.plusTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.fg,
                      ),
                    ),
                    Text(
                      words.plusSubtitle,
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
                words.editProfile,
                words.editProfileHint,
                key: const Key('me_editProfile'),
                onTap: onEditProfile,
              ),
              _divider(),
              _row(
                context,
                Icons.place_outlined,
                words.location,
                where,
                key: const Key('me_location'),
                onTap: () => showLocationSheet(context),
              ),
              _divider(),
              _row(
                context,
                Icons.translate_rounded,
                context.l10n.languagePicker.rowLabel,
                context.l10n.languagePicker.nameOf(context.l10n.language),
                key: const Key('me_language'),
                onTap: () => LanguageSheet.show(context),
              ),
              _divider(),
              _row(
                context,
                Icons.mic_external_on_rounded,
                words.hostEvent,
                words.hostEventHint,
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const OrganisePage())),
              ),
              _divider(),
              _row(
                context,
                Icons.luggage_rounded,
                words.myTrips,
                words.myTripsHint,
                key: const Key('me_trips'),
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const TripsPage())),
              ),
              _divider(),
              _row(
                context,
                Icons.vpn_key_rounded,
                words.hostHome,
                words.hostHomeHint,
                key: const Key('me_host'),
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const HostHomePage())),
              ),
              _divider(),
              _row(
                context,
                Icons.calendar_today_rounded,
                words.myBookings,
                words.myBookingsHint,
                key: const Key('me_bookings'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MyBookingsPage()),
                ),
              ),
              _divider(),
              _row(
                context,
                Icons.verified_rounded,
                words.getVerified,
                words.getVerifiedHint,
                key: const Key('me_verify'),
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const VerifyPage())),
              ),
              _divider(),
              _row(
                context,
                Icons.visibility_off_outlined,
                words.privacy,
                words.privacyHint,
                key: const Key('me_privacy'),
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const PrivacyPage())),
              ),
              _divider(),
              _row(
                context,
                Icons.shield_outlined,
                words.safetyCenter,
                words.safetyCenterHint,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SafetyCenterPage()),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        MelaCard(
          onTap: () =>
              context.read<AuthBloc>().add(const AuthSignOutRequested()),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.logout_rounded, color: AppColors.pink),
              const SizedBox(width: 12),
              Text(
                words.logOut,
                style: const TextStyle(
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
    Key? key,
    VoidCallback? onTap,
  }) => InkWell(
    key: key,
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

class _CompletionCard extends StatelessWidget {
  const _CompletionCard({
    required this.completion,
    required this.complete,
    required this.missing,
    required this.onTap,
  });

  final int completion;
  final bool complete;
  final List<String> missing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.profile;
    return MelaCard(
      key: const Key('me_completion'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  complete
                      ? words.profileLive
                      : words.profilePercentDone(completion),
                  style: const TextStyle(
                    color: AppColors.fg,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              Text(
                '$completion%',
                style: const TextStyle(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: completion / 100,
              minHeight: 8,
              backgroundColor: AppColors.bg,
              color: complete ? AppColors.leaf : AppColors.accent,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            complete
                ? completion < 100
                      ? words.liveAddPrompt
                      : words.fullVibeSet
                : words.toUnlockDiscover(
                    missing.map((m) => profileGapLabel(words, m)).join(' · '),
                  ),
            style: MelaText.muted(context, size: 12),
          ),
          if (!complete || completion < 100) ...[
            const SizedBox(height: 12),
            MelaButton(
              label: complete ? words.polishProfile : words.completeIt,
              style: complete ? MelaButtonStyle.line : MelaButtonStyle.primary,
              height: 46,
              onPressed: onTap,
            ),
          ],
        ],
      ),
    );
  }
}
