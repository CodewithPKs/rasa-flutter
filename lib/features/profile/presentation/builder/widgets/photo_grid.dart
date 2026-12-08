import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_network_image.dart';
import 'package:rasa/core/widgets/photo_card.dart';

import '../../../domain/entities/my_profile.dart';
import 'add_photo_tile.dart';

/// The six photo places: the main photo large, the rest around it. The next
/// free place adds a photo.
class PhotoGrid extends StatelessWidget {
  const PhotoGrid({
    super.key,
    required this.photos,
    required this.uploading,
    required this.onAdd,
    required this.onRemove,
  });

  final List<String> photos;
  final bool uploading;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  static const double _gap = AppSpace.sm;

  Widget _place(int i) {
    if (i < photos.length) {
      return _PhotoTile(
        url: photos[i],
        primary: i == 0,
        onRemove: () => onRemove(i),
      );
    }
    if (i == photos.length) {
      return AddPhotoTile(
        large: i == 0,
        loading: uploading,
        onTap: uploading ? null : onAdd,
      );
    }
    return WaitingPhotoTile(number: i + 1);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final w = (box.maxWidth - 2 * _gap) / 3;
        final h = w * 1.25;
        Widget small(int i) => SizedBox(width: w, height: h, child: _place(i));
        return Column(
          children: [
            Row(
              children: [
                SizedBox(
                  width: 2 * w + _gap,
                  height: 2 * h + _gap,
                  child: _place(0),
                ),
                const SizedBox(width: _gap),
                Column(
                  children: [
                    small(1),
                    const SizedBox(height: _gap),
                    small(2),
                  ],
                ),
              ],
            ),
            const SizedBox(height: _gap),
            Row(
              children: [
                for (var i = 3; i < MyProfile.maxPhotos; i++) ...[
                  if (i > 3) const SizedBox(width: _gap),
                  small(i),
                ],
              ],
            ),
          ],
        );
      },
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.url,
    required this.primary,
    required this.onRemove,
  });
  final String url;
  final bool primary;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final photo = ClipRRect(
      borderRadius: AppRadius.mdAll,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppNetworkImage(
            url: url,
            placeholderIcon: Icons.person_outline_rounded,
          ),
          if (primary)
            Positioned(
              left: AppSpace.sm,
              bottom: AppSpace.sm,
              child: PhotoTag(
                label: context.l10n.profile.mainPhoto,
                icon: Icons.star_rounded,
                hot: true,
              ),
            ),
          Positioned(
            right: 0,
            top: 0,
            child: IconButton(
              tooltip: context.l10n.profile.removePrompt,
              onPressed: onRemove,
              icon: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tones.photoShade.withValues(alpha: 0.62),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: tones.onPhoto,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    if (!primary) return photo;
    // The main photo sits in a frame of fire.
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: tones.art.fire,
        borderRadius: BorderRadius.circular(AppRadius.md + 3),
        boxShadow: tones.glow,
      ),
      child: Padding(padding: const EdgeInsets.all(3), child: photo),
    );
  }
}
