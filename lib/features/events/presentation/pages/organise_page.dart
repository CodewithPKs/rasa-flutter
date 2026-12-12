import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/sticky_action_bar.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/payments/presentation/utils/payment_failure_message.dart';

import '../bloc/organiser_bloc.dart';
import '../widgets/organise_form.dart';
import '../widgets/organiser_pass.dart';
import 'package:rasa/core/widgets/app_skeleton.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/web/app_only.dart';

class OrganisePage extends StatelessWidget {
  const OrganisePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<OrganiserBloc>()..add(const OrganiserStatusRequested()),
      child: const _OrganiseView(),
    );
  }
}

class _OrganiseView extends StatelessWidget {
  const _OrganiseView();

  void _onOutcome(BuildContext context, OrganiserState state) {
    final words = context.l10n.events;
    final messenger = ScaffoldMessenger.of(context);
    if (state.created) {
      messenger.showSnackBar(SnackBar(content: Text(words.published)));
      Navigator.of(context).maybePop();
    } else if (state.failure != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(paymentFailureMessage(state.failure!, context.l10n)),
        ),
      );
    } else if (state.isOrganiser) {
      messenger.showSnackBar(SnackBar(content: Text(words.passActive)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          PageHeader(
            title: context.l10n.events.organiseTitle,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: BlocConsumer<OrganiserBloc, OrganiserState>(
              listenWhen: (a, b) => a.tick != b.tick,
              listener: _onOutcome,
              builder: (context, state) {
                if (state.status != OrganiserStatus.ready) {
                  return const AppSkeleton(child: _PassOffer(becoming: false));
                }
                return state.isOrganiser
                    ? OrganiseForm(creating: state.creating)
                    : _PassOffer(becoming: state.becoming);
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// What the ₹9 pass is and what it gives, with one way to buy it.
class _PassOffer extends StatelessWidget {
  const _PassOffer({required this.becoming});

  final bool becoming;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    final theme = Theme.of(context);
    final contact = context.read<AuthBloc>().state.user?.phone;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.page,
              AppSpace.sm,
              AppSpace.page,
              AppSpace.xxl,
            ),
            children: [
              const Reveal(child: OrganiserPassCard()),
              const SizedBox(height: AppSpace.page),
              Reveal(
                order: 1,
                child: Text(words.passBody, style: theme.textTheme.bodyMedium),
              ),
              const SizedBox(height: AppSpace.page),
              OrganiserPerks(perks: words.passPerks),
            ],
          ),
        ),
        StickyActionBar(
          action: PrimaryButton(
            key: const Key('organise_becomeOrganiser'),
            label: words.becomeOrganiser,
            isLoading: becoming,
            // The website leaves payments to the phone app.
            onPressed: context.inBrowser
                ? () => showAppOnlySheet(context, AppOnly.payment)
                : () => context.read<OrganiserBloc>().add(
                    OrganiserBecomePressed(
                      contact: contact == null ? null : '+$contact',
                      paymentDescription: words.organiserPassPaymentDescription,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
