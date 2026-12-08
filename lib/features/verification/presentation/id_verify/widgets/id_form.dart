import 'dart:io';

import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/choice_grid.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/verification_strings.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/utils/input_rules.dart';
import 'package:rasa/core/widgets/buttons/button_pair.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';

import '../../../domain/entities/verification_entities.dart';
import '../../utils/verification_failure_message.dart';
import '../bloc/id_verify_bloc.dart';
import 'id_card_preview.dart';

/// Which ID, its last 4 characters and a photo of it.
class IdForm extends StatelessWidget {
  const IdForm({super.key, required this.state});
  final IdVerifyState state;

  Future<void> _pick(BuildContext context, ImageSource source) async {
    final bloc = context.read<IdVerifyBloc>();
    final x = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1800,
      imageQuality: 85,
    );
    if (x != null) bloc.add(IdPhotoPicked(x.path));
  }

  /// The words for each kind of ID, in the app language.
  static String _docLabel(VerificationStrings words, IdDocType type) =>
      switch (type) {
        IdDocType.drivingLicence => words.docDrivingLicence,
        IdDocType.voterId => words.docVoterId,
        IdDocType.passport => words.docPassport,
        IdDocType.pan => words.docPanCard,
        IdDocType.aadhaarMasked => words.docAadhaarMasked,
      };

  static IconData _docIcon(IdDocType type) => switch (type) {
    IdDocType.drivingLicence => Icons.directions_car_outlined,
    IdDocType.voterId => Icons.how_to_vote_outlined,
    IdDocType.passport => Icons.flight_outlined,
    IdDocType.pan => Icons.credit_card_outlined,
    IdDocType.aadhaarMasked => Icons.fingerprint_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bloc = context.read<IdVerifyBloc>();
    final words = context.l10n.verification;
    final id = state.verification.id;
    final failure = state.failure;
    final path = state.photoPath;
    final docType = state.docType;
    final error = theme.textTheme.bodyMedium?.copyWith(color: colors.error);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.sm,
        AppSpace.page,
        AppSpace.xxl,
      ),
      children: [
        if (id.status == VerifyStatus.rejected) ...[
          Text(words.idRejected(id.reason), style: error),
          const SizedBox(height: AppSpace.lg),
        ],
        IdCardPreview(
          kind: docType == null ? null : _docLabel(words, docType),
          last4: state.last4,
          photoPath: path,
        ),
        const SizedBox(height: AppSpace.md),
        Text(
          words.idWhy,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpace.xl),
        Text(words.whichId, style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpace.md),
        ChoiceGrid(
          children: [
            for (final t in IdDocType.values)
              ChoiceTile(
                key: Key('id_type_${t.apiValue}'),
                icon: _docIcon(t),
                label: _docLabel(words, t),
                selected: docType == t,
                onTap: () => bloc.add(IdDocTypePicked(t)),
              ),
          ],
        ),
        if (state.docType == IdDocType.aadhaarMasked)
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.md),
            child: Text(
              words.aadhaarMaskedTip,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        const SizedBox(height: AppSpace.xl),
        Text(words.last4Label, style: theme.textTheme.labelLarge),
        const SizedBox(height: AppSpace.sm),
        KeyedSubtree(
          key: const Key('id_last4Field'),
          child:
              UniversalFormField(
                fieldType: UFFType.text,
                label: '',
                initialValue: state.last4,
                onChanged: (v) =>
                    bloc.add(IdLast4Changed((v ?? '').toString())),
              ).build(
                textInputConfig: TextInputConfig(
                  hintText: words.last4Hint,
                  maxLength: 4,
                  inputFormatters: [
                    state.docType == IdDocType.aadhaarMasked
                        ? InputRules.digits
                        : InputRules.lettersAndDigits,
                  ],
                  // Also when the kind of ID changes after typing.
                  errorText: state.last4.length == 4 && !state.last4Ok
                      ? words.last4DigitsOnly
                      : null,
                  showCounter: false,
                ),
              ),
        ),
        const SizedBox(height: AppSpace.xl),
        if (path != null && !path.endsWith('.pdf')) ...[
          ClipRRect(
            borderRadius: AppRadius.mdAll,
            child: Image.file(File(path), height: 200, fit: BoxFit.cover),
          ),
          const SizedBox(height: AppSpace.md),
        ],
        ButtonPair(
          children: [
            SecondaryButton(
              key: const Key('id_camera'),
              label: words.takePhoto,
              leadingIcon: Icons.photo_camera_outlined,
              onPressed: () => _pick(context, ImageSource.camera),
            ),
            SecondaryButton(
              key: const Key('id_gallery'),
              label: words.fromGallery,
              leadingIcon: Icons.photo_library_outlined,
              onPressed: () => _pick(context, ImageSource.gallery),
            ),
          ],
        ),
        if (failure != null) ...[
          const SizedBox(height: AppSpace.lg),
          Text(verificationFailureMessage(failure, context.l10n), style: error),
        ],
      ],
    );
  }
}
