import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/photo_gallery.dart';
import 'package:rasa/core/widgets/photo_scrim.dart';
import 'package:rasa/features/saved/presentation/widgets/save_button.dart';

import '../../domain/entities/spa.dart';
import '../utils/spa_format.dart';

/// The spa page's photos with its name on them, and back, share and save
/// over them. Scrolled away, it folds into a plain bar with the spa's name ([folded]).
class SpaDetailHeader extends StatelessWidget {
  const SpaDetailHeader({
    super.key,
    required this.spa,
    required this.folded,
    required this.onShare,
  });

  final Spa spa;
  final bool folded;

  /// Null while the spa is loading: only "back" shows.
  final VoidCallback? onShare;

  /// How tall the open header is: half of the first screen when there are
  /// photos, a quiet band when there are none.
  static double heightFor(BuildContext context, Spa spa) {
    final screen = MediaQuery.sizeOf(context);
    return spa.photos.isEmpty
        ? 240
        : math.min(screen.width * 1.12, screen.height * 0.54);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final height = heightFor(context, spa);
    final onShare = this.onShare;
    return SliverAppBar(
      pinned: true,
      automaticallyImplyLeading: false,
      expandedHeight: height - MediaQuery.paddingOf(context).top,
      titleSpacing: AppSpace.md,
      title: Row(
        children: [
          _RoundButton(
            key: const Key('spaDetail_back'),
            icon: Icons.arrow_back_rounded,
            tooltip: context.l10n.common.back,
            onPhoto: !folded,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: folded
                ? Text(
                    spa.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontFamily: AppTheme.displayFontFamily,
                      fontWeight: FontWeight.w800,
                      fontStyle: FontStyle.italic,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          if (onShare != null) ...[
            _RoundButton(
              key: const Key('spaDetail_share'),
              icon: Icons.ios_share_rounded,
              tooltip: context.l10n.spa.share,
              onPhoto: !folded,
              onPressed: onShare,
            ),
            const SizedBox(width: AppSpace.xs),
            SaveButton(place: savedSpa(spa), onPhoto: !folded),
          ],
        ],
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: PhotoGallery(
          photos: spa.photos,
          placeholderIcon: Icons.spa_outlined,
          height: height,
          overlay: _Title(spa: spa, hidden: folded || onShare == null),
        ),
      ),
    );
  }
}

/// The spa's name and where it is, on its photo.
class _Title extends StatelessWidget {
  const _Title({required this.spa, required this.hidden});

  final Spa spa;

  /// While the spa loads, and once the bar has the name.
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        const PhotoScrim(top: true, strength: 0.94),
        if (!hidden)
          Positioned(
            left: AppSpace.page,
            // Clear of the photo counter.
            right: spa.photos.length > 1 ? 84 : AppSpace.page,
            bottom: AppSpace.page,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: 44, height: 2, color: tones.art.champagne),
                const SizedBox(height: AppSpace.sm),
                Text(
                  spa.name,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: text.displaySmall?.copyWith(color: tones.onPhoto),
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  spaPlace(spa),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall?.copyWith(color: tones.art.champagne),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Looks like the [SaveButton] beside it.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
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
