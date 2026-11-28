import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_colors.dart';

/// The bottom navigation from the prototype: a marigold rounded bar with a
/// chunky shadow, four flat tabs and a raised pink "heart" (Discover) in the
/// centre.
class MelaTabBar extends StatelessWidget {
  const MelaTabBar({super.key, required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  static const _items = <(IconData, String)>[
    (Icons.home_rounded, 'Home'),
    (Icons.spa_rounded, 'Spa'),
    (Icons.favorite_rounded, 'Discover'), // centre heart
    (Icons.confirmation_number_rounded, 'Events'),
    (Icons.person_rounded, 'Me'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(
        12,
        0,
        12,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(color: AppColors.goldDeep, offset: Offset(0, 6)),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: Row(
        children: [
          for (var i = 0; i < _items.length; i++)
            if (i == 2) _heart(i) else _tab(i),
        ],
      ),
    );
  }

  Widget _tab(int i) {
    final (icon, label) = _items[i];
    final on = index == i;
    final color = on ? AppColors.accentInk : const Color(0x8C24082F);
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(i),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heart(int i) {
    return GestureDetector(
      onTap: () => onTap(i),
      child: Container(
        width: 58,
        height: 58,
        margin: const EdgeInsets.only(top: -26, left: 6, right: 6),
        decoration: BoxDecoration(
          color: AppColors.pink,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.bg, width: 4),
          boxShadow: const [
            BoxShadow(color: AppColors.pinkDeep, offset: Offset(0, 5)),
          ],
        ),
        child: const Icon(
          Icons.favorite_rounded,
          color: Colors.white,
          size: 26,
        ),
      ),
    );
  }
}
