import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';

import '../../domain/entities/dating_entities.dart';
import 'discover_card.dart';
import 'heart_burst.dart';
import 'swipe_stamp.dart';

/// A decision on a card, with the name the API gives it.
enum SwipeChoice {
  pass('pass'),
  like('like'),
  superLike('super_like');

  const SwipeChoice(this.api);
  final String api;
}

/// The top two people of Discover. Drag right to like, left to pass, up to
/// super like; tap the sides for more photos and the name for the profile.
/// The buttons under the deck call [SwipeDeckState.decide], so a tap and a
/// drag look and feel the same.
class SwipeDeck extends StatefulWidget {
  const SwipeDeck({
    super.key,
    required this.current,
    required this.next,
    required this.round,
    required this.onDecided,
    required this.onOpen,
    required this.onMenu,
    this.lean,
  });

  final DiscoverProfile current;
  final DiscoverProfile? next;

  /// Changes when a decision was refused, which brings the card back.
  final int round;
  final ValueChanged<SwipeChoice> onDecided;
  final VoidCallback onOpen;
  final VoidCallback onMenu;

  /// Told how far the top card is towards each decision, so the buttons can
  /// answer the hand: x to 1 is a like, to -1 a pass, y to -1 a super like.
  final ValueNotifier<Offset>? lean;

  @override
  State<SwipeDeck> createState() => SwipeDeckState();
}

class SwipeDeckState extends State<SwipeDeck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  Offset _drag = Offset.zero;
  Offset _from = Offset.zero;
  Offset _to = Offset.zero;
  Size _size = const Size(360, 560);
  SwipeChoice? _armed;

  /// From the moment a card leaves until the next one is on top.
  bool _leaving = false;
  int _photo = 0;
  int _bursts = 0;

  double get _threshold => _size.width * 0.28;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController.unbounded(vsync: this)..addListener(_follow);
  }

  @override
  void didUpdateWidget(SwipeDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    final changed = oldWidget.current.userId != widget.current.userId;
    if (changed || oldWidget.round != widget.round) {
      _anim.stop();
      _drag = Offset.zero;
      _leaving = false;
      _armed = null;
      if (changed) _photo = 0;
      // Not during this build: the buttons listen.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _tellLean();
      });
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _follow() {
    setState(() => _drag = Offset.lerp(_from, _to, _anim.value)!);
    _tellLean();
  }

  void _tellLean() {
    final upwards = _drag.dy.abs() > _drag.dx.abs();
    double part(double d) => (d / _threshold).clamp(-1.0, 1.0);
    widget.lean?.value = upwards
        ? Offset(0, part(_drag.dy))
        : Offset(part(_drag.dx), 0);
  }

  SwipeChoice? _choiceFor(Offset drag, [Offset velocity = Offset.zero]) {
    if (drag.dy.abs() > drag.dx.abs()) {
      return drag.dy < -_threshold || velocity.dy < -1000
          ? SwipeChoice.superLike
          : null;
    }
    if (drag.dx > _threshold || velocity.dx > 900) return SwipeChoice.like;
    if (drag.dx < -_threshold || velocity.dx < -900) return SwipeChoice.pass;
    return null;
  }

  void _onUpdate(DragUpdateDetails d) {
    if (_leaving) return;
    _anim.stop();
    setState(() => _drag += d.delta);
    _tellLean();
    final armed = _choiceFor(_drag);
    if (armed != _armed && armed != null) HapticFeedback.selectionClick();
    _armed = armed;
  }

  void _onEnd(DragEndDetails d) {
    if (_leaving) return;
    final velocity = d.velocity.pixelsPerSecond;
    final choice = _choiceFor(_drag, velocity);
    if (choice != null) {
      decide(choice, velocity);
      return;
    }
    _goHome();
  }

  void _goHome() {
    if (_leaving) return;
    _armed = null;
    _from = _drag;
    _to = Offset.zero;
    _anim
      ..value = 0
      ..animateWith(
        SpringSimulation(
          const SpringDescription(mass: 1, stiffness: 380, damping: 36),
          0,
          1,
          0,
        ),
      );
  }

  /// Sends the top card away and reports [choice] once it has left.
  Future<void> decide(
    SwipeChoice choice, [
    Offset velocity = Offset.zero,
  ]) async {
    if (_leaving) return;
    _leaving = true;
    final userId = widget.current.userId;
    HapticFeedback.lightImpact();
    if (choice != SwipeChoice.pass) setState(() => _bursts++);
    _from = _drag;
    _to = switch (choice) {
      SwipeChoice.like => Offset(_size.width * 1.6, _drag.dy),
      SwipeChoice.pass => Offset(-_size.width * 1.6, _drag.dy),
      SwipeChoice.superLike => Offset(_drag.dx, -_size.height * 1.5),
    };
    _anim.value = 0;
    final ms = (320 - velocity.distance / 14).clamp(180, 320).toInt();
    await _anim.animateTo(
      1,
      duration: AppMotion.of(context, Duration(milliseconds: ms)),
      curve: AppMotion.curve,
    );
    // Gone, or replaced (blocked, reloaded) while it was leaving.
    if (!mounted || !_leaving || widget.current.userId != userId) return;
    widget.onDecided(choice);
  }

  void _onTap(TapUpDetails d) {
    final photos = widget.current.photos.length;
    if (photos < 2 || d.localPosition.dy > _size.height * 0.62) {
      widget.onOpen();
      return;
    }
    final step = d.localPosition.dx < _size.width * 0.35 ? -1 : 1;
    final to = (_photo + step).clamp(0, photos - 1);
    if (to == _photo) return;
    HapticFeedback.selectionClick();
    setState(() => _photo = to);
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.dating;
    final next = widget.next;
    return LayoutBuilder(
      builder: (context, box) {
        _size = box.biggest;
        final progress = (_drag.distance / _threshold).clamp(0.0, 1.0);
        final upwards = _drag.dy.abs() > _drag.dx.abs();
        return Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            const _CardBack(),
            if (next != null)
              IgnorePointer(
                child: ExcludeSemantics(
                  child: Transform.rotate(
                    angle: 0.07 * (1 - progress),
                    child: Transform.scale(
                      key: const Key('discover_nextCard'),
                      scale: 0.95 + 0.05 * progress,
                      child: DecoratedBox(
                        position: DecorationPosition.foreground,
                        decoration: BoxDecoration(
                          borderRadius: AppRadius.lgAll,
                          color: AppTones.of(
                            context,
                          ).photoShade.withValues(alpha: 0.45 * (1 - progress)),
                        ),
                        child: DiscoverCard(
                          key: ValueKey('next_${next.userId}'),
                          profile: next,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Semantics(
              customSemanticsActions: {
                CustomSemanticsAction(label: words.like): () =>
                    decide(SwipeChoice.like),
                CustomSemanticsAction(label: words.pass): () =>
                    decide(SwipeChoice.pass),
              },
              child: GestureDetector(
                key: const Key('discover_topCard'),
                onPanUpdate: _onUpdate,
                onPanEnd: _onEnd,
                onPanCancel: _goHome,
                onTapUp: _onTap,
                child: Transform.translate(
                  offset: _drag,
                  child: Transform.rotate(
                    angle: _drag.dx / max(_size.width, 1) * 0.16,
                    alignment: Alignment.bottomCenter,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        DiscoverCard(
                          key: ValueKey('top_${widget.current.userId}'),
                          profile: widget.current,
                          photo: _photo,
                          onOpen: widget.onOpen,
                          onMenu: widget.onMenu,
                        ),
                        SwipeStamp(
                          icon: Icons.favorite_rounded,
                          label: words.like,
                          strength: upwards ? 0 : _drag.dx / _threshold,
                          alignment: const Alignment(-1, -0.6),
                          angle: -0.24,
                        ),
                        SwipeStamp(
                          icon: Icons.close_rounded,
                          label: words.pass,
                          strength: upwards ? 0 : -_drag.dx / _threshold,
                          alignment: const Alignment(1, -0.6),
                          angle: 0.24,
                          hot: false,
                        ),
                        SwipeStamp(
                          icon: Icons.star_rounded,
                          label: words.superLike,
                          strength: upwards ? -_drag.dy / _threshold : 0,
                          alignment: const Alignment(0, 0.1),
                          angle: -0.1,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            HeartBurst(round: _bursts),
          ],
        );
      },
    );
  }
}

/// The bottom of the pile: the back of a card, a little askew.
class _CardBack extends StatelessWidget {
  const _CardBack();

  @override
  Widget build(BuildContext context) {
    final art = AppTones.of(context).art;
    return IgnorePointer(
      child: Transform.rotate(
        angle: -0.06,
        child: Transform.scale(
          scale: 0.95,
          child: ClipRRect(
            borderRadius: AppRadius.lgAll,
            child: ColoredBox(
              color: art.wine,
              child: HeatPattern(color: art.pink.withValues(alpha: 0.5)),
            ),
          ),
        ),
      ),
    );
  }
}
