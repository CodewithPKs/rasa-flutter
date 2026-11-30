import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../../domain/entities/plus_entities.dart';
import 'plus_page.dart';

String _inr(int m) => '₹${(m / 100).round()}';

class StaysPage extends StatelessWidget {
  const StaysPage({super.key, this.isPlus = false});
  final bool isPlus;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        iconTheme: const IconThemeData(color: AppColors.fg),
        title: const Text(
          'Couple stays',
          style: TextStyle(color: AppColors.fg, fontWeight: FontWeight.w700),
        ),
      ),
      body: MelaBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: [
            MelaCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.goldSoft,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.lock_rounded,
                      color: AppColors.gold,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isPlus ? 'Unlocked with Plus' : 'Needs Plus',
                          style: const TextStyle(
                            color: AppColors.fg,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Both matched on Rasa, both verified. Booking in both names, ID at check-in.',
                          style: MelaText.muted(context, size: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (kRasaStays.isEmpty)
              MelaCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text('🛏️', style: TextStyle(fontSize: 40)),
                    const SizedBox(height: 8),
                    Text(
                      'Couple stays jald aa rahe hain',
                      style: MelaText.h3(context),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Hum Indore aur Bhopal ke verified couple-friendly hotels add kar rahe hain. Plus members ko sabse pehle milega 👑',
                      style: MelaText.muted(context),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            for (final s in kRasaStays) ...[
              _stayCard(context, s),
              const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    );
  }

  Widget _stayCard(BuildContext context, Stay s) {
    return MelaCard(
      clip: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 120,
            child: ArtImage(url: s.photoUrl, icon: Icons.king_bed_rounded),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.name,
                        style: const TextStyle(
                          color: AppColors.fg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.star_rounded,
                      size: 15,
                      color: AppColors.star,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      s.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: AppColors.fg,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                Text(s.area, style: MelaText.muted(context, size: 12)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      _inr(s.wasMinor),
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _inr(s.nowMinor),
                      style: const TextStyle(
                        color: AppColors.fg,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      ' / night',
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                    const Spacer(),
                    MelaButton(
                      label: isPlus ? 'Book' : 'Get Plus',
                      expand: false,
                      height: 38,
                      style: isPlus
                          ? MelaButtonStyle.primary
                          : MelaButtonStyle.line,
                      onPressed: () {
                        if (isPlus) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Room held for 15 minutes'),
                            ),
                          );
                        } else {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const PlusPage()),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
