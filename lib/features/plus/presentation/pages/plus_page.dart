import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/payments/presentation/utils/payment_failure_message.dart';

import '../bloc/plus_bloc.dart';

String _inr(int m) => '₹${(m / 100).round()}';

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

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.plus;
    return BlocProvider(
      create: (_) => sl<PlusBloc>()..add(const PlusRequested()),
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          iconTheme: const IconThemeData(color: AppColors.fg),
          title: Text(
            words.title,
            style: const TextStyle(
              color: AppColors.fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: MelaBackground(
          child: BlocConsumer<PlusBloc, PlusState>(
            listenWhen: (a, b) => a.tick != b.tick,
            listener: (context, state) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(_outcomeText(context, state))),
              );
            },
            builder: (context, state) {
              if (state.status == PlusStatus.loading ||
                  state.status == PlusStatus.initial) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                );
              }
              return Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.pink, Color(0xFF7B1E3C)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.workspace_premium_rounded,
                                color: Colors.white,
                                size: 30,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                words.fromPrice,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                words.cancelAnyTime,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        for (var i = 0; i < state.plans.length; i++)
                          _planRow(context, state, i),
                        const SizedBox(height: 16),
                        MelaCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final f in words.perks)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 5,
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.check_rounded,
                                        size: 16,
                                        color: AppColors.accent,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          f,
                                          style: const TextStyle(
                                            color: AppColors.fg,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _foot(context, state),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _planRow(BuildContext context, PlusState s, int i) {
    final p = s.plans[i];
    final on = s.selected == i;
    final perMonth = p.days >= 30
        ? (p.priceMinor / (p.days / 30)).round()
        : p.priceMinor;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () => context.read<PlusBloc>().add(PlusPlanSelected(i)),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: on ? AppColors.accentSoft : AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: on ? AppColors.accent : AppColors.line,
              width: on ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: on ? AppColors.accent : AppColors.line,
                    width: on ? 7 : 2,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.label,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      _inr(p.priceMinor),
                      style: const TextStyle(
                        color: AppColors.fg,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                context.l10n.plus.perMonth(_inr(perMonth)),
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _foot(BuildContext context, PlusState s) {
    final words = context.l10n.plus;
    final contact = context.read<AuthBloc>().state.user?.phone;
    final price = s.plans.isEmpty
        ? 0
        : s.plans[s.selected.clamp(0, s.plans.length - 1)].priceMinor;
    return Container(
      padding: EdgeInsets.fromLTRB(
        18,
        12,
        18,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: Color(0xF2341143),
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _inr(price),
              style: const TextStyle(
                color: AppColors.fg,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          MelaButton(
            label: s.active ? words.isActive : words.subscribe,
            expand: false,
            isLoading: s.subscribing,
            onPressed: s.active
                ? null
                : () => context.read<PlusBloc>().add(
                    PlusSubscribePressed(
                      contact: contact == null ? null : '+$contact',
                      describePayment: words.paymentDescription,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
