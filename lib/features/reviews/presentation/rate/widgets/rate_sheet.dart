import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../../../domain/entities/review_entities.dart';
import '../../widgets/stars.dart';
import '../bloc/rate_bloc.dart';

/// Stars, tags and a few words. Pops with the saved review, or null.
class RateSheet extends StatelessWidget {
  const RateSheet({super.key, required this.title, this.subtitle = ''});
  final String title;
  final String subtitle;

  static Future<Review?> show(
    BuildContext context, {
    required ReviewTarget target,
    required String id,
    required String title,
    String subtitle = '',
  }) => showModalBottomSheet<Review>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (_) => BlocProvider(
      create: (_) => sl<RateBloc>()..add(RateStarted(target, id)),
      child: RateSheet(title: title, subtitle: subtitle),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RateBloc, RateState>(
      listenWhen: (a, b) => a.savedTick != b.savedTick && b.saved != null,
      listener: (context, s) => Navigator.of(context).pop(s.saved),
      builder: (context, s) {
        final bloc = context.read<RateBloc>();
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: MelaText.h3(context)),
                if (subtitle.isNotEmpty)
                  Text(subtitle, style: MelaText.muted(context, size: 12)),
                const SizedBox(height: 8),
                Center(
                  child: StarPicker(
                    rating: s.rating,
                    onChanged: (n) => bloc.add(RateStarred(n)),
                  ),
                ),
                Center(
                  child: Text(
                    starMeaning(s.rating),
                    key: const Key('rate_meaning'),
                    style: MelaText.muted(context),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in s.target.tags)
                      MelaChip(
                        key: Key('rate_tag_${t.slug}'),
                        label: t.label,
                        selected: s.tags.contains(t.slug),
                        onTap: () => bloc.add(RateTagToggled(t.slug)),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                KeyedSubtree(
                  key: const Key('rate_comment'),
                  child:
                      UniversalFormField(
                        fieldType: UFFType.text,
                        label: 'A few words (optional)',
                        initialValue: '',
                        onChanged: (v) =>
                            bloc.add(RateCommentChanged('${v ?? ''}')),
                      ).build(
                        textInputConfig: TextInputConfig(
                          hintText: switch (s.target) {
                            ReviewTarget.spaVisit =>
                              'How was the therapist, the room, the vibe?',
                            ReviewTarget.stay =>
                              'How was the place and the host?',
                            ReviewTarget.guest => 'How were they as guests?',
                          },
                          maxLines: 4,
                          maxLength: 1000,
                        ),
                      ),
                ),
                Text(
                  'Keep it about the visit — no phone numbers or links.',
                  style: MelaText.muted(context, size: 11),
                ),
                if (s.target.doubleBlind) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Your review stays hidden until the other side reviews '
                    'too, or 14 days pass — so nobody writes back in reply.',
                    key: const Key('rate_doubleBlind'),
                    style: MelaText.muted(context, size: 11),
                  ),
                ],
                if (s.failure != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    s.failure!.message,
                    key: const Key('rate_error'),
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ],
                const SizedBox(height: 14),
                MelaButton(
                  key: const Key('rate_submit'),
                  label: 'Send review',
                  isLoading: s.submitting,
                  onPressed: s.canSubmit
                      ? () => bloc.add(const RateSubmitted())
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
