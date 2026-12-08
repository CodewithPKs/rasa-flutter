import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/utils/input_rules.dart';
import 'package:rasa/core/widgets/form_helper/decorator/field_decorator.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';

import '../bloc/profile_builder_bloc.dart';
import '../builder_catalogue.dart';
import 'builder_card_preview.dart';
import 'builder_chip.dart';
import 'builder_step.dart';

/// Step 1: name, birthday (18+), gender and who to show.
class BasicsStep extends StatelessWidget {
  const BasicsStep({super.key});

  Future<void> _pickDob(BuildContext context, DateTime? current) async {
    final now = DateTime.now();
    final adult = DateTime(now.year - 18, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime(now.year - 22, now.month, now.day),
      firstDate: DateTime(now.year - 80),
      lastDate: adult,
      helpText: context.l10n.profile.birthdayPickerTitle,
    );
    if (picked != null && context.mounted) {
      context.read<ProfileBuilderBloc>().add(BuilderDobChanged(picked));
    }
  }

  static bool _sameSet(List<String> a, List<String> b) =>
      a.length == b.length && a.toSet().containsAll(b);

  @override
  Widget build(BuildContext context) {
    final d = context.select((ProfileBuilderBloc b) => b.state.draft);
    final bloc = context.read<ProfileBuilderBloc>();
    final words = context.l10n.profile;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final dob = d.dob;
    return BuilderStep(
      title: words.basicsTitle,
      hint: words.basicsHint,
      aside: const BuilderCardPreview(),
      children: [
        BuilderPart(
          label: words.nameLabel,
          icon: Icons.badge_rounded,
          child:
              UniversalFormField(
                fieldType: UFFType.text,
                label: '',
                initialValue: d.name,
                validator: (v) => (v ?? '').trim().isEmpty
                    ? context.l10n.common.required
                    : null,
                onChanged: (v) =>
                    bloc.add(BuilderNameChanged((v ?? '').toString())),
              ).build(
                textInputConfig: TextInputConfig(
                  hintText: words.nameHint,
                  maxLength: 40,
                  autovalidateMode: AutovalidateMode.onUnfocus,
                  textInputType: TextInputType.name,
                  inputFormatters: [InputRules.name],
                  showCounter: false,
                ),
              ),
        ),
        BuilderPart(
          label: words.birthdayLabel,
          icon: Icons.cake_rounded,
          // Not the date field: this picker only offers 18+ birthdays.
          child: Semantics(
            button: true,
            child: InkWell(
              key: const Key('builder_dob'),
              borderRadius: AppRadius.mdAll,
              onTap: () => _pickDob(context, dob),
              child: InputDecorator(
                decoration: FieldDecorator(context, label: '').copyWith(
                  suffixIcon: Icon(
                    Icons.calendar_today_outlined,
                    size: 20,
                    color: muted,
                  ),
                ),
                child: Text(
                  dob == null
                      ? words.pickBirthday
                      : words.birthdayWithAge(
                          '${dob.day}/${dob.month}/${dob.year}',
                          d.age ?? 0,
                        ),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: dob == null ? muted : null,
                  ),
                ),
              ),
            ),
          ),
        ),
        BuilderPart(
          label: words.iAm,
          icon: Icons.person_rounded,
          child: Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (final g in kGenders)
                BuilderChip(
                  label: genderLabel(words, g),
                  selected: d.gender == g,
                  onTap: () => bloc.add(BuilderGenderChanged(g)),
                ),
            ],
          ),
        ),
        BuilderPart(
          label: words.showMe,
          icon: Icons.favorite_rounded,
          child: Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (final e in kShowMe.entries)
                BuilderChip(
                  label: showMeLabel(words, e.key),
                  selected: _sameSet(d.showMe, e.value),
                  onTap: () => bloc.add(BuilderShowMeChanged(e.value)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
