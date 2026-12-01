import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/core/widgets/reload_widget.dart';

import '../../../domain/entities/verification_entities.dart';
import '../bloc/verify_bloc.dart';

/// "Get verified ✓": copy a random pose in a live selfie; a person at Rasa
/// compares it with your profile photos. Free, and the selfie is deleted
/// as soon as it's checked.
class VerifyPage extends StatelessWidget {
  const VerifyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<VerifyBloc>()..add(const VerifyOpened()),
      child: const _VerifyView(),
    );
  }
}

class _VerifyView extends StatelessWidget {
  const _VerifyView();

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
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        iconTheme: const IconThemeData(color: AppColors.fg),
        title: const Text(
          'Get verified',
          style: TextStyle(color: AppColors.fg, fontWeight: FontWeight.w700),
        ),
      ),
      body: MelaBackground(
        child: BlocBuilder<VerifyBloc, VerifyState>(
          builder: (context, state) {
            final bloc = context.read<VerifyBloc>();
            if (state.status == VerifyPageStatus.loading ||
                state.status == VerifyPageStatus.initial) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              );
            }
            if (state.status == VerifyPageStatus.failure) {
              return ReloadWidget(
                errorMessage: state.failure?.message ?? 'Could not load',
                onReload: () => bloc.add(const VerifyOpened()),
              );
            }
            final selfie = state.verification.selfie;
            return ListView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
              children: [
                if (selfie.verified)
                  _statusCard(
                    context,
                    key: const Key('verify_done'),
                    icon: Icons.verified_rounded,
                    color: AppColors.leaf,
                    title: 'You’re verified ✅',
                    body:
                        'The badge shows on your profile, in Discover and in chat.',
                  )
                else if (selfie.pending)
                  _statusCard(
                    context,
                    key: const Key('verify_pending'),
                    icon: Icons.hourglass_top_rounded,
                    color: AppColors.accent,
                    title: 'Being checked',
                    body:
                        'A person at Rasa is comparing your selfie with your '
                        'photos. The badge appears once it’s approved.',
                  )
                else if (state.challenge != null)
                  _capture(context, state)
                else ...[
                  if (selfie.status == VerifyStatus.rejected)
                    _statusCard(
                      context,
                      key: const Key('verify_rejected'),
                      icon: Icons.error_outline_rounded,
                      color: AppColors.danger,
                      title: 'Not approved',
                      body: selfie.reason.isEmpty
                          ? 'Try again with a clear, well-lit selfie.'
                          : '${selfie.reason}. Try again with a clear, well-lit selfie.',
                    ),
                  const SizedBox(height: 8),
                  _intro(context),
                  const SizedBox(height: 16),
                  MelaButton(
                    key: const Key('verify_start'),
                    label: 'Start — takes 30 seconds',
                    icon: Icons.camera_front_rounded,
                    isLoading: state.busy,
                    onPressed: () => bloc.add(const VerifyStarted()),
                  ),
                ],
                if (state.failure != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    state.failure!.message,
                    key: const Key('verify_error'),
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _intro(BuildContext context) {
    return MelaCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Show people you’re real ✓', style: MelaText.h3(context)),
          const SizedBox(height: 8),
          for (final line in const [
            'We show you a pose. Copy it in a selfie.',
            'A person at Rasa checks it matches your profile photos.',
            'Verified profiles get more matches — and it’s free.',
            'Your selfie is deleted as soon as it’s checked.',
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: AppColors.leaf,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      line,
                      style: const TextStyle(color: AppColors.fg, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _capture(BuildContext context, VerifyState state) {
    final bloc = context.read<VerifyBloc>();
    final c = state.challenge!;
    final path = state.photoPath;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MelaCard(
          key: const Key('verify_pose'),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text('Copy this pose', style: MelaText.muted(context, size: 12)),
              const SizedBox(height: 6),
              Text(
                c.label,
                textAlign: TextAlign.center,
                style: MelaText.h2(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (path != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: Image.file(File(path), fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: MelaButton(
                  key: const Key('verify_retake'),
                  label: 'Retake',
                  style: MelaButtonStyle.line,
                  onPressed: state.busy ? null : () => _takeSelfie(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MelaButton(
                  key: const Key('verify_send'),
                  label: 'Send',
                  isLoading: state.busy,
                  onPressed: () => bloc.add(const SelfieSent()),
                ),
              ),
            ],
          ),
        ] else
          MelaButton(
            key: const Key('verify_camera'),
            label: 'Take selfie',
            icon: Icons.camera_alt_rounded,
            onPressed: () => _takeSelfie(context),
          ),
      ],
    );
  }

  Widget _statusCard(
    BuildContext context, {
    required Key key,
    required IconData icon,
    required Color color,
    required String title,
    required String body,
  }) {
    return MelaCard(
      key: key,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: MelaText.h3(context)),
                const SizedBox(height: 4),
                Text(body, style: MelaText.muted(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
