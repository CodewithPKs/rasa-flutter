import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';

/// The app's velvet background with the pink (top-right) and purple
/// (bottom-left) radial glows from the prototype's `.screen`.
class MelaBackground extends StatelessWidget {
  const MelaBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.bg,
        gradient: RadialGradient(
          center: Alignment(0.9, -1.0),
          radius: 1.1,
          colors: [Color(0x4DFF2E93), Color(0x0024082F)],
          stops: [0.0, 0.42],
        ),
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-1.0, 1.0),
            radius: 1.1,
            colors: [Color(0x408E54E9), Color(0x0024082F)],
            stops: [0.0, 0.44],
          ),
        ),
        child: child,
      ),
    );
  }
}

/// A rounded surface card (prototype `.card`): surface fill, hairline border.
class MelaCard extends StatelessWidget {
  const MelaCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.clip = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool clip;

  @override
  Widget build(BuildContext context) {
    Widget inner = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      child: child,
    );
    if (onTap != null) {
      inner = GestureDetector(onTap: onTap, child: inner);
    }
    return inner;
  }
}

enum PillTone { leaf, rose, gold, glass }

/// Small rounded status label (prototype `.pill`).
class MelaPill extends StatelessWidget {
  const MelaPill({
    super.key,
    required this.label,
    this.icon,
    this.tone = PillTone.leaf,
  });
  final String label;
  final IconData? icon;
  final PillTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      PillTone.leaf => (AppColors.leafSoft, AppColors.leaf),
      PillTone.rose => (AppColors.accentSoft, AppColors.accent),
      PillTone.gold => (AppColors.goldSoft, AppColors.gold),
      PillTone.glass => (const Color(0x2EFFFFFF), Colors.white),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// A selectable filter chip (prototype `.chip`).
class MelaChip extends StatelessWidget {
  const MelaChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.accent : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? Colors.transparent : AppColors.line,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.accentInk : AppColors.fg,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

/// Section title with an optional trailing "See all" link (prototype `.between`).
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: Text(title, style: MelaText.h3(context))),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              actionLabel!,
              style: const TextStyle(
                color: AppColors.accent,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
      ],
    );
  }
}
