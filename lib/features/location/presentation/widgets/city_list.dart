import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_colors.dart';

import '../../domain/entities/user_location.dart';

/// Live cities as tappable rows + "coming soon" cities greyed out.
class CityList extends StatelessWidget {
  const CityList({super.key, required this.current, required this.onPick});

  final String? current;
  final ValueChanged<RasaCity> onPick;

  @override
  Widget build(BuildContext context) {
    final live = kRasaCities.where((c) => c.live).toList();
    final soon = kRasaCities.where((c) => !c.live).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final c in live)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _CityRow(
              city: c,
              selected: current == c.name,
              onTap: () => onPick(c),
            ),
          ),
        const SizedBox(height: 6),
        const Text(
          'JALD AA RAHE HAIN 🚀',
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in soon)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.line),
                ),
                child: Text(
                  c.name,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _CityRow extends StatelessWidget {
  const _CityRow({
    required this.city,
    required this.selected,
    required this.onTap,
  });
  final RasaCity city;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentSoft : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.location_city_rounded, color: AppColors.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                city.name,
                style: const TextStyle(
                  color: AppColors.fg,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle_rounded, color: AppColors.accent),
          ],
        ),
      ),
    );
  }
}
