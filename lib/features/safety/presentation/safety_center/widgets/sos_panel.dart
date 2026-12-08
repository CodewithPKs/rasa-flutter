import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_card.dart';

import '../../widgets/danger_button.dart';
import '../../widgets/safety_row.dart';
import '../bloc/safety_center_bloc.dart';

/// What the person sees right after holding SOS: every way to get help, in
/// the order that matters. Nothing here claims more than it does — the
/// buttons open the dialer / SMS / WhatsApp with everything filled in.
class SosPanel extends StatelessWidget {
  const SosPanel({super.key, required this.state});
  final SafetyCenterState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    final bloc = context.read<SafetyCenterBloc>();
    final words = context.l10n.safety;
    final receipt = state.receipt;
    final contacts = receipt?.contacts ?? state.contacts;
    final helplines = (receipt?.helplines ?? const [])
        .where((h) => h.number != '112')
        .toList();
    // What goes to the contacts, in the app language.
    final message = words.sosMessage(state.location?.mapUrl);
    final note = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    Widget group(List<Widget> rows) => AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0) AppCard.divider(context),
            row,
          ],
        ],
      ),
    );

    return Column(
      key: const Key('sos_panel'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WinePanel.rings(
          focus: const Alignment(1, -1),
          padding: const EdgeInsets.fromLTRB(
            AppSpace.page,
            AppSpace.sm,
            AppSpace.sm,
            AppSpace.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        words.getHelpNow,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: tones.art.champagne,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('sos_close'),
                    tooltip: context.l10n.common.close,
                    style: IconButton.styleFrom(
                      minimumSize: const Size.square(48),
                      backgroundColor: tones.art.night,
                      foregroundColor: tones.onPhoto,
                    ),
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => bloc.add(const SosClosed()),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(
                  top: AppSpace.xs,
                  right: AppSpace.md,
                ),
                child: Text(
                  state.location == null
                      ? words.noLocationNote
                      : words.locationInMessageNote,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: tones.onPhoto,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.md),
        DangerButton(
          key: const Key('sos_call112'),
          label: words.call112PoliceAmbulance,
          icon: Icons.call_rounded,
          large: true,
          onPressed: () => bloc.add(const SosCallTapped('112')),
        ),
        const SizedBox(height: 10),
        if (contacts.isNotEmpty) ...[
          DangerButton(
            key: const Key('sos_textContacts'),
            label: words.textMyLocation(contacts.length, contacts.first.name),
            icon: Icons.sms_outlined,
            soft: true,
            large: true,
            onPressed: () => bloc.add(SosTextTapped(message)),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(words.smsWorksOffline, textAlign: TextAlign.center, style: note),
          const SizedBox(height: AppSpace.md),
          group([
            for (final c in contacts)
              SafetyRow(
                key: Key('sos_whatsapp_${c.phone}'),
                icon: Icons.chat_outlined,
                title: words.whatsAppContact(c.name),
                onTap: () => bloc.add(SosWhatsAppTapped(c, message)),
              ),
          ]),
        ] else
          DangerButton(
            key: const Key('sos_shareLocation'),
            label: words.sendMyLocation,
            icon: Icons.share_outlined,
            soft: true,
            large: true,
            onPressed: () => bloc.add(SosShareTapped(message)),
          ),
        if (helplines.isNotEmpty) ...[
          const SizedBox(height: AppSpace.md),
          group([
            for (final h in helplines)
              SafetyRow(
                icon: Icons.phone_in_talk_outlined,
                title: words.helplineLabel(h.number) ?? h.label,
                value: h.number,
                onTap: () => bloc.add(SosCallTapped(h.number)),
              ),
          ]),
        ],
        const SizedBox(height: AppSpace.md),
        Text(state.logged ? words.sosLogged : words.sosNotLogged, style: note),
      ],
    );
  }
}
