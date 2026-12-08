import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'chat_bubble.dart';
import 'conversation_tile.dart';
import 'portrait_strip.dart';

PaintingEffect _effect(BuildContext context) {
  final colors = Theme.of(context).colorScheme;
  return ShimmerEffect(
    baseColor: colors.surfaceContainerHigh,
    highlightColor: colors.surfaceContainerHighest,
  );
}

/// Messages while it loads: the real rows with placeholder people.
class ChatsSkeleton extends StatelessWidget {
  const ChatsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Skeletonizer(
        effect: _effect(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PortraitStrip(
              title: 'xxxxxxxxxxx',
              people: [
                for (var i = 0; i < 5; i++)
                  Portrait(name: 'xxxxxx', onTap: () {}),
              ],
            ),
            for (var i = 0; i < 6; i++)
              ConversationTile(
                name: 'xxxxxxxxxx',
                lastText: 'xxxxxxxxxxxxxxxxxxxx${'xx' * (i % 4)}',
                onTap: () {},
              ),
          ],
        ),
      ),
    );
  }
}

/// A chat while it loads.
class ChatSkeleton extends StatelessWidget {
  const ChatSkeleton({super.key});

  static const _lines = [
    (mine: false, text: 'xxxxxxxxxxxxxxxxxxxxxx'),
    (mine: false, text: 'xxxxxxxxxxxx'),
    (mine: true, text: 'xxxxxxxxxxxxxxxxxx'),
    (mine: false, text: 'xxxxxxxxxxxxxxxxxxxxxxxxxx'),
    (mine: true, text: 'xxxxxxxxxxxxxx'),
    (mine: true, text: 'xxxxxxxxxxxxxxxxxxxxxxxx'),
  ];

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Skeletonizer(
        effect: _effect(context),
        child: ListView(
          reverse: true,
          padding: ChatBubble.listPadding,
          children: [
            for (final l in _lines.reversed)
              ChatBubble(text: l.text, mine: l.mine),
          ],
        ),
      ),
    );
  }
}
