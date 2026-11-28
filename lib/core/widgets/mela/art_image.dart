import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// A photo stand-in matching the prototype's `.art`: shows a network image when
/// a URL is given, else a festive duotone gradient (picked by [seed]) with an
/// optional icon — so cards always look intentional even without a photo.
class ArtImage extends StatelessWidget {
  const ArtImage({
    super.key,
    this.url,
    this.seed = 0,
    this.icon,
    this.height,
    this.width,
    this.radius = 0,
    this.fit = BoxFit.cover,
    this.overlay = false,
  });

  final String? url;
  final int seed;
  final IconData? icon;
  final double? height;
  final double? width;
  final double radius;
  final BoxFit fit;

  /// Darken the bottom for text legibility (hero headers).
  final bool overlay;

  static const List<List<Color>> _duos = [
    [Color(0xFFC2185B), Color(0xFF4A0D2B)],
    [Color(0xFFFF6A6A), Color(0xFF7B1E3C)],
    [Color(0xFFE2703A), Color(0xFF5B1A2E)],
    [Color(0xFF7B3FC4), Color(0xFF2A0E3F)],
    [Color(0xFFB5179E), Color(0xFF3A0A3A)],
  ];

  @override
  Widget build(BuildContext context) {
    final duo = _duos[seed.abs() % _duos.length];
    final hasUrl = url != null && url!.trim().isNotEmpty;

    Widget content = hasUrl
        ? CachedNetworkImage(
            imageUrl: url!,
            fit: fit,
            width: width,
            height: height,
            placeholder: (_, _) => _gradient(duo),
            errorWidget: (_, _, _) => _gradient(duo, showIcon: true),
          )
        : _gradient(duo, showIcon: true);

    if (overlay) {
      content = Stack(
        fit: StackFit.expand,
        children: [
          content,
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x5924082F),
                  Color(0x0024082F),
                  Color(0x9924082F),
                ],
                stops: [0.0, 0.4, 1.0],
              ),
            ),
          ),
        ],
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(width: width, height: height, child: content),
    );
  }

  Widget _gradient(List<Color> duo, {bool showIcon = false}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: duo,
        ),
      ),
      child: (showIcon && icon != null)
          ? Center(child: Icon(icon, size: 36, color: const Color(0x66FFFFFF)))
          : const SizedBox.expand(),
    );
  }
}

/// A circular avatar stand-in with an initial (prototype `.av`).
class MelaAvatar extends StatelessWidget {
  const MelaAvatar({
    super.key,
    this.url,
    required this.initial,
    this.size = 46,
    this.seed = 0,
  });
  final String? url;
  final String initial;
  final double size;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final hasUrl = url != null && url!.trim().isNotEmpty;
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(shape: BoxShape.circle),
      child: hasUrl
          ? CachedNetworkImage(
              imageUrl: url!,
              fit: BoxFit.cover,
              errorWidget: (_, _, _) => _fallback(),
            )
          : _fallback(),
    );
  }

  Widget _fallback() {
    final duo = ArtImage._duos[seed.abs() % ArtImage._duos.length];
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: duo,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          initial.isEmpty ? '?' : initial[0].toUpperCase(),
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: size * 0.4,
          ),
        ),
      ),
    );
  }
}
