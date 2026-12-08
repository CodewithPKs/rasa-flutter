import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_network_image.dart';
import 'package:rasa/core/widgets/heat_ring.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';
import 'package:rasa/core/widgets/name_plate.dart';
import 'package:rasa/core/widgets/photo_scrim.dart';
import 'package:rasa/core/widgets/section_header.dart';

/// A titled row of people that scrolls sideways: [Portrait]s for likes,
/// [RingPortrait]s for new matches.
class PortraitStrip extends StatelessWidget {
  const PortraitStrip({
    super.key,
    required this.title,
    required this.people,
    this.height = Portrait.height,
  });

  final String title;
  final List<Widget> people;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
            child: Semantics(header: true, child: SectionHeader(title: title)),
          ),
          const SizedBox(height: AppSpace.md),
          SizedBox(
            height: height,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
              itemCount: people.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, i) => people[i],
            ),
          ),
        ],
      ),
    );
  }
}

/// Someone who likes me: a tall photo with the name on it. A super like
/// ([badge]) is framed in fire.
class Portrait extends StatelessWidget {
  const Portrait({
    super.key,
    required this.name,
    required this.onTap,
    this.photo,
    this.badge,
    this.semanticsLabel,
  });

  static const double width = 118;
  static const double height = 158;

  final String name;
  final String? photo;

  /// A small mark on the photo, e.g. a star for a super like.
  final IconData? badge;

  /// Replaces the name for a screen reader.
  final String? semanticsLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    final framed = badge != null;
    return Semantics(
      button: true,
      label: semanticsLabel ?? name,
      excludeSemantics: true,
      onTap: onTap,
      child: PressScale(
        child: Container(
          width: width,
          height: height,
          padding: EdgeInsets.all(framed ? 3 : 0),
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdAll,
            gradient: framed ? tones.art.fire : null,
            boxShadow: framed ? tones.glow : tones.lifted,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              AppRadius.md - (framed ? 3 : 0),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppNetworkImage(
                  url: photo,
                  alignment: const Alignment(0, -0.3),
                  placeholder: NamePlate(
                    name: name,
                    scale: 0.6,
                    alignment: const Alignment(0, -0.4),
                  ),
                ),
                const PhotoScrim(strength: 0.92),
                Positioned(
                  left: 11,
                  right: 8,
                  bottom: 8,
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 20,
                      color: tones.onPhoto,
                    ),
                  ),
                ),
                if (badge != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: tones.art.champagne,
                      ),
                      child: Icon(badge, size: 18, color: tones.art.red),
                    ),
                  ),
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(onTap: onTap),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Someone new to talk to: a round portrait in a ring of heat that closes
/// once, the name under it.
class RingPortrait extends StatelessWidget {
  const RingPortrait({
    super.key,
    required this.name,
    required this.onTap,
    this.photo,
  });

  static const double _size = 84;

  /// Room for the ring and the name in the current text size.
  static double heightFor(BuildContext context) =>
      _size + AppSpace.xs + MediaQuery.textScalerOf(context).scale(22);

  final String name;
  final String? photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    return Semantics(
      button: true,
      label: name,
      excludeSemantics: true,
      onTap: onTap,
      child: PressScale(
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: SizedBox(
            width: _size,
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    HeatRing(
                      value: 1,
                      size: _size,
                      child: AppNetworkImage(
                        url: photo,
                        placeholder: NamePlate(name: name, scale: 0.56),
                      ),
                    ),
                    Positioned(
                      right: -2,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: tones.art.fire,
                        ),
                        child: Icon(
                          Icons.favorite_rounded,
                          size: 14,
                          color: tones.art.champagne,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
