import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';

/// A text input with its name above it in sentence case.
class LabelledTextField extends StatelessWidget {
  const LabelledTextField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint = '',
    this.maxLines = 1,
    this.maxLength,
    this.type,
    this.formatters,
    this.errorText,
    this.validator,
  });

  final String label;

  /// What the field starts with.
  final String value;
  final ValueChanged<String> onChanged;
  final String hint;
  final int maxLines;
  final int? maxLength;
  final TextInputType? type;
  final List<TextInputFormatter>? formatters;
  final String? errorText;

  /// Says what is wrong when the user leaves the field, or when a `Form`
  /// around it validates; null means it is fine.
  final String? Function(String value)? validator;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: AppSpace.sm),
        UniversalFormField(
          fieldType: UFFType.text,
          label: '',
          initialValue: value,
          validator: validator == null ? null : (v) => validator!(v ?? ''),
          onChanged: (v) => onChanged('${v ?? ''}'),
        ).build(
          textInputConfig: TextInputConfig(
            hintText: hint,
            maxLines: maxLines,
            maxLength: maxLength,
            // The limit still holds; a counter under every field is noise.
            showCounter: maxLines > 1,
            textInputType: type,
            inputFormatters: formatters,
            errorText: errorText,
            autovalidateMode: validator == null
                ? AutovalidateMode.disabled
                : AutovalidateMode.onUnfocus,
          ),
        ),
      ],
    ),
  );
}

/// Looks like an input but opens a picker: a city, a date.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    required this.placeholder,
    this.value,
    this.errorText,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final String placeholder;

  /// Null or empty shows the [placeholder].
  final String? value;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final picked = value != null && value!.isNotEmpty;
    return Semantics(
      button: true,
      label: ['$label: ${picked ? value : placeholder}', ?errorText].join('. '),
      excludeSemantics: true,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: theme.textTheme.labelLarge),
          const SizedBox(height: AppSpace.sm),
          Material(
            color: colors.surfaceContainerLowest,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.mdAll,
              side: BorderSide(
                color: errorText == null ? colors.outline : colors.error,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(AppSpace.lg),
                child: Row(
                  children: [
                    Icon(icon, size: 20, color: colors.onSurfaceVariant),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: Text(
                        picked ? value! : placeholder,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: picked
                              ? colors.onSurface
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.expand_more_rounded,
                      size: 20,
                      color: colors.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (errorText != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                AppSpace.xs,
                AppSpace.lg,
                0,
              ),
              child: Text(
                errorText!,
                style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
              ),
            ),
        ],
      ),
    );
  }
}

/// A count with minus and plus: tickets, guests, bedrooms.
class CountStepper extends StatelessWidget {
  const CountStepper({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.lessTooltip,
    required this.moreTooltip,
    this.icon,
    this.caption,
    this.showValue = true,
    this.lessKey,
    this.moreKey,
  });

  final String label;
  final String? caption;
  final IconData? icon;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  final String lessTooltip;
  final String moreTooltip;

  /// False when [label] already says the number ("2 guests").
  final bool showValue;
  final Key? lessKey;
  final Key? moreKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    Widget button(Key? key, IconData icon, String tooltip, int next) {
      final enabled = next >= min && next <= max;
      return IconButton(
        key: key,
        tooltip: tooltip,
        style: IconButton.styleFrom(
          minimumSize: const Size.square(36),
          fixedSize: const Size.square(36),
          padding: EdgeInsets.zero,
          foregroundColor: colors.onSurface,
          disabledForegroundColor: colors.onSurface.withValues(alpha: 0.3),
          side: BorderSide(
            color: enabled ? colors.outline : colors.outlineVariant,
          ),
        ),
        icon: Icon(icon, size: 18),
        onPressed: enabled
            ? () {
                HapticFeedback.selectionClick();
                onChanged(next);
              }
            : null,
      );
    }

    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: colors.onSurfaceVariant),
          const SizedBox(width: AppSpace.md),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.bodyLarge),
              if (caption != null)
                Text(
                  caption!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSpace.sm),
        button(lessKey, Icons.remove_rounded, lessTooltip, value - 1),
        if (showValue)
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 28),
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        button(moreKey, Icons.add_rounded, moreTooltip, value + 1),
      ],
    );
  }
}
