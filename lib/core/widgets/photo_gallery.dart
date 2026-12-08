import 'package:flutter/material.dart';

import '../l10n/app_strings_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/app_tones.dart';
import 'app_network_image.dart';

/// Full-width photos to swipe through, with a "2 / 5" counter. A tap opens
/// them full screen, where they can be pinched to zoom. With no photos it
/// shows the quiet placeholder.
class PhotoGallery extends StatefulWidget {
  const PhotoGallery({
    super.key,
    required this.photos,
    this.placeholderIcon = Icons.image_outlined,
    this.height = 360,
    this.overlay,
  });

  final List<String> photos;
  final IconData placeholderIcon;
  final double height;

  /// Laid over the photos but under the counter, e.g. a `PhotoScrim`.
  final Widget? overlay;

  @override
  State<PhotoGallery> createState() => _PhotoGalleryState();
}

class _PhotoGalleryState extends State<PhotoGallery> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (photos.isEmpty)
            AppNetworkImage(url: null, placeholderIcon: widget.placeholderIcon)
          else
            PageView.builder(
              itemCount: photos.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    fullscreenDialog: true,
                    builder: (_) =>
                        PhotoViewerPage(photos: photos, initialIndex: i),
                  ),
                ),
                child: AppNetworkImage(
                  url: photos[i],
                  placeholderIcon: widget.placeholderIcon,
                ),
              ),
            ),
          if (widget.overlay != null) IgnorePointer(child: widget.overlay),
          if (photos.length > 1)
            Positioned(
              right: AppSpace.lg,
              bottom: AppSpace.lg,
              child: _Counter(index: _index, count: photos.length),
            ),
        ],
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.index, required this.count});

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tones.photoShade.withValues(alpha: 0.62),
        borderRadius: AppRadius.fullAll,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          '${index + 1} / $count',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: tones.onPhoto,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

/// Photos on a dark full screen, swiped through and pinched to zoom.
class PhotoViewerPage extends StatefulWidget {
  const PhotoViewerPage({
    super.key,
    required this.photos,
    this.initialIndex = 0,
  });

  final List<String> photos;
  final int initialIndex;

  @override
  State<PhotoViewerPage> createState() => _PhotoViewerPageState();
}

class _PhotoViewerPageState extends State<PhotoViewerPage> {
  late final _pages = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    return Scaffold(
      backgroundColor: tones.photoShade,
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _pages,
              itemCount: widget.photos.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => InteractiveViewer(
                maxScale: 4,
                child: AppNetworkImage(
                  url: widget.photos[i],
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              top: AppSpace.sm,
              left: AppSpace.sm,
              child: IconButton(
                key: const Key('photoViewer_close'),
                tooltip: context.l10n.common.close,
                color: tones.onPhoto,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            if (widget.photos.length > 1)
              Positioned(
                bottom: AppSpace.lg,
                left: 0,
                right: 0,
                child: Center(
                  child: _Counter(index: _index, count: widget.photos.length),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
