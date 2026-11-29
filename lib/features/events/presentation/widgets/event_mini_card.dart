import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';

import '../../domain/entities/event_entities.dart';

const _wd = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String _when(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final ap = d.hour >= 12 ? 'PM' : 'AM';
  return '${_wd[d.weekday - 1]} ${d.day} · $h:${d.minute.toString().padLeft(2, '0')} $ap';
}

/// A compact event card for horizontal rails ("Parties near you").
class EventMiniCard extends StatelessWidget {
  const EventMiniCard({
    super.key,
    required this.event,
    required this.seed,
    required this.onTap,
  });

  final Event event;
  final int seed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final left = event.capacity - event.ticketsSold;
    final price = event.priceMinor == 0
        ? 'Free'
        : '₹${(event.priceMinor / 100).round()}';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 210,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ArtImage(
                  url: event.firstPhoto,
                  seed: seed + 3,
                  icon: Icons.celebration_rounded,
                  height: 112,
                  width: 210,
                ),
                Positioned(
                  left: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      price,
                      style: const TextStyle(
                        color: AppColors.accentInk,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.fg,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _when(event.startAt.toLocal()),
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    left > 0 && left <= 10
                        ? '🔥 Sirf $left spots bache'
                        : event.venue,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: left > 0 && left <= 10
                          ? AppColors.pink
                          : AppColors.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
