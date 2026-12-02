import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/core/widgets/reload_widget.dart';

import '../../../domain/entities/safety_entities.dart';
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

  static const _copy = <PrivacySwitch, (String, String)>{
    PrivacySwitch.hidePhotosUntilMatch: (
      'Hide my photos until we match',
      'People see your name, age and vibe. Photos unlock only after you both like each other.',
    ),
    PrivacySwitch.incognito: (
      'Incognito',
      'Only people you have liked can see you in Discover.',
    ),
    PrivacySwitch.firstMoveOnly: (
      'I message first',
      'After a match, the chat opens only when you send the first message.',
    ),
    PrivacySwitch.verifiedOnly: (
      'Verified profiles only',
      'Discover shows only people who passed the selfie check ✓.',
    ),
  };

  @override
  Widget build(BuildContext context) {
    return BlocListener<PrivacyBloc, PrivacyState>(
      listenWhen: (a, b) => a.noticeTick != b.noticeTick,
      listener: (context, state) {
        final text = switch (state.notice) {
          PrivacyNotice.failed =>
            state.noticeFailure?.message ?? 'Could not save. Try again.',
          PrivacyNotice.contactsHidden =>
            'Hidden from ${state.settings.hiddenContacts} contacts ✅',
          PrivacyNotice.contactsCleared => 'Your contacts can see you again',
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
          title: const Text(
            'Privacy & visibility',
            style: TextStyle(color: AppColors.fg, fontWeight: FontWeight.w700),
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
                return ReloadWidget(
                  errorMessage:
                      state.failure?.message ??
                      'Could not load your privacy settings',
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
    final s = state.settings;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
      children: [
        Text(
          'You decide who sees you. Every switch here is free.',
          style: MelaText.muted(context),
        ),
        const SizedBox(height: 16),
        Text('Dating', style: MelaText.h3(context)),
        const SizedBox(height: 8),
        if (!s.hasProfile) ...[
          MelaCard(
            key: const Key('privacy_noProfile'),
            padding: const EdgeInsets.all(14),
            child: Text(
              'These switches work once your dating profile is made. '
              'Me → Edit profile.',
              style: MelaText.muted(context),
            ),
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
        Text('Hide me from my contacts', style: MelaText.h3(context)),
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
                  'Screenshots and screen recording are blocked on Discover, '
                  'so nobody can capture your photos there.',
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
    final (title, sub) = _copy[which]!;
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
                    'Hidden from $count numbers in your contacts',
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
          Text(
            'People saved in your phone — family, relatives, your ex — '
            'won’t see you in Discover or Nearby, and you won’t see them.',
            style: MelaText.muted(context),
          ),
          const SizedBox(height: 8),
          Text(
            'To do this, Rasa reads only the phone numbers in your contacts '
            '(never names or anything else). Our server turns each number '
            'into a locked code and keeps only that code. Turn it off any '
            'time and the codes are deleted.',
            key: const Key('privacy_contactsDisclosure'),
            style: MelaText.muted(context, size: 12),
          ),
          const SizedBox(height: 14),
          MelaButton(
            key: const Key('privacy_hideContacts'),
            label: count > 0
                ? 'Update from my contacts'
                : 'Allow contacts & hide me',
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
              label: 'Stop hiding from contacts',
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
