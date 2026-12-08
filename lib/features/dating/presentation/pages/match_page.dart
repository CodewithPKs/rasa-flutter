import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/photo_scrim.dart';
import 'package:rasa/core/widgets/secure_screen.dart';

import '../../domain/entities/dating_entities.dart';
import '../widgets/heart_burst.dart';
import '../widgets/match_heart.dart';
import 'chat_page.dart';

/// Two people like each other. Their portrait beats in a heart while heat
/// spreads from it to the edges of the screen, then the words land.
class DatingMatchPage extends StatefulWidget {
  const DatingMatchPage({
    super.key,
    required this.profile,
    this.conversationId,
  });
  final DiscoverProfile profile;
  final String? conversationId;

  @override
  State<DatingMatchPage> createState() => _DatingMatchPageState();
}

class _DatingMatchPageState extends State<DatingMatchPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _play;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _play = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    HapticFeedback.mediumImpact();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    MediaQuery.disableAnimationsOf(context) ? _play.value = 1 : _play.forward();
  }

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  void _openChat() {
    final conversationId = widget.conversationId;
    if (conversationId == null) {
      Navigator.of(context).maybePop();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => DatingChatPage(
          conversationId: conversationId,
          title: widget.profile.name,
          otherUserId: widget.profile.userId,
          photo: widget.profile.firstPhoto,
        ),
      ),
    );
  }

  Animation<double> _part(double from, double to, Curve curve) =>
      _play.drive(CurveTween(curve: Interval(from, to, curve: curve)));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final words = context.l10n.dating;
    final tones = AppTones.of(context);
    final ink = tones.onPhoto;

    return SecureScreen(
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: tones.art.night,
          body: Stack(
            fit: StackFit.expand,
            children: [
              MatchHeart(
                name: widget.profile.name,
                photo: widget.profile.firstPhoto,
                play: _play,
              ),
              const PhotoScrim(strength: 1),
              SafeArea(
                minimum: const EdgeInsets.only(bottom: AppSpace.lg),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.page,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Landing(
                        play: _part(0.3, 0.5, Curves.easeInCubic),
                        child: Semantics(
                          header: true,
                          // One line, always: it shrinks before it wraps.
                          child: FittedBox(
                            child: Text(
                              words.matchTitle,
                              maxLines: 1,
                              style: theme.textTheme.displayLarge?.copyWith(
                                fontSize: 72,
                                height: 1.2,
                                color: ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                      FadeTransition(
                        opacity: _part(0.5, 0.7, Curves.easeOut),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              words.matchBody(widget.profile.name),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: tones.art.champagne,
                              ),
                            ),
                            const SizedBox(height: AppSpace.lg),
                            PrimaryButton(
                              key: const Key('match_sayHello'),
                              label: words.sayHello,
                              leadingIcon: Icons.favorite_rounded,
                              height: 58,
                              onPressed: _openChat,
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).maybePop(),
                              style: TextButton.styleFrom(foregroundColor: ink),
                              child: Text(words.keepLooking),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IgnorePointer(
                child: CustomPaint(
                  painter: HeartBurstPainter(
                    _part(0.42, 1, Curves.linear),
                    tones.art,
                    from: const Alignment(0, 0.3),
                    count: 30,
                    seed: 7,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Words that come down large and stop where they belong.
class _Landing extends StatelessWidget {
  const _Landing({required this.play, required this.child});

  final Animation<double> play;
  final Widget child;

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: play,
    child: ScaleTransition(
      scale: play.drive(Tween(begin: 1.9, end: 1.0)),
      child: child,
    ),
  );
}
