import 'package:flutter/material.dart';
import 'package:rasa/features/safety/presentation/widgets/wine_intro.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/safety_strings.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/app_skeleton.dart';
import 'package:rasa/core/widgets/heat_ring.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/section_header.dart';

import '../../../domain/entities/safety_entities.dart';
import '../../utils/safety_failure_message.dart';
import '../../widgets/safety_row.dart';
import '../bloc/privacy_bloc.dart';
import '../widgets/hide_from_contacts.dart';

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
        body: Column(
          children: [
            PageHeader(
              title: context.l10n.safety.privacyTitle,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: BlocBuilder<PrivacyBloc, PrivacyState>(
                builder: (context, state) {
                  if (state.status == PrivacyStatus.failure) {
                    final failure = state.failure;
                    return ReloadWidget(
                      errorMessage: failure == null
                          ? context.l10n.safety.privacyLoadFailed
                          : safetyFailureMessage(failure, context.l10n),
                      onReload: () => context.read<PrivacyBloc>().add(
                        const PrivacyOpened(),
                      ),
                    );
                  }
                  final body = _body(context, state);
                  return state.status == PrivacyStatus.ready
                      ? body
                      : AppSkeleton(child: IgnorePointer(child: body));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, PrivacyState state) {
    final words = context.l10n.safety;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.sm,
        AppSpace.page,
        AppSpace.xxl,
      ),
      children: [
        WineIntro(body: words.privacyIntro, trailing: _ring(context, state)),
        const SizedBox(height: AppSpace.page),
        SectionHeader(title: words.datingSection),
        if (!state.settings.hasProfile)
          Padding(
            key: const Key('privacy_noProfile'),
            padding: const EdgeInsets.only(top: AppSpace.sm),
            child: Text(words.noDatingProfile, style: muted),
          ),
        const SizedBox(height: AppSpace.sm),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final which in PrivacySwitch.values) ...[
                if (which != PrivacySwitch.values.first)
                  AppCard.divider(context),
                _switchRow(context, state, which),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpace.page),
        SectionHeader(title: words.hideFromContactsTitle),
        const SizedBox(height: AppSpace.sm),
        HideFromContactsSection(state: state),
        const SizedBox(height: AppSpace.page),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.screenshot_monitor_outlined,
              size: 22,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(child: Text(words.screenshotsBlocked, style: muted)),
          ],
        ),
      ],
    );
  }

  /// How many of the switches are on, as a ring.
  Widget _ring(BuildContext context, PrivacyState state) {
    final on = PrivacySwitch.values.where(state.settings.valueOf).length;
    final art = AppTones.of(context).art;
    return ExcludeSemantics(
      child: HeatRing(
        value: on / PrivacySwitch.values.length,
        size: 68,
        child: CircleAvatar(
          backgroundColor: art.night,
          child: Icon(
            on == 0 ? Icons.visibility_rounded : Icons.visibility_off_rounded,
            size: 26,
            color: art.champagne,
          ),
        ),
      ),
    );
  }

  static IconData _icon(PrivacySwitch which) => switch (which) {
    PrivacySwitch.hidePhotosUntilMatch => Icons.no_photography_rounded,
    PrivacySwitch.incognito => Icons.visibility_off_rounded,
    PrivacySwitch.firstMoveOnly => Icons.chat_rounded,
    PrivacySwitch.verifiedOnly => Icons.verified_rounded,
  };

  Widget _switchRow(
    BuildContext context,
    PrivacyState state,
    PrivacySwitch which,
  ) {
    final theme = Theme.of(context);
    final (title, sub) = _copy(context.l10n.safety, which);
    final enabled = state.settings.hasProfile && !state.saving.contains(which);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            SafetyIcon(icon: _icon(which), on: state.settings.valueOf(which)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Switch(
              key: Key('privacy_switch_${which.apiField}'),
              value: state.settings.valueOf(which),
              onChanged: enabled
                  ? (on) => context.read<PrivacyBloc>().add(
                      PrivacySwitchToggled(which, on: on),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
