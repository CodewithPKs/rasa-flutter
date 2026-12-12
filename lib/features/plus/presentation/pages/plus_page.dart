import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/sticky_action_bar.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/payments/presentation/utils/payment_failure_message.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/web/app_only.dart';

import '../../domain/entities/plus_entities.dart';
import '../bloc/plus_bloc.dart';
import '../utils/plus_price.dart';
import '../widgets/plus_invitation.dart';
import '../widgets/plus_perks.dart';
import '../widgets/plus_plan_tile.dart';

/// Relaxxify Plus: what it really adds, what it costs, and one way to get it.
class PlusPage extends StatelessWidget {
  const PlusPage({super.key});

  /// The snackbar line after paying, or trying to.
  static String _outcomeText(BuildContext context, PlusState state) {
    if (state.active) return context.l10n.plus.activated;
    final failure = state.failure;
    return failure == null
        ? context.l10n.plus.subscribeFailed
        : paymentFailureMessage(failure, context.l10n);
  }

  /// What the plans look like while they load.
  static const _placeholders = [
    PlusPlan(
      plan: '1',
      priceMinor: 4900,
      days: 30,
      label: 'Relaxxify Plus plan',
    ),
    PlusPlan(
      plan: '2',
      priceMinor: 4900,
      days: 30,
      label: 'Relaxxify Plus plan',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PlusBloc>()..add(const PlusRequested()),
      child: Scaffold(
        body: Column(
          children: [
            PageHeader(
              title: context.l10n.plus.title,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: BlocConsumer<PlusBloc, PlusState>(
                listenWhen: (a, b) => a.tick != b.tick,
                listener: (context, state) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(_outcomeText(context, state))),
                  );
                },
                builder: _content,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, PlusState state) {
    final failure = state.failure;
    if (state.status == PlusStatus.failure) {
      return ReloadWidget(
        errorMessage: failure == null
            ? context.l10n.common.checkNetAndRetry
            : paymentFailureMessage(failure, context.l10n),
        onReload: () => context.read<PlusBloc>().add(const PlusRequested()),
      );
    }
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.page,
              AppSpace.sm,
              AppSpace.page,
              AppSpace.xxl,
            ),
            child: _story(context, state),
          ),
        ),
        if (state.plans.isNotEmpty) _foot(context, state),
      ],
    );
  }

  Widget _story(BuildContext context, PlusState state) {
    final loading = state.status != PlusStatus.ready;
    final plans = loading ? _placeholders : state.plans;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PlusInvitation(),
        const SizedBox(height: AppSpace.lg),
        const PlusPerks(),
        const SizedBox(height: AppSpace.sm),
        Skeletonizer(
          enabled: loading,
          child: Column(
            children: [
              for (final (i, plan) in plans.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: PlusPlanTile(
                    plan: plan,
                    selected: !loading && state.selected == i,
                    saving: loading ? 0 : plusSaving(plan, plans),
                    onTap: () =>
                        context.read<PlusBloc>().add(PlusPlanSelected(i)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _foot(BuildContext context, PlusState s) {
    final words = context.l10n.plus;
    final contact = context.read<AuthBloc>().state.user?.phone;
    final plan = s.plans[s.selected.clamp(0, s.plans.length - 1)];
    return StickyActionBar(
      action: Row(
        children: [
          Text(
            plusPrice(plan.priceMinor),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: AppSpace.xl),
          Expanded(
            child: PrimaryButton(
              label: s.active ? words.isActive : words.subscribe,
              isLoading: s.subscribing,
              onPressed: s.active
                  ? null
                  // The website leaves payments to the phone app.
                  : context.inBrowser
                  ? () => showAppOnlySheet(context, AppOnly.payment)
                  : () => context.read<PlusBloc>().add(
                      PlusSubscribePressed(
                        contact: contact == null ? null : '+$contact',
                        describePayment: words.paymentDescription,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
