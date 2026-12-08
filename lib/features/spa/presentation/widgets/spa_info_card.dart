import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:flutter/services.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';

import '../../domain/entities/spa.dart';
import '../../domain/utils/spa_info.dart';
import '../utils/spa_hours_words.dart';

/// "When & where": today's opening status (tap for the whole week) and the
/// address with directions and a copy button. [now] comes in so the status
/// is testable.
class SpaInfoCard extends StatefulWidget {
  const SpaInfoCard({
    super.key,
    required this.spa,
    required this.now,
    this.onDirections,
  });

  final Spa spa;
  final DateTime now;

  /// Opens maps at the address; null shows no such button.
  final ValueChanged<String>? onDirections;

  @override
  State<SpaInfoCard> createState() => _SpaInfoCardState();
}

class _SpaInfoCardState extends State<SpaInfoCard> {
  bool _week = false;

  Future<void> _copy(String address) async {
    await Clipboard.setData(ClipboardData(text: address));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.spa.addressCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final status = openStatus(widget.spa.workingHours, widget.now);
    final address = fullAddress(widget.spa);
    if (status == null && address.isEmpty) return const SizedBox.shrink();
    return Column(
      spacing: AppSpace.md,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (status != null) _hours(context, status),
        if (address.isNotEmpty) _address(context, address),
      ],
    );
  }

  Widget _hours(BuildContext context, OpenStatus status) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.mdAll,
        boxShadow: AppTones.of(context).lifted,
      ),
      child: Material(
        color: theme.colorScheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        child: InkWell(
          key: const Key('spaInfo_hours'),
          onTap: () => setState(() => _week = !_week),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FireTile(icon: Icons.schedule_rounded),
                const SizedBox(width: 14),
                Expanded(
                  child: AnimatedSize(
                    duration: AppMotion.of(context, AppMotion.change),
                    curve: AppMotion.curve,
                    alignment: Alignment.topCenter,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          openStatusText(status, context.l10n.spa),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: status.isOpen
                                ? AppTones.of(context).success
                                : null,
                          ),
                        ),
                        const SizedBox(height: 2),
                        if (_week) ..._days(context) else _summary(context),
                      ],
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: _week ? 0.5 : 0,
                  duration: AppMotion.of(context, AppMotion.change),
                  child: Icon(
                    Icons.expand_more_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _address(BuildContext context, String address) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final words = context.l10n.spa;
    final onDirections = widget.onDirections;
    return WinePanel.fans(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FireTile(icon: Icons.place_rounded),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  address,
                  key: const Key('spaInfo_address'),
                  style: text.titleMedium?.copyWith(color: tones.onPhoto),
                ),
              ),
              IconButton(
                key: const Key('spaInfo_copyAddress'),
                tooltip: words.copyAddress,
                onPressed: () => _copy(address),
                icon: Icon(
                  Icons.copy_rounded,
                  size: 20,
                  color: tones.art.champagne,
                ),
              ),
            ],
          ),
          if (onDirections != null) ...[
            const SizedBox(height: AppSpace.md),
            PrimaryButton(
              key: const Key('spaInfo_directions'),
              label: words.directions,
              leadingIcon: Icons.directions_rounded,
              height: 48,
              onPressed: () => onDirections(address),
            ),
          ],
        ],
      ),
    );
  }

  Widget _summary(BuildContext context) {
    final theme = Theme.of(context);
    final words = context.l10n.spa;
    final everyDay = sameEveryDay(widget.spa.workingHours);
    return Text(
      everyDay == null
          ? words.tapForAllDays
          : words.everyDay(hoursText(everyDay, words)),
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  List<Widget> _days(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final words = context.l10n.spa;
    return [
      for (final row in weekRows(widget.spa.workingHours, widget.now))
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: DefaultTextStyle.merge(
            style: (row.isToday ? text.titleSmall : text.bodyMedium)?.copyWith(
              color: row.isToday ? scheme.onSurface : scheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            child: Row(
              children: [
                SizedBox(width: 56, child: Text(apiWeekdayShort(row.weekday))),
                Expanded(child: Text(hoursText(row.hours, words))),
              ],
            ),
          ),
        ),
    ];
  }
}
