import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tones.dart';

import '../../domain/entities/spa.dart';
import '../../domain/utils/spa_info.dart';
import '../utils/spa_hours_words.dart';

/// "When & where": today's opening status (tap for the whole week) and the
/// address with a copy button. [now] comes in so the status is testable.
class SpaInfoCard extends StatefulWidget {
  const SpaInfoCard({super.key, required this.spa, required this.now});

  final Spa spa;
  final DateTime now;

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
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final words = context.l10n.spa;
    final spa = widget.spa;
    final status = openStatus(spa.workingHours, widget.now);
    final everyDay = sameEveryDay(spa.workingHours);
    final address = fullAddress(spa);
    if (status == null && address.isEmpty) return const SizedBox.shrink();

    final statusColor = status?.isOpen == true
        ? tones.success
        : scheme.onSurface;
    return Material(
      color: scheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outline),
      ),
      child: Column(
        children: [
          if (status != null)
            InkWell(
              key: const Key('spaInfo_hours'),
              onTap: () => setState(() => _week = !_week),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.schedule_rounded, size: 20, color: statusColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            openStatusText(status, words),
                            style: text.bodyMedium?.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (!_week)
                            Text(
                              everyDay == null
                                  ? words.tapForAllDays
                                  : words.everyDay(hoursText(everyDay, words)),
                              style: text.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          if (_week) ...[
                            const SizedBox(height: 6),
                            for (final row in weekRows(
                              spa.workingHours,
                              widget.now,
                            ))
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 48,
                                      child: Text(
                                        apiWeekdayShort(row.weekday),
                                        style: text.bodySmall?.copyWith(
                                          color: row.isToday
                                              ? scheme.onSurface
                                              : scheme.onSurfaceVariant,
                                          fontWeight: row.isToday
                                              ? FontWeight.w800
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        hoursText(row.hours, words),
                                        style: text.bodySmall?.copyWith(
                                          color: row.isToday
                                              ? scheme.onSurface
                                              : scheme.onSurfaceVariant,
                                          fontWeight: row.isToday
                                              ? FontWeight.w800
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                    Icon(
                      _week
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          if (status != null && address.isNotEmpty)
            Divider(height: 1, color: scheme.outline),
          if (address.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
              child: Row(
                children: [
                  Icon(Icons.place_rounded, size: 20, color: scheme.secondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      address,
                      key: const Key('spaInfo_address'),
                      style: text.bodyMedium?.copyWith(color: scheme.onSurface),
                    ),
                  ),
                  IconButton(
                    key: const Key('spaInfo_copyAddress'),
                    tooltip: words.copyAddress,
                    onPressed: () => _copy(address),
                    icon: Icon(
                      Icons.copy_rounded,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
