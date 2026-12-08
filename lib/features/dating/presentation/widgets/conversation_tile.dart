import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_network_image.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';
import 'package:rasa/core/widgets/name_plate.dart';

/// One conversation in Messages: a tall portrait, who, the last message. A
/// chat with something unread is lit: wine, waves and a count in fire.
class ConversationTile extends StatelessWidget {
  const ConversationTile({
    super.key,
    required this.name,
    required this.lastText,
    required this.onTap,
    this.photo,
    this.unread = 0,
  });

  final String name;
  final String? photo;

  /// Empty when nobody has written yet.
  final String lastText;
  final int unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    final art = tones.art;
    final isNew = unread > 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        0,
        AppSpace.page,
        AppSpace.sm,
      ),
      child: PressScale(
        child: Semantics(
          button: true,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: AppRadius.mdAll,
              boxShadow: tones.lifted,
            ),
            child: Material(
              color: isNew ? art.wine : colors.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.mdAll,
                side: isNew
                    ? BorderSide.none
                    : BorderSide(color: colors.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Stack(
                  children: [
                    if (isNew)
                      Positioned.fill(
                        child: HeatPattern(
                          color: art.pink.withValues(alpha: 0.42),
                          focus: const Alignment(0.86, 0),
                          gap: 16,
                          lips: 52,
                        ),
                      ),
                    Positioned(
                      left: 6,
                      top: 6,
                      bottom: 6,
                      width: 64,
                      child: ExcludeSemantics(
                        child: Container(
                          padding: EdgeInsets.all(isNew ? 2.5 : 0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            gradient: isNew ? art.fire : null,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              isNew ? 11 : 13,
                            ),
                            child: AppNetworkImage(
                              url: photo,
                              alignment: const Alignment(0, -0.3),
                              placeholder: NamePlate(name: name, scale: 0.6),
                            ),
                          ),
                        ),
                      ),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 88),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(84, 10, 14, 12),
                        child: Row(
                          children: [
                            Expanded(child: _words(context, isNew)),
                            if (isNew) ...[
                              const SizedBox(width: AppSpace.md),
                              _Unread(count: unread),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _words(BuildContext context, bool isNew) {
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: isNew ? tones.art.champagne : null,
          ),
        ),
        Text(
          lastText.isEmpty ? context.l10n.dating.sayHi : lastText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isNew ? tones.onPhoto : theme.colorScheme.onSurfaceVariant,
            fontWeight: isNew ? FontWeight.w600 : null,
          ),
        ),
      ],
    );
  }
}

class _Unread extends StatelessWidget {
  const _Unread({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    return Container(
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        gradient: tones.art.fire,
        borderRadius: AppRadius.fullAll,
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        semanticsLabel: context.l10n.dating.unreadMessages(count),
        textAlign: TextAlign.center,
        style: theme.textTheme.labelLarge?.copyWith(
          color: tones.onPhoto,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
