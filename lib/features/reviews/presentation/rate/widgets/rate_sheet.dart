import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../../../domain/entities/review_entities.dart';
import '../../utils/reviews_failure_message.dart';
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
        final words = context.l10n.reviews;
        final failure = s.failure;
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
                    words.starMeaning(s.rating),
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
                        label: words.tag(t.slug),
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
                        label: words.commentLabel,
                        initialValue: '',
                        onChanged: (v) =>
                            bloc.add(RateCommentChanged('${v ?? ''}')),
                      ).build(
                        textInputConfig: TextInputConfig(
                          hintText: switch (s.target) {
                            ReviewTarget.spaVisit => words.commentHintSpa,
                            ReviewTarget.stay => words.commentHintStay,
                            ReviewTarget.guest => words.commentHintGuest,
                          },
                          maxLines: 4,
                          maxLength: 1000,
                        ),
                      ),
                ),
                Text(
                  words.commentRules,
                  style: MelaText.muted(context, size: 11),
                ),
                if (s.target.doubleBlind) ...[
                  const SizedBox(height: 4),
                  Text(
                    words.doubleBlindNote,
                    key: const Key('rate_doubleBlind'),
                    style: MelaText.muted(context, size: 11),
                  ),
                ],
                if (failure != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    reviewsFailureMessage(failure, context.l10n),
                    key: const Key('rate_error'),
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ],
                const SizedBox(height: 14),
                MelaButton(
                  key: const Key('rate_submit'),
                  label: words.send,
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
