import 'package:flutter/material.dart';
import 'package:rasa/core/config/env.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/theme/app_tones.dart';

/// The public pages on the website. They exist only once `LEGAL_URL` is set.
enum LegalPage {
  privacy('privacy'),
  terms('terms');

  const LegalPage(this.path);
  final String path;
}

Future<void> openLegalPage(BuildContext context, LegalPage page) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.l10n.account.linkFailed;
  final ok = await sl<ExternalActions>().openUrl(
    '${Env.legalUrl}/${page.path}',
  );
  if (!ok) messenger.showSnackBar(SnackBar(content: Text(failed)));
}

/// "By continuing you agree to our Terms of use · Privacy policy", under the
/// sign-in button. Nothing until the pages are published.
class LegalNote extends StatelessWidget {
  const LegalNote({super.key});

  @override
  Widget build(BuildContext context) {
    if (Env.legalUrl == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final words = context.l10n.account;
    Widget link(String label, LegalPage page) => TextButton(
      key: Key('legal_${page.name}'),
      style: TextButton.styleFrom(
        foregroundColor: AppTones.of(context).accentText,
        textStyle: theme.textTheme.labelLarge,
      ),
      onPressed: () => openLegalPage(context, page),
      child: Text(label),
    );
    return Column(
      children: [
        Text(
          words.agreeNote,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            link(words.terms, LegalPage.terms),
            link(words.privacyPolicy, LegalPage.privacy),
          ],
        ),
      ],
    );
  }
}
