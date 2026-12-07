import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/spa_strings.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';

import '../../domain/entities/spa_detail.dart';

/// One therapist on the spa page: photo (or initial), name, gender and
/// experience, and what they're best at.
class TherapistCard extends StatelessWidget {
  const TherapistCard({super.key, required this.therapist, this.width = 150});

  final Therapist therapist;
  final double width;

  /// The words for the gender the spa listed; null for anything else.
  static String? _gender(SpaStrings words, String g) => switch (g) {
    'female' => words.female,
    'male' => words.male,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final words = context.l10n.spa;
    final t = therapist;
    final name = t.name.trim();
    final meta = [
      ?_gender(words, t.gender),
      if (t.experienceYears > 0) words.yearsExperience(t.experienceYears),
    ].join(' · ');

    return Container(
      width: width,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: t.photo.isNotEmpty
                ? ArtImage(url: t.photo, width: 44, height: 44, radius: 22)
                : CircleAvatar(
                    backgroundColor: scheme.surfaceContainerHighest,
                    child: Text(
                      name.isEmpty ? '?' : name[0].toUpperCase(),
                      style: text.titleMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.titleSmall?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (meta.isNotEmpty)
            Text(
              meta,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          if (t.specialities.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              t.specialities.take(3).join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(color: scheme.onSurface),
            ),
          ],
        ],
      ),
    );
  }
}
