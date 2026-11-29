import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../bloc/profile_upload_bloc.dart';

class ProfileEditPage extends StatelessWidget {
  const ProfileEditPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProfileUploadBloc>(),
      child: const _ProfileEditView(),
    );
  }
}

class _ProfileEditView extends StatefulWidget {
  const _ProfileEditView();
  @override
  State<_ProfileEditView> createState() => _ProfileEditViewState();
}

class _ProfileEditViewState extends State<_ProfileEditView> {
  final _name = TextEditingController();
  final _bio = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _pick(BuildContext context) async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    final ct =
        picked.mimeType ??
        (picked.path.toLowerCase().endsWith('.png')
            ? 'image/png'
            : 'image/jpeg');
    if (context.mounted) {
      context.read<ProfileUploadBloc>().add(
        ProfilePhotoSelected(bytes: bytes, contentType: ct),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        iconTheme: const IconThemeData(color: AppColors.fg),
        title: const Text(
          'Edit profile',
          style: TextStyle(color: AppColors.fg, fontWeight: FontWeight.w700),
        ),
      ),
      body: MelaBackground(
        child: BlocConsumer<ProfileUploadBloc, ProfileUploadState>(
          listenWhen: (a, b) =>
              a.status != b.status && b.status == UploadStatus.failed,
          listener: (context, state) =>
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.failure?.message ?? 'Upload failed'),
                ),
              ),
          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
              children: [
                Center(
                  child: Stack(
                    children: [
                      SizedBox(
                        width: 120,
                        height: 120,
                        child: state.status == UploadStatus.uploading
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.accent,
                                ),
                              )
                            : ClipOval(
                                child: state.photoUrl != null
                                    ? ArtImage(
                                        url: state.photoUrl,
                                        width: 120,
                                        height: 120,
                                      )
                                    : const MelaAvatar(
                                        initial: 'R',
                                        size: 120,
                                        seed: 4,
                                      ),
                              ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: GestureDetector(
                          onTap: () => _pick(context),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.bg, width: 3),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              color: AppColors.accentInk,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    state.status == UploadStatus.success
                        ? 'Photo uploaded ✓'
                        : 'Tap the camera to add a photo',
                    style: MelaText.muted(context, size: 12),
                  ),
                ),
                const SizedBox(height: 24),
                Text('NAME', style: MelaText.muted(context, size: 12)),
                const SizedBox(height: 6),
                _field(_name, 'Your name'),
                const SizedBox(height: 18),
                Text('BIO', style: MelaText.muted(context, size: 12)),
                const SizedBox(height: 6),
                _field(_bio, 'A line about you', lines: 3),
                const SizedBox(height: 28),
                MelaButton(
                  label: 'Save',
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile saved')),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String hint, {int lines = 1}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0x12FFFFFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: TextField(
        controller: c,
        maxLines: lines,
        style: const TextStyle(color: AppColors.fg),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.muted),
        ),
      ),
    );
  }
}
