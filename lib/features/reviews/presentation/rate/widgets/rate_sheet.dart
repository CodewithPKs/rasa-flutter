import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';
import 'package:rasa/features/spa/presentation/widgets/rich/pick_tile.dart';

import '../../../domain/entities/review_entities.dart';
import '../../utils/reviews_failure_message.dart';
import '../bloc/rate_bloc.dart';
import 'rate_header.dart';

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
    // Over the tab bar too.
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    clipBehavior: Clip.antiAlias,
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
        final theme = Theme.of(context);
        final muted = theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        );
        final failure = s.failure;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RateHeader(
                    title: title,
                    subtitle: subtitle,
                    rating: s.rating,
                    onRated: (n) => bloc.add(RateStarred(n)),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpace.page),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: AppSpace.sm,
                          runSpacing: AppSpace.sm,
                          children: [
                            for (final t in s.target.tags)
                              PickPill(
                                key: Key('rate_tag_${t.slug}'),
                                label: words.tag(t.slug),
                                selected: s.tags.contains(t.slug),
                                onTap: () => bloc.add(RateTagToggled(t.slug)),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpace.xl),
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
                                    ReviewTarget.spaVisit =>
                                      words.commentHintSpa,
                                    ReviewTarget.stay => words.commentHintStay,
                                    ReviewTarget.guest =>
                                      words.commentHintGuest,
                                  },
                                  minLines: 2,
                                  maxLines: 5,
                                  maxLength: 1000,
                                ),
                              ),
                        ),
                        const SizedBox(height: AppSpace.xs),
                        Text(words.commentRules, style: muted),
                        if (s.target.doubleBlind) ...[
                          const SizedBox(height: AppSpace.xs),
                          Text(
                            words.doubleBlindNote,
                            key: const Key('rate_doubleBlind'),
                            style: muted,
                          ),
                        ],
                        if (failure != null) ...[
                          const SizedBox(height: AppSpace.md),
                          Text(
                            reviewsFailureMessage(failure, context.l10n),
                            key: const Key('rate_error'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpace.xl),
                        PrimaryButton(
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
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
