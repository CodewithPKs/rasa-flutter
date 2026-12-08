import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:flutter/services.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/chips/filter_chip_button.dart';
import 'package:rasa/core/widgets/form_helper/form_parts.dart';

/// One part of the listing on its own card: a tile of fire, a title, a line of
/// help and its fields.
class EditorSection extends StatelessWidget {
  const EditorSection({
    super.key,
    required this.icon,
    required this.title,
    this.hint,
    required this.children,
    this.gap = AppSpace.lg,
  });

  final IconData icon;
  final String title;
  final String? hint;

  /// Between the fields.
  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FireHeading(icon: icon, title: title),
            if (hint != null) ...[
              const SizedBox(height: AppSpace.sm),
              EditorNote(hint!),
            ],
            const SizedBox(height: AppSpace.lg),
            for (final (i, child) in children.indexed) ...[
              if (i != 0) SizedBox(height: gap),
              child,
            ],
          ],
        ),
      ),
    );
  }
}

/// A quiet line of help.
class EditorNote extends StatelessWidget {
  const EditorNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Chips to pick from, under an optional [label].
class EditorChips<T> extends StatelessWidget {
  const EditorChips({
    super.key,
    this.label,
    required this.options,
    required this.labelOf,
    required this.isPicked,
    required this.onPicked,
    this.keyOf,
    this.iconOf,
  });

  final String? label;
  final List<T> options;
  final String Function(T) labelOf;
  final bool Function(T) isPicked;
  final ValueChanged<T> onPicked;
  final Key Function(T)? keyOf;
  final IconData Function(T)? iconOf;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label != null) ...[
        Text(label!, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: AppSpace.sm),
      ],
      Wrap(
        spacing: AppSpace.sm,
        runSpacing: AppSpace.sm,
        children: [
          for (final o in options)
            FilterChipButton(
              key: keyOf?.call(o),
              icon: iconOf?.call(o),
              label: labelOf(o),
              showDropdownArrow: false,
              fillWhenSelected: true,
              selected: isPicked(o),
              onPressed: () => onPicked(o),
            ),
        ],
      ),
    ],
  );
}

class EditorCount extends StatelessWidget {
  const EditorCount({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => CountStepper(
    label: label,
    value: value,
    min: min,
    max: max,
    lessTooltip: '$label: ${context.l10n.stays.less}',
    moreTooltip: '$label: ${context.l10n.stays.more}',
    onChanged: onChanged,
  );
}

/// A count as a tile: its figure in the serif between minus and plus.
class EditorCountTile extends StatelessWidget {
  const EditorCountTile({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    final stays = context.l10n.stays;
    Widget button(IconData icon, String what, int next) => IconButton(
      tooltip: '$label: $what',
      style: IconButton.styleFrom(
        minimumSize: const Size.square(36),
        fixedSize: const Size.square(36),
        padding: EdgeInsets.zero,
        backgroundColor: colors.surfaceContainerLow,
        foregroundColor: tones.accentText,
        disabledForegroundColor: colors.onSurface.withValues(alpha: 0.3),
      ),
      icon: Icon(icon, size: 18),
      onPressed: next < min || next > max
          ? null
          : () {
              HapticFeedback.selectionClick();
              onChanged(next);
            },
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: AppRadius.mdAll,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          Row(
            children: [
              button(Icons.remove_rounded, stays.less, value - 1),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$value',
                    style: theme.textTheme.displaySmall?.copyWith(
                      height: 1.1,
                      fontFeatures: const [FontFeature.liningFigures()],
                    ),
                  ),
                ),
              ),
              button(Icons.add_rounded, stays.more, value + 1),
            ],
          ),
        ],
      ),
    );
  }
}

class EditorSwitch extends StatelessWidget {
  const EditorSwitch({
    super.key,
    required this.label,
    this.hint,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String? hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
    subtitle: hint == null ? null : EditorNote(hint!),
    value: value,
    onChanged: onChanged,
  );
}
