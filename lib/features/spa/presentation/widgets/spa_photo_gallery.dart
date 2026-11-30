import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';

/// The spa page header: every photo, swipeable, with page dots. With no
/// photos it falls back to the placeholder art.
class SpaPhotoGallery extends StatefulWidget {
  const SpaPhotoGallery({super.key, required this.photos, this.height = 250});

  final List<String> photos;
  final double height;

  @override
  State<SpaPhotoGallery> createState() => _SpaPhotoGalleryState();
}

class _SpaPhotoGalleryState extends State<SpaPhotoGallery> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    if (photos.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: const ArtImage(icon: Icons.spa_rounded, overlay: true),
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: widget.height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            key: const Key('spaGallery_pages'),
            itemCount: photos.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => ArtImage(
              url: photos[i],
              seed: i,
              icon: Icons.spa_rounded,
              overlay: true,
            ),
          ),
          if (photos.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < photos.length; i++)
                    AnimatedContainer(
                      key: Key('spaGallery_dot_$i'),
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _page ? 18 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: i == _page
                            ? scheme.primary
                            : scheme.onSurface.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
