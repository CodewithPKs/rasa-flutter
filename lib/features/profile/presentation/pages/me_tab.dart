import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/config/env.dart';
import 'package:rasa/features/account/presentation/delete/pages/delete_account_page.dart';
import 'package:rasa/features/account/presentation/widgets/legal_links.dart';
import 'package:rasa/features/events/presentation/door/pages/hosted_events_page.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/icon_list_tile.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/features/appearance/domain/entities/app_appearance.dart';
import 'package:rasa/features/appearance/presentation/bloc/appearance_bloc.dart';
import 'package:rasa/features/appearance/presentation/widgets/appearance_sheet.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/events/presentation/pages/organise_page.dart';
import 'package:rasa/features/language/presentation/widgets/language_sheet.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/location/presentation/utils/location_label.dart';
import 'package:rasa/features/location/presentation/widgets/location_chip.dart';
import 'package:rasa/features/plus/presentation/pages/plus_page.dart';
import 'package:rasa/features/safety/presentation/privacy/pages/privacy_page.dart';
import 'package:rasa/features/safety/presentation/safety_center/pages/safety_center_page.dart';
import 'package:rasa/features/saved/presentation/pages/saved_page.dart';
import 'package:rasa/features/stays/presentation/host/pages/host_home_page.dart';
import 'package:rasa/features/stays/presentation/trips/pages/trips_page.dart';
import 'package:rasa/features/verification/presentation/verify/pages/verify_page.dart';

import '../bloc/my_profile_bloc.dart';
import '../widgets/me_completion.dart';
import '../widgets/me_group.dart';
import '../widgets/me_header.dart';
import '../widgets/me_plus_banner.dart';
import '../widgets/me_tiles.dart';

/// The Profile tab: who you are, then everything that is yours in groups.
class MeTab extends StatelessWidget {
  const MeTab({super.key, required this.onEditProfile});

  /// Opens the profile builder (owned by the shell).
  final VoidCallback onEditProfile;

  static void _open(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final s = context.watch<MyProfileBloc>().state;
    final words = context.l10n.profile;
    final languageWords = context.l10n.languagePicker;
    final placeWords = context.l10n.location;
    final where = context.select(
      (LocationBloc b) => locationLabel(placeWords, b.state),
    );
    // Null in tests that pump the tab without the app-wide bloc.
    final look = context.watch<AppearanceBloc?>()?.state.appearance;

    return ListView(
      padding: const EdgeInsets.only(
        top: AppSpace.sm,
        bottom: AppSpace.tabBottom,
      ),
      children: [
        _margin(
          Reveal(
            child: MeHeader(state: s, where: where, onEdit: onEditProfile),
          ),
        ),
        if (s.status == MyProfileStatus.ready && s.profile.completion < 100)
          _margin(
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.lg),
              child: MeCompletion(profile: s.profile, onTap: onEditProfile),
            ),
          ),
        _margin(
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.lg),
            child: Reveal(
              order: 1,
              child: MePlusBanner(
                onTap: () => _open(context, const PlusPage()),
              ),
            ),
          ),
        ),
        _margin(
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.lg),
            child: MeTiles(
              tiles: [
                (
                  key: const Key('me_editProfile'),
                  icon: Icons.auto_fix_high_rounded,
                  title: words.editProfile,
                  hint: words.editProfileHint,
                  onTap: onEditProfile,
                ),
                (
                  key: const Key('me_verify'),
                  icon: Icons.verified_rounded,
                  title: words.getVerified,
                  hint: words.getVerifiedHint,
                  onTap: () => _open(context, const VerifyPage()),
                ),
                (
                  key: const Key('me_saved'),
                  icon: Icons.favorite_rounded,
                  title: context.l10n.saved.title,
                  hint: context.l10n.saved.rowHint,
                  onTap: () => _open(context, const SavedPage()),
                ),
                (
                  key: const Key('me_trips'),
                  icon: Icons.luggage_rounded,
                  title: words.myTrips,
                  hint: words.myTripsHint,
                  onTap: () => _open(context, const TripsPage()),
                ),
              ],
            ),
          ),
        ),
        MeGroup(
          title: words.groupHosting,
          rows: [
            _row(
              key: const Key('me_hostEvent'),
              icon: Icons.celebration_outlined,
              title: words.hostEvent,
              hint: words.hostEventHint,
              onTap: () => _open(context, const OrganisePage()),
            ),
            _row(
              key: const Key('me_myEvents'),
              icon: Icons.door_front_door_outlined,
              title: context.l10n.events.myEvents,
              hint: context.l10n.events.myEventsHint,
              onTap: () => _open(context, const HostedEventsPage()),
            ),
            _row(
              key: const Key('me_host'),
              icon: Icons.vpn_key_outlined,
              title: words.hostHome,
              hint: words.hostHomeHint,
              onTap: () => _open(context, const HostHomePage()),
            ),
          ],
        ),
        MeGroup(
          title: words.groupSafety,
          rows: [
            _row(
              key: const Key('me_privacy'),
              icon: Icons.visibility_off_outlined,
              title: words.privacy,
              hint: words.privacyHint,
              onTap: () => _open(context, const PrivacyPage()),
            ),
            _row(
              key: const Key('me_safety'),
              icon: Icons.shield_outlined,
              title: words.safetyCenter,
              hint: words.safetyCenterHint,
              onTap: () => _open(context, const SafetyCenterPage()),
            ),
          ],
        ),
        MeGroup(
          title: words.groupSettings,
          rows: [
            _row(
              key: const Key('me_location'),
              icon: Icons.place_outlined,
              title: words.location,
              hint: where,
              onTap: () => showLocationSheet(context),
            ),
            _row(
              key: const Key('me_language'),
              icon: Icons.translate_rounded,
              title: languageWords.rowLabel,
              hint: languageWords.nameOf(context.l10n.language),
              onTap: () => LanguageSheet.show(context),
            ),
            _row(
              key: const Key('me_appearance'),
              icon: Icons.contrast_rounded,
              title: context.l10n.appearance.title,
              hint: context.l10n.appearance.nameOf(
                (look ?? AppAppearance.system).code,
              ),
              onTap: look == null ? null : () => AppearanceSheet.show(context),
            ),
          ],
        ),
        MeGroup(
          title: context.l10n.account.group,
          rows: [
            if (Env.legalUrl != null) ...[
              _row(
                key: const Key('me_privacyPolicy'),
                icon: Icons.policy_outlined,
                title: context.l10n.account.privacyPolicy,
                hint: context.l10n.account.privacyPolicyHint,
                onTap: () => openLegalPage(context, LegalPage.privacy),
              ),
              _row(
                key: const Key('me_terms'),
                icon: Icons.description_outlined,
                title: context.l10n.account.terms,
                hint: context.l10n.account.termsHint,
                onTap: () => openLegalPage(context, LegalPage.terms),
              ),
            ],
            _row(
              key: const Key('me_deleteAccount'),
              icon: Icons.delete_outline_rounded,
              title: context.l10n.account.deleteTitle,
              hint: context.l10n.account.deleteHint,
              onTap: () => _open(context, const DeleteAccountPage()),
            ),
          ],
        ),
        _margin(
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.section),
            child: SecondaryButton(
              key: const Key('me_signOut'),
              label: words.logOut,
              leadingIcon: Icons.logout_rounded,
              destructive: true,
              onPressed: () =>
                  context.read<AuthBloc>().add(const AuthSignOutRequested()),
            ),
          ),
        ),
      ],
    );
  }

  static Widget _margin(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
    child: child,
  );

  static Widget _row({
    required Key key,
    required IconData icon,
    required String title,
    required String hint,
    required VoidCallback? onTap,
  }) => IconListTile(
    key: key,
    icon: icon,
    title: title,
    subtitle: hint,
    leading: IconListTileLeading.tile,
    dense: true,
    showChevron: true,
    onTap: onTap,
  );
}
