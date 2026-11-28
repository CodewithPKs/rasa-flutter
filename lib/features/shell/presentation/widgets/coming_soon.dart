import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';

/// Temporary tab body for features being built next.
class ComingSoon extends StatelessWidget {
  const ComingSoon({
    super.key,
    required this.title,
    required this.icon,
    required this.blurb,
  });
  final String title;
  final IconData icon;
  final String blurb;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 120),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(title, style: MelaText.h1(context)),
          ),
          const Spacer(),
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: AppColors.accentSoft,
              borderRadius: BorderRadius.circular(26),
            ),
            child: Icon(icon, color: AppColors.accent, size: 40),
          ),
          const SizedBox(height: 16),
          Text('Coming next', style: MelaText.h3(context)),
          const SizedBox(height: 6),
          Text(
            blurb,
            textAlign: TextAlign.center,
            style: MelaText.muted(context),
          ),
          const Spacer(flex: 2),
        ],
      ),
    );
  }
}
