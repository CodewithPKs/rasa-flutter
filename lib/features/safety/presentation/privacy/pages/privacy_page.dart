import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/safety_strings.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/core/widgets/reload_widget.dart';

import '../../../domain/entities/safety_entities.dart';
import '../../utils/safety_failure_message.dart';
import '../bloc/privacy_bloc.dart';

/// "Privacy & visibility": who sees my photos and profile, who messages
/// first, and hiding from people in my phone's contacts. All free.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PrivacyBloc>()..add(const PrivacyOpened()),
      child: const _PrivacyView(),
    );
  }
}

class _PrivacyView extends StatelessWidget {
  const _PrivacyView();

  /// Each switch's title and what it does, in the app language.
  static (String, String) _copy(SafetyStrings words, PrivacySwitch which) =>
      switch (which) {
        PrivacySwitch.hidePhotosUntilMatch => (
          words.hidePhotosTitle,
          words.hidePhotosDetail,
        ),
        PrivacySwitch.incognito => (
          words.incognitoTitle,
          words.incognitoDetail,
        ),
        PrivacySwitch.firstMoveOnly => (
          words.firstMoveTitle,
          words.firstMoveDetail,
        ),
        PrivacySwitch.verifiedOnly => (
          words.verifiedOnlyTitle,
          words.verifiedOnlyDetail,
        ),
      };

  @override
  Widget build(BuildContext context) {
    return BlocListener<PrivacyBloc, PrivacyState>(
      listenWhen: (a, b) => a.noticeTick != b.noticeTick,
      listener: (context, state) {
        final words = context.l10n.safety;
        final failure = state.noticeFailure;
        final text = switch (state.notice) {
          PrivacyNotice.failed =>
            failure == null
                ? words.saveFailed
                : safetyFailureMessage(failure, context.l10n),
          PrivacyNotice.contactsHidden => words.hiddenFromContacts(
            state.settings.hiddenContacts,
          ),
          PrivacyNotice.contactsCleared => words.contactsCanSeeYou,
          PrivacyNotice.none => null,
        };
        if (text == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(text)));
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          iconTheme: const IconThemeData(color: AppColors.fg),
          title: Text(
            context.l10n.safety.privacyTitle,
            style: const TextStyle(
              color: AppColors.fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: MelaBackground(
          child: BlocBuilder<PrivacyBloc, PrivacyState>(
            builder: (context, state) {
              if (state.status == PrivacyStatus.initial ||
                  state.status == PrivacyStatus.loading) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                );
              }
              if (state.status == PrivacyStatus.failure) {
                final failure = state.failure;
                return ReloadWidget(
                  errorMessage: failure == null
                      ? context.l10n.safety.privacyLoadFailed
                      : safetyFailureMessage(failure, context.l10n),
                  onReload: () =>
                      context.read<PrivacyBloc>().add(const PrivacyOpened()),
                );
              }
              return _body(context, state);
            },
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, PrivacyState state) {
    final words = context.l10n.safety;
    final s = state.settings;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
      children: [
        Text(words.privacyIntro, style: MelaText.muted(context)),
        const SizedBox(height: 16),
        Text(words.datingSection, style: MelaText.h3(context)),
        const SizedBox(height: 8),
        if (!s.hasProfile) ...[
          MelaCard(
            key: const Key('privacy_noProfile'),
            padding: const EdgeInsets.all(14),
            child: Text(words.noDatingProfile, style: MelaText.muted(context)),
          ),
          const SizedBox(height: 10),
        ],
        MelaCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final which in PrivacySwitch.values) ...[
                if (which != PrivacySwitch.values.first)
                  const Divider(height: 1, color: AppColors.line),
                _switchRow(context, state, which),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(words.hideFromContactsTitle, style: MelaText.h3(context)),
        const SizedBox(height: 8),
        _contactsCard(context, state),
        const SizedBox(height: 22),
        MelaCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.screenshot_monitor_rounded,
                color: AppColors.accent,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  words.screenshotsBlocked,
                  style: MelaText.muted(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _switchRow(
    BuildContext context,
    PrivacyState state,
    PrivacySwitch which,
  ) {
    final (title, sub) = _copy(context.l10n.safety, which);
    final enabled = state.settings.hasProfile && !state.saving.contains(which);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(sub, style: MelaText.muted(context, size: 12)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            key: Key('privacy_switch_${which.apiField}'),
            value: state.settings.valueOf(which),
            activeThumbColor: AppColors.accentInk,
            activeTrackColor: AppColors.accent,
            onChanged: enabled
                ? (on) => context.read<PrivacyBloc>().add(
                    PrivacySwitchToggled(which, on: on),
                  )
                : null,
          ),
        ],
      ),
    );
  }

  Widget _contactsCard(BuildContext context, PrivacyState state) {
    final bloc = context.read<PrivacyBloc>();
    final words = context.l10n.safety;
    final count = state.settings.hiddenContacts;
    return MelaCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (count > 0) ...[
            Row(
              children: [
                const Icon(
                  Icons.visibility_off_rounded,
                  color: AppColors.leaf,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    words.hiddenFromNumbers(count),
                    key: const Key('privacy_hiddenCount'),
                    style: const TextStyle(
                      color: AppColors.fg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Text(words.hideFromContactsExplainer, style: MelaText.muted(context)),
          const SizedBox(height: 8),
          Text(
            words.contactsDisclosure,
            key: const Key('privacy_contactsDisclosure'),
            style: MelaText.muted(context, size: 12),
          ),
          const SizedBox(height: 14),
          MelaButton(
            key: const Key('privacy_hideContacts'),
            label: count > 0
                ? words.updateFromContacts
                : words.allowContactsAndHide,
            icon: Icons.contacts_rounded,
            isLoading: state.contactsBusy,
            onPressed: state.contactsBusy
                ? null
                : () => bloc.add(const HideFromContactsPressed()),
          ),
          if (count > 0) ...[
            const SizedBox(height: 10),
            MelaButton(
              key: const Key('privacy_stopHiding'),
              label: words.stopHiding,
              style: MelaButtonStyle.line,
              onPressed: state.contactsBusy
                  ? null
                  : () => bloc.add(const StopHidingFromContactsPressed()),
            ),
          ],
        ],
      ),
    );
  }
}
