import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/wine_panel.dart';

/// A wine panel with a title, a line or two and a picture at its end.
class WineIntro extends StatelessWidget {
  const WineIntro({super.key, this.title, required this.body, this.trailing});

  final String? title;
  final String body;

  /// At the end, e.g. a [PanelIcon].
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final title = this.title;
    final trailing = this.trailing;
    return WinePanel(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title,
                    style: text.headlineSmall?.copyWith(
                      color: tones.art.champagne,
                    ),
                  ),
                  const SizedBox(height: AppSpace.xs),
                ],
                Text(
                  body,
                  style: text.bodyMedium?.copyWith(color: tones.onPhoto),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpace.lg),
            trailing,
          ],
        ],
      ),
    );
  }
}

/// A round champagne badge on a [WinePanel].
class PanelIcon extends StatelessWidget {
  const PanelIcon({super.key, required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final art = AppTones.of(context).art;
    return CircleAvatar(
      radius: 28,
      backgroundColor: art.champagne,
      child: Icon(icon, size: 28, color: art.wine),
    );
  }
}
