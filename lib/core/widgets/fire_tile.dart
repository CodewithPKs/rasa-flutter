import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

/// An icon, or a serif number, on a small square (or, [round], a disc) of fire.
class FireTile extends StatelessWidget {
  const FireTile({
    super.key,
    this.icon,
    this.number,
    this.size = 40,
    this.round = false,
  }) : assert(icon != null || number != null);

  final IconData? icon;
  final int? number;
  final double size;
  final bool round;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: tones.art.fire,
        borderRadius: round ? AppRadius.fullAll : AppRadius.smAll,
      ),
      child: icon != null
          ? Icon(icon, size: size * 0.52, color: tones.onPhoto)
          : Text(
              '$number',
              textScaler: TextScaler.noScaling,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                height: 1,
                color: tones.onPhoto,
                fontFeatures: const [FontFeature.liningFigures()],
              ),
            ),
    );
  }
}

/// A fact beside its [FireTile] (or another [leading]); tappable with a
/// chevron when [onTap] is given.
class FireFact extends StatelessWidget {
  const FireFact({
    super.key,
    this.icon,
    this.leading,
    required this.title,
    this.subtitle,
    this.onTap,
  }) : assert(icon != null || leading != null);

  final IconData? icon;
  final Widget? leading;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
      child: Row(
        children: [
          leading ?? FireTile(icon: icon, size: 36),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: subtitle == null
                      ? theme.textTheme.bodyMedium
                      : theme.textTheme.titleSmall,
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
              ],
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: AppSpace.sm),
            Icon(Icons.chevron_right_rounded, size: 22, color: muted),
          ],
        ],
      ),
    );
    if (onTap == null) return MergeSemantics(child: row);
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(onTap: onTap, child: row),
      ),
    );
  }
}

/// The name of a card: a [FireTile] and a serif title.
class FireHeading extends StatelessWidget {
  const FireHeading({super.key, this.icon, this.number, required this.title});

  final IconData? icon;
  final int? number;
  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      FireTile(icon: icon, number: number, size: 36),
      const SizedBox(width: AppSpace.md),
      Expanded(
        child: Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
        ),
      ),
    ],
  );
}
