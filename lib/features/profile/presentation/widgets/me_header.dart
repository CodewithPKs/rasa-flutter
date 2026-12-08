import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_network_image.dart';
import 'package:rasa/core/widgets/chips/info_chip.dart';
import 'package:rasa/core/widgets/heat_ring.dart';
import 'package:rasa/core/widgets/name_plate.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../domain/entities/my_profile.dart';
import '../bloc/my_profile_bloc.dart';
import '../builder/utils/profile_failure_message.dart';

/// The top of the Profile tab, in one row: your portrait in a ring that shows
/// how complete the profile is, your name, where you browse from and what is
/// verified.
class MeHeader extends StatelessWidget {
  const MeHeader({
    super.key,
    required this.state,
    required this.where,
    required this.onEdit,
  });

  final MyProfileState state;

  /// The browsing location, in words.
  final String where;
  final VoidCallback onEdit;

  static const double _portrait = 100;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final words = context.l10n.profile;
    final phone = context.select((AuthBloc b) => b.state.user?.phone ?? '');
    final pretty = phone.length > 2 ? '+$phone' : phone;
    final p = state.profile;
    final tones = AppTones.of(context);
    final failure = state.failure;
    final firstLoad =
        p == const MyProfile() &&
        (state.status == MyProfileStatus.initial ||
            state.status == MyProfileStatus.loading);
    final name = p.name.trim();
    final title = name.isEmpty
        ? (pretty.isEmpty ? words.yourProfile : pretty)
        : '$name${p.age != null ? ', ${p.age}' : ''}';
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: colors.onSurfaceVariant,
    );

    return Skeletonizer(
      enabled: firstLoad,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Semantics(
                button: true,
                label: words.portraitLabel,
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: onEdit,
                  child: SizedBox.square(
                    dimension: _portrait,
                    child: Stack(
                      children: [
                        HeatRing(
                          value: p.completion / 100,
                          size: _portrait,
                          child: p.photos.isEmpty
                              ? NamePlate(
                                  name: name.isEmpty ? 'R' : name,
                                  scale: 0.5,
                                )
                              : AppNetworkImage(
                                  url: p.photos.first,
                                  placeholderIcon: Icons.person_outline_rounded,
                                  // Faces sit in the upper part of a portrait.
                                  alignment: const Alignment(0, -0.4),
                                ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: tones.art.fire,
                              border: Border.all(
                                width: 2,
                                color: colors.surface,
                              ),
                            ),
                            child: Icon(
                              p.photos.isEmpty
                                  ? Icons.add_a_photo_rounded
                                  : Icons.edit_rounded,
                              size: 14,
                              color: colors.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      // The serif is for names, not for a phone number.
                      style: name.isEmpty
                          ? theme.textTheme.titleLarge
                          : theme.textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      p.job.trim().isEmpty ? where : '${p.job.trim()} · $where',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                    const SizedBox(height: AppSpace.sm),
                    InfoChip(
                      label: words.phoneVerified,
                      icon: Icons.check_rounded,
                      tone: InfoChipTone.success,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (state.status == MyProfileStatus.failure && failure != null) ...[
            const SizedBox(height: AppSpace.md),
            Text(profileFailureMessage(failure, context.l10n), style: muted),
            TextButton(
              key: const Key('me_retry'),
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () =>
                  context.read<MyProfileBloc>().add(const MyProfileRequested()),
              child: Text(context.l10n.common.retry),
            ),
          ],
        ],
      ),
    );
  }
}
