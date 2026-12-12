import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_skeleton.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/sticky_action_bar.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/web/app_only.dart';

import '../../utils/verification_failure_message.dart';
import '../../widgets/verify_status_block.dart';
import '../bloc/id_verify_bloc.dart';
import '../widgets/id_form.dart';

/// Government ID, checked once by a person at Rasa — needed to host a stay.
class IdVerifyPage extends StatelessWidget {
  const IdVerifyPage({super.key});

  @override
  Widget build(BuildContext context) {
    // The website leaves this to the phone app.
    if (context.inBrowser) {
      return const AppOnlyPage(feature: AppOnly.verification);
    }
    return BlocProvider(
      create: (_) => sl<IdVerifyBloc>()..add(const IdVerifyOpened()),
      child: const _IdVerifyView(),
    );
  }
}

class _IdVerifyView extends StatelessWidget {
  const _IdVerifyView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          PageHeader(
            title: context.l10n.verification.idTitle,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: BlocBuilder<IdVerifyBloc, IdVerifyState>(builder: _content),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, IdVerifyState state) {
    final bloc = context.read<IdVerifyBloc>();
    final words = context.l10n.verification;
    final failure = state.failure;
    if (state.status == IdVerifyStatus.loading ||
        state.status == IdVerifyStatus.initial) {
      return AppSkeleton(
        child: IgnorePointer(child: IdForm(state: state)),
      );
    }
    if (state.status == IdVerifyStatus.failure) {
      return ReloadWidget(
        errorMessage: failure == null
            ? words.loadFailed
            : verificationFailureMessage(failure, context.l10n),
        onReload: () => bloc.add(const IdVerifyOpened()),
      );
    }
    final id = state.verification.id;
    if (id.verified || id.pending) {
      final tones = AppTones.of(context);
      return Align(
        alignment: Alignment.topLeft,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.page),
          child: VerifyStatusBlock(
            key: Key(id.verified ? 'id_done' : 'id_pending'),
            icon: id.verified
                ? Icons.verified_user_outlined
                : Icons.schedule_rounded,
            color: id.verified ? tones.success : tones.warning,
            title: id.verified ? words.idVerified : words.idPending,
          ),
        ),
      );
    }
    return Column(
      children: [
        Expanded(child: IdForm(state: state)),
        StickyActionBar(
          action: PrimaryButton(
            key: const Key('id_submit'),
            label: words.sendForChecking,
            isLoading: state.busy,
            onPressed: state.canSubmit
                ? () => bloc.add(const IdSubmitted())
                : null,
          ),
        ),
      ],
    );
  }
}
