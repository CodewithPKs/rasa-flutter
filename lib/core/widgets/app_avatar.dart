import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_network_image.dart';

/// A round portrait, or the person's initial when there is no photo.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.name,
    this.url,
    this.size = 48,
    this.ring = false,
  });

  final String name;
  final String? url;
  final double size;

  /// A thin accent ring, for someone new or unread.
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final trimmed = name.trim();
    final initial = trimmed.isEmpty
        ? '·'
        : trimmed.characters.first.toUpperCase();
    final letter = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Text(
          initial,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontFamily: AppTheme.displayFontFamily,
            fontSize: size * 0.42,
            fontWeight: FontWeight.w800,
            fontStyle: FontStyle.italic,
            height: 1,
            color: colors.onSurface,
          ),
        ),
      ),
    );
    final hasPhoto = url != null && url!.trim().isNotEmpty;
    final face = ClipOval(
      child: SizedBox.square(
        dimension: ring ? size - 6 : size,
        child: hasPhoto
            ? AppNetworkImage(url: url, placeholder: letter)
            : letter,
      ),
    );
    if (!ring) return face;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colors.primary, width: 1.5),
      ),
      child: face,
    );
  }
}
