import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../../domain/entities/booking.dart';

/// Post-payment confirmation (prototype SC.booked).
class SpaBookingConfirmedPage extends StatelessWidget {
  const SpaBookingConfirmedPage({
    super.key,
    required this.booking,
    required this.spaName,
    required this.serviceName,
    required this.durationMin,
    required this.whenLabel,
    required this.whereLabel,
  });

  final Booking booking;
  final String spaName;
  final String serviceName;
  final int durationMin;
  final String whenLabel;
  final String whereLabel;

  String _inr(int minor) => '₹${(minor / 100).round()}';

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.spa;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: MelaBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 24, 18, 24),
            children: [
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.goldDeep,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: AppColors.accentInk,
                        size: 46,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(words.bookingConfirmed, style: MelaText.h2(context)),
                    const SizedBox(height: 6),
                    Text(
                      words.detailsSent,
                      textAlign: TextAlign.center,
                      style: MelaText.muted(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              MelaCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    _kv(context, words.bookingId, booking.code, bold: true),
                    _kv(context, words.spa, spaName),
                    _kv(
                      context,
                      words.service,
                      '$serviceName · ${words.minutes(durationMin)}',
                    ),
                    _kv(context, words.when, whenLabel),
                    _kv(context, words.where, whereLabel),
                    const Divider(color: AppColors.line, height: 20),
                    _kv(
                      context,
                      words.paid,
                      _inr(booking.totalMinor),
                      bold: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              MelaButton(
                label: words.backToHome,
                onPressed: () =>
                    Navigator.of(context).popUntil((r) => r.isFirst),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kv(BuildContext context, String k, String v, {bool bold = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k, style: const TextStyle(color: AppColors.muted)),
            Flexible(
              child: Text(
                v,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: AppColors.fg,
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
}
