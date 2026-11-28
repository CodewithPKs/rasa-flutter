import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_colors.dart';

/// Rasa's signature call-to-action: a marigold gradient pill with a chunky 3D
/// bottom shadow that "presses in" on tap (translateY). Generic — takes a
/// label/onPressed and renders the Mela look.
enum MelaButtonStyle { primary, line, leaf, pink }

class MelaButton extends StatefulWidget {
  const MelaButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.style = MelaButtonStyle.primary,
    this.expand = true,
    this.height = 54,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final MelaButtonStyle style;
  final bool expand;
  final double height;

  @override
  State<MelaButton> createState() => _MelaButtonState();
}

class _MelaButtonState extends State<MelaButton> {
  bool _down = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, shadow, gradient) = _skin();
    final pressed = _down && _enabled;

    final child = AnimatedContainer(
      duration: const Duration(milliseconds: 90),
      transform: Matrix4.translationValues(0, pressed ? 3 : 0, 0),
      height: widget.height,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        color: gradient == null ? bg : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        border: widget.style == MelaButtonStyle.line
            ? Border.all(color: AppColors.line)
            : null,
        boxShadow: shadow == null || pressed
            ? (shadow == null
                  ? null
                  : [BoxShadow(color: shadow, offset: const Offset(0, 2))])
            : [BoxShadow(color: shadow, offset: const Offset(0, 5))],
      ),
      alignment: Alignment.center,
      child: widget.isLoading
          ? SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: fg),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 20, color: fg),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
    );

    return Opacity(
      opacity: _enabled ? 1 : 0.45,
      child: GestureDetector(
        onTapDown: _enabled ? (_) => setState(() => _down = true) : null,
        onTapUp: _enabled ? (_) => setState(() => _down = false) : null,
        onTapCancel: _enabled ? () => setState(() => _down = false) : null,
        onTap: _enabled ? widget.onPressed : null,
        child: widget.expand
            ? SizedBox(width: double.infinity, child: child)
            : child,
      ),
    );
  }

  /// (bg, fg, dropShadowColor, gradient)
  (Color, Color, Color?, Gradient?) _skin() {
    switch (widget.style) {
      case MelaButtonStyle.primary:
        return (
          AppColors.accent,
          AppColors.accentInk,
          AppColors.goldDeep,
          const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppColors.grad,
          ),
        );
      case MelaButtonStyle.pink:
        return (AppColors.pink, Colors.white, AppColors.pinkDeep, null);
      case MelaButtonStyle.leaf:
        return (AppColors.leaf, AppColors.bg, const Color(0xFF1E8C64), null);
      case MelaButtonStyle.line:
        return (const Color(0x14FFFFFF), AppColors.fg, null, null);
    }
  }
}
