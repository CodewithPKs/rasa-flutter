import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_network_image.dart';
import 'package:rasa/core/widgets/progress_indecator.dart';

import '../bloc/listing_editor_bloc.dart';
import 'editor_parts.dart';

/// The listing's photos: the first one wide, as guests see it, then the rest.
class EditorPhotos extends StatelessWidget {
  const EditorPhotos({
    super.key,
    required this.photos,
    required this.uploading,
  });

  final List<String> photos;

  /// How many are still on their way.
  final int uploading;

  Future<void> _add(BuildContext context) async {
    final bloc = context.read<ListingEditorBloc>();
    final files = await ImagePicker().pickMultiImage(
      maxWidth: 1600,
      imageQuality: 82,
    );
    for (final f in files) {
      final bytes = await f.readAsBytes();
      final lower = f.path.toLowerCase();
      final type = lower.endsWith('.png')
          ? 'image/png'
          : lower.endsWith('.webp')
          ? 'image/webp'
          : 'image/jpeg';
      if (bloc.isClosed) return;
      bloc.add(PhotoPicked(bytes, type));
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    return EditorSection(
      icon: Icons.photo_library_rounded,
      title: words.photosTitle,
      hint: words.photosHint,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            const gap = AppSpace.sm;
            // Floored, so three always fit on a line.
            final third = ((box.maxWidth - gap * 2) / 3).floorToDouble();
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final (i, url) in photos.indexed)
                  _Photo(
                    url: url,
                    width: i == 0 ? box.maxWidth : third,
                    height: i == 0 ? box.maxWidth * 2 / 3 : third,
                  ),
                for (var i = 0; i < uploading; i++)
                  SizedBox.square(
                    dimension: third,
                    child: const Center(child: ProgressIndecator()),
                  ),
                if (photos.length + uploading < kMaxStayPhotos)
                  _AddTile(
                    width: photos.isEmpty && uploading == 0
                        ? box.maxWidth
                        : third,
                    height: third,
                    onTap: () => _add(context),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.url, required this.width, required this.height});

  final String url;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    return Stack(
      children: [
        ClipRRect(
          borderRadius: AppRadius.mdAll,
          child: AppNetworkImage(url: url, width: width, height: height),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: IconButton(
            tooltip: context.l10n.stays.removePhoto,
            style: IconButton.styleFrom(
              fixedSize: const Size.square(32),
              minimumSize: const Size.square(32),
              padding: EdgeInsets.zero,
              backgroundColor: tones.photoShade.withValues(alpha: 0.6),
              foregroundColor: tones.onPhoto,
            ),
            icon: const Icon(Icons.close_rounded, size: 18),
            onPressed: () =>
                context.read<ListingEditorBloc>().add(PhotoRemoved(url)),
          ),
        ),
      ],
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({
    required this.width,
    required this.height,
    required this.onTap,
  });

  final double width;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: context.l10n.stays.addPhotos,
      child: SizedBox(
        width: width,
        height: height,
        child: Material(
          color: colors.primaryContainer,
          borderRadius: AppRadius.mdAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const Key('editor_addPhotos'),
            onTap: onTap,
            child: const Center(
              child: FireTile(icon: Icons.add_a_photo_rounded, size: 44),
            ),
          ),
        ),
      ),
    );
  }
}
