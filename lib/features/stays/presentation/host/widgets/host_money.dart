import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/progress_indecator.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../widgets/stay_format.dart';
import '../bloc/host_home_bloc.dart';
import 'host_sheets.dart';

/// The till of the business: what Rasa owes the host in the largest figures of
/// the page, what is still to come, what was paid, and where it is sent.
class HostMoney extends StatelessWidget {
  const HostMoney({
    super.key,
    required this.earnings,
    required this.payout,
    required this.savingPayout,
  });

  final HostEarnings earnings;
  final HostPayout payout;
  final bool savingPayout;

  Future<void> _editPayout(BuildContext context) async {
    final bloc = context.read<HostHomeBloc>();
    final next = await askForPayout(context, payout);
    if (next != null) bloc.add(HostPayoutSaved(next));
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    // With this context, above the panel: the sheet keeps the page's theme.
    void edit() => _editPayout(context);
    return WinePanel(
      padding: EdgeInsets.zero,
      child: Builder(
        builder: (context) {
          final text = Theme.of(context).textTheme;
          final tones = AppTones.of(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                key: const Key('host_earnings'),
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.page,
                  AppSpace.page,
                  AppSpace.page,
                  AppSpace.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      words.earningsTitle,
                      style: text.headlineSmall?.copyWith(
                        color: tones.art.champagne,
                      ),
                    ),
                    const SizedBox(height: AppSpace.sm),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _Money(
                        earnings.dueMinor,
                        style: text.displayLarge?.copyWith(fontSize: 60),
                      ),
                    ),
                    Text(
                      words.earningsDue,
                      style: text.bodyMedium?.copyWith(color: tones.onPhoto),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _Figure(
                              icon: Icons.event_available_rounded,
                              label: words.earningsUpcoming,
                              minor: earnings.upcomingMinor,
                            ),
                          ),
                          const SizedBox(width: AppSpace.md),
                          Expanded(
                            child: _Figure(
                              icon: Icons.task_alt_rounded,
                              label: words.earningsPaid,
                              minor: earnings.paidMinor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              _PayoutRow(payout: payout, saving: savingPayout, onEdit: edit),
            ],
          );
        },
      ),
    );
  }
}

/// An amount that counts up once, in the serif. It shrinks before it breaks.
class _Money extends StatelessWidget {
  const _Money(this.minor, {required this.style});

  final int minor;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Semantics(
      label: inr(minor),
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: minor.toDouble()),
        duration: AppMotion.of(context, const Duration(milliseconds: 900)),
        curve: AppMotion.curve,
        builder: (_, v, _) => Text(
          inr(v.round()),
          style: style?.copyWith(
            height: 1.1,
            fontFeatures: const [
              FontFeature.liningFigures(),
              FontFeature.tabularFigures(),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Figure extends StatelessWidget {
  const _Figure({required this.icon, required this.label, required this.minor});

  final IconData icon;
  final String label;
  final int minor;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(AppSpace.md),
        decoration: BoxDecoration(
          color: tones.art.night.withValues(alpha: 0.55),
          borderRadius: AppRadius.mdAll,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: tones.art.champagne),
                const SizedBox(width: 6),
                Expanded(child: Text(label, style: text.bodySmall)),
              ],
            ),
            const SizedBox(height: 2),
            // One height, however far a long amount has to shrink.
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(30),
              child: _Money(minor, style: text.headlineMedium),
            ),
          ],
        ),
      ),
    );
  }
}

/// Where the money goes, along the foot of the till.
class _PayoutRow extends StatelessWidget {
  const _PayoutRow({
    required this.payout,
    required this.saving,
    required this.onEdit,
  });

  final HostPayout payout;
  final bool saving;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    final ink = tones.art.champagne;
    return Container(
      key: const Key('host_payout'),
      color: tones.art.night.withValues(alpha: 0.55),
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.sm,
        AppSpace.sm,
        AppSpace.sm,
      ),
      child: Row(
        children: [
          Icon(
            payout.isSet
                ? Icons.account_balance_rounded
                : Icons.error_outline_rounded,
            size: 22,
            color: payout.isSet ? ink : tones.warning,
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payout.isSet
                      ? words.paidTo(payout.upiId)
                      : words.addUpiToGetPaid,
                  key: const Key('host_payoutTitle'),
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  payout.isSet ? payout.accountName : words.payoutAfterCheckout,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (saving)
            const SizedBox.square(
              dimension: 48,
              child: Padding(
                padding: EdgeInsets.all(AppSpace.md),
                child: ProgressIndecator(strokeWidth: 2),
              ),
            )
          else
            TextButton(
              key: const Key('host_payoutEdit'),
              style: TextButton.styleFrom(foregroundColor: ink),
              onPressed: onEdit,
              child: Text(payout.isSet ? words.change : words.add),
            ),
        ],
      ),
    );
  }
}
