import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../theme/app_tones.dart';
import 'art/heat_pattern.dart';

/// The app's only way to show an image from a URL.
///
/// Built on `cached_network_image`: each image is downloaded once, kept on
/// disk across launches, and decoded at the size it is drawn at, so long
/// product lists stay light on memory while scrolling. Shows a themed
/// placeholder while loading and when the URL is missing or fails. Fills
/// its box unless [width] or [height] is given.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.placeholderIcon = Icons.image_outlined,
    this.width,
    this.height,
    this.placeholder,
    this.alignment = Alignment.center,
  });

  final String? url;
  final BoxFit fit;
  final IconData placeholderIcon;
  final double? width;
  final double? height;

  /// Replaces the icon placeholder, e.g. with a person's initial.
  final Widget? placeholder;

  /// Which part of the photo stays in view when it is cropped.
  final Alignment alignment;

  /// Lets tests and design previews show a bundled photo for every URL.
  @visibleForTesting
  static ImageProvider Function(String url)? debugProvider;

  static const Duration _fadeIn = Duration(milliseconds: 200);
  static const Duration _fadeOut = Duration(milliseconds: 100);

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    final empty =
        placeholder ??
        _Placeholder(icon: placeholderIcon, width: width, height: height);
    if (url == null || url.trim().isEmpty) {
      return empty;
    }

    final debugProvider = AppNetworkImage.debugProvider;
    if (kDebugMode && debugProvider != null) {
      return _Box(
        width: width,
        height: height,
        child: Image(
          image: debugProvider(url),
          fit: fit,
          width: width,
          height: height,
          alignment: alignment,
        ),
      );
    }

    return _Box(
      width: width,
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) => CachedNetworkImage(
          imageUrl: url,
          fit: fit,
          width: width,
          height: height,
          memCacheWidth: _decodeWidth(
            context,
            width ?? constraints.maxWidth,
            height ?? constraints.maxHeight,
          ),
          fadeInDuration: _fadeIn,
          fadeOutDuration: _fadeOut,
          alignment: alignment,
          placeholder: (_, _) => empty,
          errorWidget: (_, _, _) => empty,
        ),
      ),
    );
  }

  /// Pixel width to decode the image at: the box's longest side on this
  /// screen. Decoding at the drawn size instead of the source size keeps
  /// the in-memory cache small. Null (full size) when the box is unbounded.
  static int? _decodeWidth(BuildContext context, double width, double height) {
    final side = [width, height].where((v) => v.isFinite && v > 0);
    if (side.isEmpty) return null;
    final longest = side.reduce((a, b) => a > b ? a : b);
    return (longest * MediaQuery.devicePixelRatioOf(context)).ceil();
  }
}

/// Answers for the photo when a parent such as `IntrinsicHeight` asks how
/// large it wants to be: a `LayoutBuilder` cannot, and fails. A photo fills
/// the box the words beside it make.
class _Box extends SingleChildRenderObjectWidget {
  const _Box({this.width, this.height, required super.child});

  final double? width;
  final double? height;

  @override
  _RenderBox createRenderObject(BuildContext context) =>
      _RenderBox(width ?? 0, height ?? 0);

  @override
  void updateRenderObject(BuildContext context, _RenderBox box) {
    if (box.wide == (width ?? 0) && box.high == (height ?? 0)) return;
    box
      ..wide = width ?? 0
      ..high = height ?? 0
      ..markNeedsLayout();
  }
}

class _RenderBox extends RenderProxyBox {
  _RenderBox(this.wide, this.high);

  double wide;
  double high;

  @override
  double computeMinIntrinsicWidth(double height) => wide;

  @override
  double computeMaxIntrinsicWidth(double height) => wide;

  @override
  double computeMinIntrinsicHeight(double width) => high;

  @override
  double computeMaxIntrinsicHeight(double width) => high;
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.icon, this.width, this.height});

  final IconData icon;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final art = AppTones.of(context).art;

    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [art.wine, art.night],
          ),
        ),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: HeatPattern(
                color: art.pink.withValues(alpha: 0.22),
                focus: Alignment.center,
              ),
            ),
            Center(
              child: Icon(
                icon,
                size: 28,
                color: art.champagne.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
