import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';

import 'discover_card.dart';
import 'swipe_deck.dart';

/// The pile of cards and the buttons that float over its lower edge. A button
/// swells as the hand drags the card its way. Without [onChoice] (loading) the
/// buttons are asleep.
class DeckFrame extends StatelessWidget {
  const DeckFrame({
    super.key,
    required this.deck,
    this.lean,
    this.onRewind,
    this.onChoice,
  });

  final Widget deck;

  /// See [SwipeDeck.lean].
  final ValueNotifier<Offset>? lean;
  final VoidCallback? onRewind;
  final ValueChanged<SwipeChoice>? onChoice;

  static const double _likeSize = 80;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.dating;
    final choose = onChoice;
    VoidCallback? pick(SwipeChoice c) =>
        choose == null ? null : () => choose(c);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.xs,
        AppSpace.page,
        // The navigation bar's height, which the shell passes down.
        MediaQuery.paddingOf(context).bottom + AppSpace.sm,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            bottom: _likeSize - DiscoverCard.overlap,
            child: deck,
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _likeSize,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _DeckButton(
                  key: const Key('discover_rewind'),
                  icon: Icons.replay_rounded,
                  tooltip: words.rewind,
                  size: 48,
                  onPressed: onRewind,
                ),
                const SizedBox(width: AppSpace.md),
                _DeckButton(
                  key: const Key('discover_pass'),
                  icon: Icons.close_rounded,
                  tooltip: words.pass,
                  size: 64,
                  lean: lean,
                  pull: (o) => -o.dx,
                  onPressed: pick(SwipeChoice.pass),
                ),
                const SizedBox(width: AppSpace.md),
                _DeckButton(
                  key: const Key('discover_like'),
                  icon: Icons.favorite_rounded,
                  tooltip: words.like,
                  size: _likeSize,
                  hot: true,
                  lean: lean,
                  pull: (o) => o.dx,
                  onPressed: pick(SwipeChoice.like),
                ),
                const SizedBox(width: AppSpace.md),
                _DeckButton(
                  key: const Key('discover_superLike'),
                  icon: Icons.star_rounded,
                  tooltip: words.superLike,
                  size: 56,
                  gold: true,
                  lean: lean,
                  pull: (o) => -o.dy,
                  onPressed: pick(SwipeChoice.superLike),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeckButton extends StatelessWidget {
  const _DeckButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.size,
    required this.onPressed,
    this.hot = false,
    this.gold = false,
    this.lean,
    this.pull,
  });

  final IconData icon;
  final String tooltip;
  final double size;
  final VoidCallback? onPressed;

  /// In fire, for the like.
  final bool hot;

  /// In champagne, for the super like.
  final bool gold;
  final ValueNotifier<Offset>? lean;

  /// How much of the lean is towards this button, 0 to 1.
  final double Function(Offset lean)? pull;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final art = tones.art;
    final Color ink = hot
        ? tones.onPhoto
        : gold
        ? art.wine
        : art.champagne;
    final button = PressScale(
      enabled: onPressed != null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: hot
              ? null
              : gold
              ? art.champagne
              : tones.bar,
          gradient: hot ? art.fire : null,
          border: hot || gold
              ? null
              : Border.all(color: art.pink.withValues(alpha: 0.4)),
          boxShadow: hot ? tones.glow : tones.floating,
        ),
        child: IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          iconSize: size * 0.48,
          style: IconButton.styleFrom(
            fixedSize: Size.square(size),
            foregroundColor: ink,
            disabledForegroundColor: ink.withValues(alpha: 0.5),
          ),
          icon: Icon(icon),
        ),
      ),
    );
    final lean = this.lean;
    final pull = this.pull;
    if (lean == null || pull == null) return button;
    return ValueListenableBuilder(
      valueListenable: lean,
      builder: (_, at, child) => Transform.scale(
        scale: 1 + 0.16 * pull(at).clamp(0.0, 1.0),
        child: child,
      ),
      child: button,
    );
  }
}
