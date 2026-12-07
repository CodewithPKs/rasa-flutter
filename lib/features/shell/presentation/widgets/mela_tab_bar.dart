import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/shell_strings.dart';
import 'package:rasa/core/theme/app_colors.dart';

/// The bottom navigation from the prototype: a marigold rounded bar with a
/// chunky shadow, four flat tabs and a raised pink "heart" (Discover) in the
/// centre.
class MelaTabBar extends StatelessWidget {
  const MelaTabBar({super.key, required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  static const _icons = <IconData>[
    Icons.home_rounded,
    Icons.spa_rounded,
    Icons.favorite_rounded, // centre heart
    Icons.confirmation_number_rounded,
    Icons.person_rounded,
  ];

  /// Each tab's name, in the order of [_icons].
  static List<String> _labels(ShellStrings words) => [
    words.home,
    words.spa,
    words.discover,
    words.events,
    words.me,
  ];

  @override
  Widget build(BuildContext context) {
    final labels = _labels(context.l10n.shell);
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
          for (var i = 0; i < _icons.length; i++)
            if (i == 2) _heart(i) else _tab(i, labels[i]),
        ],
      ),
    );
  }

  Widget _tab(int i, String label) {
    final icon = _icons[i];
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

  /// The raised heart: it takes 32 px of the bar's height and draws its top
  /// 26 px above the bar. (A negative margin did the same in release builds
  /// but fails Container's non-negative assert in debug.)
  Widget _heart(int i) {
    return GestureDetector(
      onTap: () => onTap(i),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: SizedBox(
          width: 58,
          height: 32,
          child: OverflowBox(
            alignment: Alignment.bottomCenter,
            minHeight: 58,
            maxHeight: 58,
            child: Container(
              width: 58,
              height: 58,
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
          ),
        ),
      ),
    );
  }
}
