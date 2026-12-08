import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';

import '../bloc/profile_builder_bloc.dart';
import 'builder_step.dart';
import 'photo_grid.dart';

/// Step 2: your pictures.
class PhotosStep extends StatelessWidget {
  const PhotosStep({super.key});

  Future<void> _pick(BuildContext context) async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1440,
    );
    if (x == null || !context.mounted) return;
    final bytes = await x.readAsBytes();
    final ct =
        x.mimeType ??
        (x.path.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg');
    if (context.mounted) {
      context.read<ProfileBuilderBloc>().add(
        BuilderPhotoAdded(bytes: bytes, contentType: ct),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ProfileBuilderBloc>().state;
    final words = context.l10n.profile;
    return BuilderStep(
      title: words.photosTitle,
      hint: words.photosHint,
      children: [
        PhotoGrid(
          photos: s.draft.photos,
          uploading: s.uploading,
          onAdd: () => _pick(context),
          onRemove: (i) =>
              context.read<ProfileBuilderBloc>().add(BuilderPhotoRemoved(i)),
        ),
      ],
    );
  }
}
