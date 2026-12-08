import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/heat_ring.dart';

/// The wine top of the code step. The ring around the lock closes digit by
/// digit, and the lock opens on the last one.
class CodeHeader extends StatelessWidget {
  const CodeHeader({
    super.key,
    required this.title,
    required this.caption,
    required this.typed,
    required this.length,
    required this.onBack,
  });

  final String title;
  final String caption;

  /// Digits typed so far, of [length].
  final int typed;
  final int length;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final art = tones.art;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.lg),
        ),
        child: ColoredBox(
          color: art.wine,
          child: Stack(
            children: [
              Positioned.fill(
                child: HeatPattern(
                  color: art.pink.withValues(alpha: 0.34),
                  focus: const Alignment(0.72, 0.3),
                  lips: 90,
                ),
              ),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.lg,
                    AppSpace.sm,
                    AppSpace.page,
                    AppSpace.page,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        key: const Key('login_backButton'),
                        tooltip: context.l10n.common.back,
                        style: IconButton.styleFrom(
                          minimumSize: const Size.square(48),
                          foregroundColor: tones.onPhoto,
                          backgroundColor: tones.onPhoto.withValues(
                            alpha: 0.14,
                          ),
                        ),
                        icon: const Icon(Icons.arrow_back_rounded),
                        onPressed: onBack,
                      ),
                      const SizedBox(height: AppSpace.md),
                      Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(left: AppSpace.xs),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: text.headlineLarge?.copyWith(
                                      color: art.champagne,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpace.sm),
                                  Text(
                                    caption,
                                    style: text.bodyMedium?.copyWith(
                                      color: tones.onPhoto,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpace.lg),
                          ExcludeSemantics(
                            child: HeatRing(
                              value: typed / length,
                              size: 88,
                              stroke: 5,
                              child: ColoredBox(
                                color: art.night,
                                child: Icon(
                                  typed >= length
                                      ? Icons.lock_open_rounded
                                      : Icons.lock_rounded,
                                  size: 32,
                                  color: art.champagne,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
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
