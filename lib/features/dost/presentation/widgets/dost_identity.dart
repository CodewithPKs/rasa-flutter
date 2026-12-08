import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';

/// Dost's round mark in the trusted colour, so it is never mistaken for a
/// person's portrait: a chat icon, or a persona's [initial].
class DostMark extends StatelessWidget {
  const DostMark({
    super.key,
    this.size = 48,
    this.initial,
    this.inverse = false,
  });

  final double size;

  /// The persona's name; its first letter shows.
  final String? initial;

  /// For a surface that is itself in the trusted colour.
  final bool inverse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final name = initial?.trim() ?? '';
    final ink = inverse ? colors.secondary : colors.onSecondary;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: inverse ? colors.onSecondary : colors.secondary,
          shape: BoxShape.circle,
        ),
        child: name.isEmpty
            ? Icon(Icons.assistant_outlined, size: size * 0.48, color: ink)
            : SizedBox(
                height: size * 0.5,
                child: FittedBox(
                  child: Text(
                    name.characters.first.toUpperCase(),
                    style: theme.textTheme.displayLarge?.copyWith(
                      height: 1,
                      color: ink,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

/// The "AI" tag on every way in to Dost.
class DostAiTag extends StatelessWidget {
  const DostAiTag({super.key, this.color});

  /// Null is the trusted colour; pass one on a filled surface.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = color ?? theme.colorScheme.secondary;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.smAll,
        border: Border.all(color: ink, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          context.l10n.dost.aiTag,
          style: theme.textTheme.labelMedium?.copyWith(
            color: ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
