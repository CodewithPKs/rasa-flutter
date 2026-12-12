import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/web/app_only.dart';

import '../bloc/privacy_bloc.dart';

/// Hiding from the people saved in this phone: what it does, what Rasa reads
/// to do it, and the way back.
class HideFromContactsSection extends StatelessWidget {
  const HideFromContactsSection({super.key, required this.state});
  final PrivacyState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bloc = context.read<PrivacyBloc>();
    final words = context.l10n.safety;
    final count = state.settings.hiddenContacts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (count > 0) ...[
                Row(
                  children: [
                    Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: AppTones.of(context).success,
                    ),
                    const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Text(
                        words.hiddenFromNumbers(count),
                        key: const Key('privacy_hiddenCount'),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.sm),
              ],
              Text(
                words.hideFromContactsExplainer,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpace.md),
              Text(
                words.contactsDisclosure,
                key: const Key('privacy_contactsDisclosure'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.md),
        // What is agreed to has to be readable whole, on one line.
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.1,
          child: PrimaryButton(
            key: const Key('privacy_hideContacts'),
            label: count > 0
                ? words.updateFromContacts
                : words.allowContactsAndHide,
            isLoading: state.contactsBusy,
            onPressed: state.contactsBusy
                ? null
                // The website has no address book to read.
                : context.inBrowser
                ? () => showAppOnlySheet(context, AppOnly.contacts)
                : () => bloc.add(const HideFromContactsPressed()),
          ),
        ),
        if (count > 0) ...[
          const SizedBox(height: AppSpace.sm),
          SecondaryButton(
            key: const Key('privacy_stopHiding'),
            label: words.stopHiding,
            onPressed: state.contactsBusy
                ? null
                : () => bloc.add(const StopHidingFromContactsPressed()),
          ),
        ],
      ],
    );
  }
}
