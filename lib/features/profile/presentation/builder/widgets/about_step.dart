import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/widgets/form_helper/decorator/field_decorator.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';

import '../bloc/profile_builder_bloc.dart';
import 'builder_card_preview.dart';
import 'builder_step.dart';

/// Step 3: a bio and, if you like, what you do.
class AboutStep extends StatelessWidget {
  const AboutStep({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProfileBuilderBloc>();
    final words = context.l10n.profile;
    return BuilderStep(
      title: words.aboutTitle,
      hint: words.aboutHint,
      aside: const BuilderCardPreview(),
      children: [
        BuilderPart(
          label: words.bioLabel,
          icon: Icons.format_quote_rounded,
          child:
              UniversalFormField(
                fieldType: UFFType.text,
                label: '',
                initialValue: bloc.state.draft.bio,
                onChanged: (v) =>
                    bloc.add(BuilderBioChanged((v ?? '').toString())),
              ).build(
                textInputConfig: TextInputConfig(
                  maxLength: 500,
                  minLines: 4,
                  maxLines: 6,
                  // The example bio needs more than the usual one line.
                  decorator: FieldDecorator(
                    context,
                    label: '',
                    hintText: words.bioHint,
                  ).copyWith(hintMaxLines: 4),
                ),
              ),
        ),
        BuilderPart(
          label: words.jobLabel,
          icon: Icons.work_rounded,
          child:
              UniversalFormField(
                fieldType: UFFType.text,
                label: '',
                initialValue: bloc.state.draft.job,
                onChanged: (v) =>
                    bloc.add(BuilderJobChanged((v ?? '').toString())),
              ).build(
                textInputConfig: TextInputConfig(
                  hintText: words.jobHint,
                  maxLength: 60,
                  showCounter: false,
                ),
              ),
        ),
      ],
    );
  }
}
