import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_tones.dart';
import 'app_network_image.dart';
import 'motion/press_scale.dart';
import 'photo_scrim.dart';

/// A photo that is the whole card, with its words on it: a spa, a home, an
/// event, a person. Fills the box it is given.
class PhotoCard extends StatelessWidget {
  const PhotoCard({
    super.key,
    required this.url,
    required this.title,
    this.asset,
    this.caption,
    this.footer,
    this.topLeft,
    this.topRight,
    this.placeholderIcon = Icons.image_outlined,
    this.placeholder,
    this.large = false,
    this.shift = 0,
    this.onTap,
    this.tapKey,
  });

  final String? url;
  final String title;

  /// A bundled photo (`AppAssets`) for when there is no [url].
  final String? asset;

  /// One quiet line under the title.
  final String? caption;

  /// Under the caption: a price, a few facts. Text on it uses `onPhoto`.
  final Widget? footer;

  /// A tag, e.g. a rating.
  final Widget? topLeft;

  /// A button, e.g. the heart. It stays tappable above the card.
  final Widget? topRight;

  final IconData placeholderIcon;

  /// Shown instead of the icon when there is no photo.
  final Widget? placeholder;

  /// A poster: a larger title on up to three lines.
  final bool large;

  /// Slides the photo inside its frame, -1 to 1 (see `PosterDeck`).
  final double shift;
  final VoidCallback? onTap;
  final Key? tapKey;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final ink = tones.onPhoto;
    final caption = this.caption;
    final frame = Alignment(shift.clamp(-1, 1), -0.2);
    final inset = large ? AppSpace.page : 14.0;
    return PressScale(
      enabled: onTap != null,
      child: Semantics(
        button: onTap != null,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: large ? AppRadius.lgAll : AppRadius.mdAll,
            boxShadow: tones.lifted,
          ),
          child: ClipRRect(
            borderRadius: large ? AppRadius.lgAll : AppRadius.mdAll,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppNetworkImage(
                  url: url,
                  alignment: frame,
                  placeholderIcon: placeholderIcon,
                  placeholder: asset == null
                      ? placeholder
                      : Image.asset(
                          asset!,
                          fit: BoxFit.cover,
                          alignment: frame,
                          excludeFromSemantics: true,
                        ),
                ),
                PhotoScrim(top: topLeft != null, strength: 0.92),
                Positioned(
                  left: inset,
                  right: inset,
                  bottom: inset,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: large ? 3 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: (large ? text.headlineLarge : text.headlineSmall)
                            ?.copyWith(
                              color: ink,
                              fontSize: large ? null : 19,
                              height: 1.15,
                            ),
                      ),
                      if (caption != null && caption.isNotEmpty) ...[
                        const SizedBox(height: AppSpace.xs),
                        Text(
                          caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(
                            color: ink.withValues(alpha: 0.86),
                          ),
                        ),
                      ],
                      if (footer != null) ...[
                        const SizedBox(height: AppSpace.sm),
                        footer!,
                      ],
                    ],
                  ),
                ),
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(key: tapKey, onTap: onTap),
                ),
                if (topLeft != null)
                  Positioned(
                    left: inset - 2,
                    top: inset - 2,
                    child: IgnorePointer(child: topLeft),
                  ),
                if (topRight != null)
                  Positioned(
                    right: AppSpace.sm,
                    top: AppSpace.sm,
                    child: topRight!,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A small solid tag on a photo: a rating, a price, a date.
class PhotoTag extends StatelessWidget {
  const PhotoTag({super.key, required this.label, this.icon, this.hot = false});

  final String label;
  final IconData? icon;

  /// In the fire gradient instead of champagne.
  final bool hot;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final art = tones.art;
    final ink = hot ? tones.onPhoto : art.night;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: hot ? null : art.champagne,
        gradient: hot ? art.fire : null,
        borderRadius: AppRadius.fullAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: ink),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
