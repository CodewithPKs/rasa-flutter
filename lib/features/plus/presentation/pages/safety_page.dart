import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

/// Safety center with a hold-to-SOS button (UI only — no backend send yet).
class SafetyPage extends StatefulWidget {
  const SafetyPage({super.key});

  @override
  State<SafetyPage> createState() => _SafetyPageState();
}

class _SafetyPageState extends State<SafetyPage> {
  Timer? _holdTimer;
  bool _holding = false;
  bool _sosSent = false;
  bool _shareTrip = false;

  void _startHold() {
    setState(() => _holding = true);
    _holdTimer = Timer(const Duration(seconds: 2), () {
      setState(() {
        _sosSent = true;
        _holding = false;
      });
    });
  }

  void _cancelHold() {
    _holdTimer?.cancel();
    if (mounted) setState(() => _holding = false);
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        iconTheme: const IconThemeData(color: AppColors.fg),
        title: const Text(
          'Safety center',
          style: TextStyle(color: AppColors.fg, fontWeight: FontWeight.w700),
        ),
      ),
      body: MelaBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: [
            if (_sosSent)
              MelaCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.danger,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'SOS sent',
                            style: TextStyle(
                              color: AppColors.fg,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Your live location went to 2 trusted contacts. Call 112 if you are in danger.',
                            style: MelaText.muted(context, size: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            Center(
              child: GestureDetector(
                onTapDown: (_) => _startHold(),
                onTapUp: (_) => _cancelHold(),
                onTapCancel: _cancelHold,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: _holding ? 190 : 176,
                  height: _holding ? 190 : 176,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [Color(0xFFFF7A7A), AppColors.danger],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.danger.withValues(alpha: 0.28),
                        blurRadius: 0,
                        spreadRadius: _holding ? 22 : 14,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'SOS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Hold for 2 seconds. We send your live location to your trusted contacts.',
              textAlign: TextAlign.center,
              style: MelaText.muted(context, size: 12),
            ),
            const SizedBox(height: 18),
            MelaCard(
              child: Column(
                children: [
                  SwitchListTile(
                    value: _shareTrip,
                    activeThumbColor: AppColors.accentInk,
                    activeTrackColor: AppColors.accent,
                    onChanged: (v) => setState(() => _shareTrip = v),
                    title: const Text(
                      'Share my date or visit',
                      style: TextStyle(
                        color: AppColors.fg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Contacts see where you are until you end it',
                      style: MelaText.muted(context, size: 12),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.line),
                  ListTile(
                    leading: const Icon(
                      Icons.phone_rounded,
                      color: AppColors.leaf,
                    ),
                    title: const Text(
                      'Trusted contacts',
                      style: TextStyle(
                        color: AppColors.fg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Mom, Ankit',
                      style: MelaText.muted(context, size: 12),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.muted,
                    ),
                    onTap: () {},
                  ),
                  const Divider(height: 1, color: AppColors.line),
                  ListTile(
                    leading: const Icon(
                      Icons.flag_rounded,
                      color: AppColors.pink,
                    ),
                    title: const Text(
                      'Report someone',
                      style: TextStyle(
                        color: AppColors.fg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Reviewed by a person within 24 hours',
                      style: MelaText.muted(context, size: 12),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.muted,
                    ),
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            MelaCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final t in const [
                    'Meet in public for the first few dates.',
                    'Home visits only with therapists shown in the app.',
                    'Never send money to someone you met here.',
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: AppColors.leaf,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              t,
                              style: const TextStyle(
                                color: AppColors.fg,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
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
