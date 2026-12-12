import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';
import 'package:rasa/core/widgets/rasa_mark.dart';

import 'app_nav_bar.dart';

/// The website's navigation on a big screen: the bottom bar's five places
/// down the left side, on the bar's dark wine, the open one in fire. With
/// [extended] the brand sits on top and the names beside the icons;
/// without, the names are small under them. [onGetApp] adds "Get the app"
/// at the bottom.
class ShellSideNav extends StatelessWidget {
  const ShellSideNav({
    super.key,
    required this.current,
    required this.onTap,
    required this.extended,
    this.onGetApp,
  });

  final ShellTab current;
  final ValueChanged<ShellTab> onTap;
  final bool extended;
  final VoidCallback? onGetApp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    final words = context.l10n;
    final getApp = onGetApp;
    return Material(
      key: const Key('shell_sideNav'),
      color: tones.bar,
      child: SizedBox(
        width: extended ? AppLayout.sidebar : AppLayout.rail,
        child: SafeArea(
          right: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: extended ? AppSpace.lg : AppSpace.sm,
              vertical: AppSpace.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    left: extended ? AppSpace.sm : 0,
                    bottom: AppSpace.xxl,
                  ),
                  child: Row(
                    mainAxisAlignment: extended
                        ? MainAxisAlignment.start
                        : MainAxisAlignment.center,
                    children: [
                      const RasaMark(size: 36),
                      if (extended) ...[
                        const SizedBox(width: AppSpace.md),
                        Flexible(
                          child: Text(
                            words.web.appName,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: tones.art.champagne,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                for (final tab in ShellTab.values)
                  _SideItem(
                    key: Key('nav_${tab.name}'),
                    label: AppNavBar.label(tab, words.shell),
                    icons: AppNavBar.icons(tab),
                    on: tab == current,
                    extended: extended,
                    onTap: () => onTap(tab),
                  ),
                const Spacer(),
                if (getApp != null)
                  _SideItem(
                    key: const Key('nav_getApp'),
                    label: words.web.getTheApp,
                    icons: (Icons.download_rounded, Icons.download_rounded),
                    on: false,
                    extended: extended,
                    onTap: getApp,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SideItem extends StatelessWidget {
  const _SideItem({
    super.key,
    required this.label,
    required this.icons,
    required this.on,
    required this.extended,
    required this.onTap,
  });

  final String label;
  final (IconData, IconData) icons;
  final bool on;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    final ink = tones.art.champagne;
    final (icon, selectedIcon) = icons;
    final quick = AppMotion.of(context, AppMotion.change);
    final color = on ? tones.onPhoto : ink.withValues(alpha: 0.78);
    final text = theme.textTheme.labelLarge?.copyWith(
      color: color,
      fontWeight: on ? FontWeight.w700 : FontWeight.w500,
    );
    final glyph = Icon(on ? selectedIcon : icon, size: 22, color: color);
    final fill = BoxDecoration(
      gradient: on ? tones.art.fire : null,
      borderRadius: AppRadius.fullAll,
      boxShadow: on ? tones.glow : null,
    );

    final Widget body = extended
        ? AnimatedContainer(
            duration: quick,
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
            decoration: fill,
            child: Row(
              children: [
                glyph,
                const SizedBox(width: AppSpace.md),
                Expanded(child: Text(label, maxLines: 1, style: text)),
              ],
            ),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: quick,
                width: 56,
                height: 32,
                decoration: fill,
                child: glyph,
              ),
              const SizedBox(height: AppSpace.xs),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: on ? ink : ink.withValues(alpha: 0.78),
                    fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Semantics(
        selected: on,
        button: true,
        child: PressScale(
          child: InkWell(
            onTap: onTap,
            borderRadius: extended ? AppRadius.fullAll : AppRadius.mdAll,
            hoverColor: ink.withValues(alpha: 0.08),
            splashColor: ink.withValues(alpha: 0.12),
            highlightColor: ink.withValues(alpha: 0),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: extended ? 0 : 6),
              child: body,
            ),
          ),
        ),
      ),
    );
  }
}
