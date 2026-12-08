import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';

/// The frame every step shares: one large question and a line about it, with
/// your card beside them, and the answer under it.
class BuilderStep extends StatelessWidget {
  const BuilderStep({
    super.key,
    required this.title,
    required this.hint,
    required this.children,
    this.aside,
  });

  final String title;
  final String hint;
  final List<Widget> children;

  /// Beside the question, usually a `BuilderCardPreview`.
  final Widget? aside;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.lg,
        AppSpace.page,
        AppSpace.xl,
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.headlineLarge),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    hint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (aside != null) ...[const SizedBox(width: AppSpace.lg), aside!],
          ],
        ),
        const SizedBox(height: AppSpace.page),
        ...children,
      ],
    );
  }
}

/// A named part of a step, on its own card.
class BuilderPart extends StatelessWidget {
  const BuilderPart({
    super.key,
    required this.label,
    required this.icon,
    required this.child,
  });

  final String label;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: Reveal(
        order: 1,
        child: AppCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      gradient: AppTones.of(context).art.fire,
                      borderRadius: AppRadius.smAll,
                    ),
                    child: Icon(
                      icon,
                      size: 16,
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(label, style: theme.textTheme.titleSmall),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
