import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/heat_ring.dart';
import 'package:rasa/features/verification/presentation/id_verify/pages/id_verify_page.dart';
import 'package:rasa/features/verification/presentation/verify/pages/verify_page.dart';

import '../../../domain/entities/stay_entities.dart';

/// The two checks before a listing can go live, with a ring that closes as
/// they are done; [onOpen] opens the next one.
class HostVerifySteps extends StatelessWidget {
  const HostVerifySteps({
    super.key,
    required this.status,
    required this.onOpen,
  });

  final HostStatus status;
  final ValueChanged<Widget> onOpen;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final done = [
      status.selfieVerified,
      status.idVerified,
    ].where((ok) => ok).length;
    Widget step(
      Key key,
      bool done,
      IconData icon,
      String title,
      String hint,
      Widget page,
    ) => FireFact(
      key: key,
      leading: done
          ? SizedBox.square(
              dimension: 40,
              child: Icon(
                Icons.check_circle_rounded,
                size: 32,
                color: AppTones.of(context).success,
              ),
            )
          : FireTile(icon: icon),
      title: title,
      subtitle: hint,
      onTap: done ? null : () => onOpen(page),
    );
    return AppCard(
      key: const Key('host_verifySteps'),
      padding: const EdgeInsets.all(AppSpace.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              HeatRing(
                size: 72,
                stroke: 6,
                value: done / 2,
                child: Center(
                  child: Text(
                    '$done/2',
                    textScaler: TextScaler.noScaling,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.lg),
              Expanded(
                child: Text(
                  words.verifyOnceToGoLive,
                  style: theme.textTheme.headlineMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Text(words.verifyWhy, style: muted),
          const SizedBox(height: AppSpace.sm),
          step(
            const Key('host_stepSelfie'),
            status.selfieVerified,
            Icons.photo_camera_front_rounded,
            words.stepSelfie,
            words.stepSelfieHint,
            const VerifyPage(),
          ),
          step(
            const Key('host_stepId'),
            status.idVerified,
            Icons.badge_rounded,
            words.stepId,
            words.stepIdHint,
            const IdVerifyPage(),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(words.verifyThenPublish, style: muted),
        ],
      ),
    );
  }
}
