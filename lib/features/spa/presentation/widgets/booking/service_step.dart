import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';

import '../../../domain/entities/spa_detail.dart';
import '../../bloc/spa_detail_bloc.dart';
import '../rich/pick_tile.dart';
import '../rich/service_icons.dart';
import '../spa_service_row.dart';

/// Which service.
class ServiceStep extends StatelessWidget {
  const ServiceStep({super.key, required this.state});

  final SpaDetailState state;

  @override
  Widget build(BuildContext context) {
    final services = state.detail!.services;
    return Column(
      spacing: AppSpace.md,
      children: [
        for (final (i, service) in services.indexed)
          Reveal(
            order: i,
            child: PickTile(
              key: Key('spaBooking_service_$i'),
              single: true,
              textured: true,
              padding: const EdgeInsets.all(AppSpace.lg),
              selected: state.serviceIndex == i,
              onTap: () =>
                  context.read<SpaDetailBloc>().add(SpaServiceSelected(i)),
              builder: (context, ink) => _Service(service: service, ink: ink),
            ),
          ),
      ],
    );
  }
}

class _Service extends StatelessWidget {
  const _Service({required this.service, required this.ink});

  final SpaService service;
  final PickInk ink;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final about = service.description.trim();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(serviceIcon(service), size: 30, color: ink.accent),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                service.name,
                style: text.titleLarge?.copyWith(color: ink.strong),
              ),
              if (about.isNotEmpty)
                Text(
                  about,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(color: ink.quiet),
                ),
              const SizedBox(height: AppSpace.md),
              Wrap(
                spacing: AppSpace.md,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SpaPrice(service.priceMinor, color: ink.accent),
                  Text(
                    context.l10n.spa.minutes(service.durationMin),
                    style: text.labelLarge?.copyWith(color: ink.strong),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
