import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/photo_gallery.dart';
import 'package:rasa/core/widgets/photo_scrim.dart';
import 'package:rasa/features/saved/domain/entities/saved_place.dart';
import 'package:rasa/features/saved/presentation/widgets/save_button.dart';

/// The top of an event's or a home's page: photos edge to edge with back,
/// share and save over them, folding into a plain bar with the [title] as
/// the page scrolls. The first sliver of a `CustomScrollView`.
class PlacePhotoHeader extends StatelessWidget {
  const PlacePhotoHeader({
    super.key,
    required this.title,
    required this.photos,
    required this.height,
    this.place,
    this.shareTooltip,
    this.onShare,
    this.placeholder,
    this.placeholderIcon = Icons.image_outlined,
  });

  final String title;
  final List<String> photos;

  /// How tall the photos are, status bar included.
  final double height;

  /// What the heart saves; null (still loading) shows no heart.
  final SavedPlace? place;
  final String? shareTooltip;

  /// Null shows no share button.
  final VoidCallback? onShare;

  /// Shown instead of the quiet placeholder when there are no [photos].
  final Widget? placeholder;
  final IconData placeholderIcon;

  @override
  Widget build(BuildContext context) => SliverPersistentHeader(
    pinned: true,
    delegate: _HeaderDelegate(
      header: this,
      top: MediaQuery.paddingOf(context).top,
    ),
  );
}

class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  const _HeaderDelegate({required this.header, required this.top});

  final PlacePhotoHeader header;
  final double top;

  @override
  double get minExtent => top + kToolbarHeight + AppSpace.xs;

  @override
  double get maxExtent =>
      header.height > minExtent ? header.height : minExtent + 1;

  @override
  bool shouldRebuild(_HeaderDelegate old) =>
      old.header != header || old.top != top;

  @override
  Widget build(BuildContext context, double shrink, bool overlaps) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final folded = (shrink / (maxExtent - minExtent)).clamp(0.0, 1.0);
    // The bar fades in over the last stretch, so the photo stays clear.
    final bar = ((folded - 0.7) / 0.3).clamp(0.0, 1.0);
    final hasPhotos = header.photos.isNotEmpty;
    final onPhoto = hasPhotos && bar < 0.5;
    final place = header.place;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: onPhoto
          ? SystemUiOverlayStyle.light
          : theme.appBarTheme.systemOverlayStyle ?? SystemUiOverlayStyle.light,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              top: -shrink * 0.4,
              left: 0,
              right: 0,
              height: maxExtent,
              child: !hasPhotos && header.placeholder != null
                  ? header.placeholder!
                  : PhotoGallery(
                      photos: header.photos,
                      height: maxExtent,
                      placeholderIcon: header.placeholderIcon,
                      overlay: hasPhotos
                          ? const PhotoScrim(top: true, strength: 0.24)
                          : null,
                    ),
            ),
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface.withValues(alpha: bar),
                  border: Border(
                    bottom: BorderSide(
                      color: colors.outlineVariant.withValues(alpha: bar),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: top,
              left: AppSpace.md,
              right: AppSpace.md,
              height: minExtent - top,
              child: Row(
                children: [
                  _HeaderButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: context.l10n.common.back,
                    onPhoto: onPhoto,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: ExcludeSemantics(
                      child: Opacity(
                        opacity: bar,
                        child: Text(
                          header.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontFamily: AppTheme.displayFontFamily,
                            fontWeight: FontWeight.w800,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  if (header.onShare != null)
                    _HeaderButton(
                      key: const Key('place_share'),
                      icon: Icons.ios_share_rounded,
                      tooltip: header.shareTooltip ?? '',
                      onPhoto: onPhoto,
                      onPressed: header.onShare!,
                    ),
                  if (place != null) SaveButton(place: place, onPhoto: onPhoto),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Matches `SaveButton`, which sits beside it.
class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPhoto,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool onPhoto;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tones = AppTones.of(context);
    return IconButton(
      tooltip: tooltip,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(44),
        backgroundColor: onPhoto
            ? tones.photoShade.withValues(alpha: 0.5)
            : colors.onSurface.withValues(alpha: 0.08),
        foregroundColor: onPhoto ? tones.onPhoto : colors.onSurface,
      ),
      icon: Icon(icon, size: 22),
      onPressed: onPressed,
    );
  }
}
