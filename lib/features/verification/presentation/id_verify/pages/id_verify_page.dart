import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/verification_strings.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/sheets/option_tile.dart';

import '../../../domain/entities/verification_entities.dart';
import '../../utils/verification_failure_message.dart';
import '../bloc/id_verify_bloc.dart';

/// Government ID, checked once by a person at Rasa — needed to host a stay.
class IdVerifyPage extends StatelessWidget {
  const IdVerifyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<IdVerifyBloc>()..add(const IdVerifyOpened()),
      child: const _IdVerifyView(),
    );
  }
}

class _IdVerifyView extends StatelessWidget {
  const _IdVerifyView();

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        iconTheme: const IconThemeData(color: AppColors.fg),
        title: Text(
          context.l10n.verification.idTitle,
          style: const TextStyle(
            color: AppColors.fg,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: MelaBackground(
        child: BlocBuilder<IdVerifyBloc, IdVerifyState>(
          builder: (context, state) {
            final bloc = context.read<IdVerifyBloc>();
            final words = context.l10n.verification;
            final failure = state.failure;
            if (state.status == IdVerifyStatus.loading ||
                state.status == IdVerifyStatus.initial) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              );
            }
            if (state.status == IdVerifyStatus.failure) {
              return ReloadWidget(
                errorMessage: failure == null
                    ? words.loadFailed
                    : verificationFailureMessage(failure, context.l10n),
                onReload: () => bloc.add(const IdVerifyOpened()),
              );
            }
            final id = state.verification.id;
            if (id.verified || id.pending) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                children: [
                  MelaCard(
                    key: Key(id.verified ? 'id_done' : 'id_pending'),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          id.verified
                              ? Icons.verified_user_rounded
                              : Icons.hourglass_top_rounded,
                          color: id.verified
                              ? AppColors.leaf
                              : AppColors.accent,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            id.verified ? words.idVerified : words.idPending,
                            style: const TextStyle(color: AppColors.fg),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
              children: [
                if (id.status == VerifyStatus.rejected)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      words.idRejected(id.reason),
                      style: const TextStyle(color: AppColors.danger),
                    ),
                  ),
                Text(words.idWhy, style: MelaText.muted(context)),
                const SizedBox(height: 14),
                Text(words.whichId, style: MelaText.h3(context)),
                const SizedBox(height: 6),
                for (final t in IdDocType.values)
                  OptionTile(
                    key: Key('id_type_${t.apiValue}'),
                    label: _docLabel(words, t),
                    selected: state.docType == t,
                    onTap: () => bloc.add(IdDocTypePicked(t)),
                  ),
                if (state.docType == IdDocType.aadhaarMasked)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      words.aadhaarMaskedTip,
                      style: MelaText.muted(context, size: 12),
                    ),
                  ),
                const SizedBox(height: 12),
                KeyedSubtree(
                  key: const Key('id_last4Field'),
                  child:
                      UniversalFormField(
                        fieldType: UFFType.text,
                        label: words.last4Label,
                        initialValue: state.last4,
                        onChanged: (v) =>
                            bloc.add(IdLast4Changed((v ?? '').toString())),
                      ).build(
                        textInputConfig: TextInputConfig(
                          hintText: words.last4Hint,
                          maxLength: 4,
                        ),
                      ),
                ),
                const SizedBox(height: 12),
                if (state.photoPath != null &&
                    !state.photoPath!.endsWith('.pdf'))
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(
                      File(state.photoPath!),
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: MelaButton(
                        key: const Key('id_camera'),
                        label: words.takePhoto,
                        icon: Icons.camera_alt_rounded,
                        style: MelaButtonStyle.line,
                        onPressed: () => _pick(context, ImageSource.camera),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: MelaButton(
                        key: const Key('id_gallery'),
                        label: words.fromGallery,
                        icon: Icons.photo_library_rounded,
                        style: MelaButtonStyle.line,
                        onPressed: () => _pick(context, ImageSource.gallery),
                      ),
                    ),
                  ],
                ),
                if (failure != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    verificationFailureMessage(failure, context.l10n),
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ],
                const SizedBox(height: 18),
                MelaButton(
                  key: const Key('id_submit'),
                  label: words.sendForChecking,
                  isLoading: state.busy,
                  onPressed: state.canSubmit
                      ? () => bloc.add(const IdSubmitted())
                      : null,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
