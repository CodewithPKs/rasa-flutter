import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../bloc/safety_center_bloc.dart';

/// What the person sees right after holding SOS: every way to get help, in
/// the order that matters. Nothing here claims more than it does — the
/// buttons open the dialer / SMS / WhatsApp with everything filled in.
class SosPanel extends StatelessWidget {
  const SosPanel({super.key, required this.state});
  final SafetyCenterState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SafetyCenterBloc>();
    final words = context.l10n.safety;
    final receipt = state.receipt;
    final contacts = receipt?.contacts ?? state.contacts;
    final helplines = receipt?.helplines ?? const [];
    // What goes to the contacts, in the app language.
    final message = words.sosMessage(state.location?.mapUrl);

    return MelaCard(
      key: const Key('sos_panel'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.sos_rounded, color: AppColors.danger, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text(words.getHelpNow, style: MelaText.h3(context)),
              ),
              IconButton(
                key: const Key('sos_close'),
                tooltip: context.l10n.common.close,
                icon: const Icon(Icons.close_rounded, color: AppColors.muted),
                onPressed: () => bloc.add(const SosClosed()),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            state.location == null
                ? words.noLocationNote
                : words.locationInMessageNote,
            style: MelaText.muted(context, size: 12),
          ),
          const SizedBox(height: 14),
          MelaButton(
            key: const Key('sos_call112'),
            label: words.call112PoliceAmbulance,
            icon: Icons.call_rounded,
            style: MelaButtonStyle.pink,
            onPressed: () => bloc.add(const SosCallTapped('112')),
          ),
          const SizedBox(height: 10),
          if (contacts.isNotEmpty) ...[
            MelaButton(
              key: const Key('sos_textContacts'),
              label: words.textMyLocation(contacts.length, contacts.first.name),
              icon: Icons.sms_rounded,
              onPressed: () => bloc.add(SosTextTapped(message)),
            ),
            const SizedBox(height: 6),
            Text(
              words.smsWorksOffline,
              textAlign: TextAlign.center,
              style: MelaText.muted(context, size: 11),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final c in contacts)
                  MelaChip(
                    key: Key('sos_whatsapp_${c.phone}'),
                    label: words.whatsAppContact(c.name),
                    selected: false,
                    onTap: () => bloc.add(SosWhatsAppTapped(c, message)),
                  ),
              ],
            ),
          ] else
            MelaButton(
              key: const Key('sos_shareLocation'),
              label: words.sendMyLocation,
              icon: Icons.share_rounded,
              onPressed: () => bloc.add(SosShareTapped(message)),
            ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.line),
          const SizedBox(height: 8),
          for (final h in helplines.where((h) => h.number != '112'))
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.phone_in_talk_rounded,
                color: AppColors.leaf,
              ),
              title: Text(
                words.helplineLabel(h.number) ?? h.label,
                style: const TextStyle(color: AppColors.fg),
              ),
              trailing: Text(
                h.number,
                style: const TextStyle(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
              onTap: () => bloc.add(SosCallTapped(h.number)),
            ),
          const SizedBox(height: 6),
          Text(
            state.logged ? words.sosLogged : words.sosNotLogged,
            textAlign: TextAlign.center,
            style: MelaText.muted(context, size: 11),
          ),
        ],
      ),
    );
  }
}
