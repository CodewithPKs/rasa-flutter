import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_skeleton.dart';
import 'package:rasa/core/widgets/buttons/button_pair.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/sticky_action_bar.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/web/app_only.dart';

import '../../../domain/entities/verification_entities.dart';
import '../../utils/verification_failure_message.dart';
import '../../widgets/verify_status_block.dart';
import '../bloc/verify_bloc.dart';
import '../widgets/pose_panel.dart';
import '../widgets/verify_intro.dart';

/// "Get verified": copy a random pose in a live selfie; a person at Rasa
/// compares it with your profile photos. Free, and the selfie is deleted
/// as soon as it's checked.
class VerifyPage extends StatelessWidget {
  const VerifyPage({super.key});

  @override
  Widget build(BuildContext context) {
    // The website leaves this to the phone app.
    if (context.inBrowser) {
      return const AppOnlyPage(feature: AppOnly.verification);
    }
    return BlocProvider(
      create: (_) => sl<VerifyBloc>()..add(const VerifyOpened()),
      child: const _VerifyView(),
    );
  }
}

class _VerifyView extends StatelessWidget {
  const _VerifyView();

  static const EdgeInsets _padding = EdgeInsets.fromLTRB(
    AppSpace.page,
    AppSpace.md,
    AppSpace.page,
    AppSpace.xxl,
  );

  Future<void> _takeSelfie(BuildContext context) async {
    final bloc = context.read<VerifyBloc>();
    final x = await ImagePicker().pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      maxWidth: 1280,
      imageQuality: 82,
    );
    if (x != null) bloc.add(SelfieTaken(x.path));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          PageHeader(
            title: context.l10n.verification.selfieTitle,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: BlocBuilder<VerifyBloc, VerifyState>(
              builder: (context, state) {
                final failure = state.failure;
                switch (state.status) {
                  case VerifyPageStatus.initial:
                  case VerifyPageStatus.loading:
                    return const AppSkeleton(
                      child: SingleChildScrollView(
                        padding: _padding,
                        child: VerifyIntro(),
                      ),
                    );
                  case VerifyPageStatus.failure:
                    return ReloadWidget(
                      errorMessage: failure == null
                          ? context.l10n.verification.loadFailed
                          : verificationFailureMessage(failure, context.l10n),
                      onReload: () =>
                          context.read<VerifyBloc>().add(const VerifyOpened()),
                    );
                  case VerifyPageStatus.ready:
                    return _ready(context, state);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _ready(BuildContext context, VerifyState state) {
    final theme = Theme.of(context);
    final failure = state.failure;
    final action = _action(context, state);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: _padding,
            children: [
              ..._body(context, state),
              if (failure != null) ...[
                const SizedBox(height: AppSpace.lg),
                Text(
                  verificationFailureMessage(failure, context.l10n),
                  key: const Key('verify_error'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (action != null) StickyActionBar(action: action),
      ],
    );
  }

  List<Widget> _body(BuildContext context, VerifyState state) {
    final colors = Theme.of(context).colorScheme;
    final words = context.l10n.verification;
    final selfie = state.verification.selfie;
    final challenge = state.challenge;
    if (selfie.verified) {
      return [
        VerifyStatusBlock(
          key: const Key('verify_done'),
          icon: Icons.verified_outlined,
          color: AppTones.of(context).success,
          title: words.verifiedTitle,
          body: words.verifiedBody,
        ),
      ];
    }
    if (selfie.pending) {
      return [
        VerifyStatusBlock(
          key: const Key('verify_pending'),
          icon: Icons.schedule_rounded,
          color: AppTones.of(context).warning,
          title: words.pendingTitle,
          body: words.pendingBody,
        ),
      ];
    }
    if (challenge != null) {
      return [
        PosePanel(
          key: const Key('verify_pose'),
          pose: challenge.label,
          photoPath: state.photoPath,
        ),
      ];
    }
    return [
      if (selfie.status == VerifyStatus.rejected) ...[
        VerifyStatusBlock(
          key: const Key('verify_rejected'),
          icon: Icons.error_outline_rounded,
          color: colors.error,
          title: words.notApproved,
          body: words.selfieRejected(selfie.reason),
        ),
        const SizedBox(height: AppSpace.md),
      ],
      const VerifyIntro(),
    ];
  }

  /// The step's one action; null when there is nothing left to do.
  Widget? _action(BuildContext context, VerifyState state) {
    final bloc = context.read<VerifyBloc>();
    final words = context.l10n.verification;
    final selfie = state.verification.selfie;
    if (selfie.verified || selfie.pending) return null;
    if (state.challenge == null) {
      return PrimaryButton(
        key: const Key('verify_start'),
        label: words.start,
        isLoading: state.busy,
        onPressed: () => bloc.add(const VerifyStarted()),
      );
    }
    if (state.photoPath == null) {
      return PrimaryButton(
        key: const Key('verify_camera'),
        label: words.takeSelfie,
        leadingIcon: Icons.photo_camera_outlined,
        onPressed: () => _takeSelfie(context),
      );
    }
    return ButtonPair(
      children: [
        SecondaryButton(
          key: const Key('verify_retake'),
          label: words.retake,
          onPressed: state.busy ? null : () => _takeSelfie(context),
        ),
        PrimaryButton(
          key: const Key('verify_send'),
          label: words.send,
          isLoading: state.busy,
          onPressed: () => bloc.add(const SelfieSent()),
        ),
      ],
    );
  }
}
