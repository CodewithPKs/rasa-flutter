import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';

import '../../../domain/entities/safety_entities.dart';
import '../../blocked_users/pages/blocked_users_page.dart';
import '../../trusted_contacts/pages/trusted_contacts_page.dart';
import '../../widgets/safety_row.dart';
import '../bloc/safety_center_bloc.dart';
import '../widgets/hold_to_sos.dart';
import '../widgets/safety_tips.dart';
import '../widgets/sos_panel.dart';

/// Safety center: hold-to-SOS, trusted contacts, blocked people, how to report.
class SafetyCenterPage extends StatelessWidget {
  const SafetyCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SafetyCenterBloc>()..add(const SafetyCenterOpened()),
      child: const _SafetyCenterView(),
    );
  }
}

class _SafetyCenterView extends StatelessWidget {
  const _SafetyCenterView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<SafetyCenterBloc, SafetyCenterState>(
      listenWhen: (a, b) => a.launchFailedTick != b.launchFailedTick,
      listener: (context, state) {
        final words = context.l10n.safety;
        final n = state.launchFailedNumber;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              n == null ? words.appDidNotOpen : words.dialerDidNotOpen(n),
            ),
          ),
        );
      },
      child: Scaffold(
        body: Column(
          children: [
            PageHeader(
              title: context.l10n.safety.centerTitle,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: BlocBuilder<SafetyCenterBloc, SafetyCenterState>(
                builder: (context, state) => ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.page,
                    AppSpace.md,
                    AppSpace.page,
                    AppSpace.xxl,
                  ),
                  children: [
                    if (state.sosPhase == SosPhase.ready)
                      SosPanel(state: state)
                    else
                      HoldToSos(locating: state.sosPhase == SosPhase.locating),
                    const SizedBox(height: AppSpace.lg),
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: Column(children: _links(context, state)),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    const SafetyTips(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _links(BuildContext context, SafetyCenterState state) {
    final words = context.l10n.safety;
    final names = state.contacts.map((c) => c.name).join(', ');
    return [
      SafetyRow(
        key: const Key('safety_trustedContacts'),
        icon: Icons.group_outlined,
        title: words.trustedContacts,
        hint: state.contacts.isEmpty ? words.trustedContactsHint : names,
        onTap: () async {
          final bloc = context.read<SafetyCenterBloc>();
          final saved = await Navigator.of(context).push<List<TrustedContact>>(
            MaterialPageRoute(builder: (_) => const TrustedContactsPage()),
          );
          if (saved != null) bloc.add(SafetyContactsChanged(saved));
        },
      ),
      AppCard.divider(context),
      SafetyRow(
        key: const Key('safety_blocked'),
        icon: Icons.block_rounded,
        title: words.blockedPeople,
        hint: words.blockedPeopleHint,
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const BlockedUsersPage())),
      ),
      AppCard.divider(context),
      SafetyRow(
        key: const Key('safety_howToReport'),
        icon: Icons.flag_outlined,
        title: words.reportSomeone,
        hint: words.reportSomeoneHint,
        onTap: () => AppInfoSheet.show(
          context,
          title: words.howToReportTitle,
          icon: Icons.flag_outlined,
          message: words.howToReportMessage,
          actionLabel: context.l10n.common.gotIt,
        ),
      ),
    ];
  }
}
