import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/heat_ring.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';
import 'package:rasa/core/widgets/sticky_action_bar.dart';
import 'package:rasa/core/widgets/form_helper/form_parts.dart';
import 'package:rasa/features/verification/presentation/verify/pages/verify_page.dart';

import '../../../domain/entities/stay_entities.dart';
import 'package:rasa/core/widgets/buttons/button_pair.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/web/app_only.dart';
import '../../widgets/stay_words.dart';
import '../../widgets/stays_failure_message.dart';
import '../bloc/listing_editor_bloc.dart';
import '../widgets/editor_parts.dart';
import '../widgets/editor_photos.dart';
import '../widgets/editor_place.dart';
import '../widgets/editor_terms.dart';

/// Create or edit a home listing, then publish it.
class ListingEditorPage extends StatelessWidget {
  const ListingEditorPage({
    super.key,
    this.listing,
    this.fresh = const StayDraft(),
  });
  final HostListing? listing;
  final StayDraft fresh;

  @override
  Widget build(BuildContext context) {
    // The website leaves this to the phone app.
    if (context.inBrowser) return const AppOnlyPage(feature: AppOnly.stays);
    return BlocProvider(
      create: (_) =>
          sl<ListingEditorBloc>()
            ..add(EditorStarted(listing: listing, fresh: fresh)),
      child: _EditorView(stayId: listing?.id),
    );
  }
}

class _EditorView extends StatefulWidget {
  const _EditorView({required this.stayId});

  /// The listing being edited; null for a new one.
  final String? stayId;

  @override
  State<_EditorView> createState() => _EditorViewState();
}

class _EditorViewState extends State<_EditorView> {
  /// The host's promise that nobody is filmed; asked each time.
  bool _noCameras = false;

  /// The snackbar line for [s.notice].
  String _noticeText(BuildContext context, ListingEditorState s) {
    final words = context.l10n.stays;
    String failure() => staysFailureMessage(
      context.l10n,
      s.noticeFailure,
      fallback: context.l10n.common.somethingBroke,
    );
    return switch (s.notice!) {
      ListingEditorNotice.missingDetails => words.addMissing(s.draft.missing),
      ListingEditorNotice.photoFailed => words.photoUploadFailed(failure()),
      ListingEditorNotice.noLocation => words.noLocation,
      ListingEditorNotice.failed => failure(),
      ListingEditorNotice.calendarUpdated => words.calendarUpdated,
      ListingEditorNotice.saved => words.saved,
      ListingEditorNotice.live => words.liveNow,
      ListingEditorNotice.inReview => words.savedInReview,
    };
  }

  Future<void> _askToVerify(BuildContext context) async {
    final words = context.l10n.stays;
    final navigator = Navigator.of(context);
    final go = await AppInfoSheet.show(
      context,
      title: words.verifyToGoLive,
      icon: Icons.verified_user_outlined,
      message: words.verifyToGoLiveBody,
      actionLabel: words.startWithSelfie,
    );
    if (go) {
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const VerifyPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    return MultiBlocListener(
      listeners: [
        BlocListener<ListingEditorBloc, ListingEditorState>(
          listenWhen: (a, b) => a.tick != b.tick && b.notice != null,
          listener: (context, s) => ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(_noticeText(context, s)))),
        ),
        BlocListener<ListingEditorBloc, ListingEditorState>(
          listenWhen: (a, b) => a.verifyTick != b.verifyTick,
          listener: (context, _) => _askToVerify(context),
        ),
      ],
      child: Scaffold(
        body: BlocBuilder<ListingEditorBloc, ListingEditorState>(
          builder: (context, s) => Column(
            children: [
              PageHeader(
                title: s.isNew && widget.stayId == null
                    ? words.newListing
                    : words.editListing,
                onBack: () => Navigator.of(context).maybePop(),
                trailing: _Progress(missing: s.draft.missing.length),
              ),
              // A field keeps the text it was first built with, so the form
              // waits for the listing's own words.
              if (widget.stayId == null || s.stayId != null) ...[
                Expanded(child: _form(context, s)),
                _actions(context, s),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _form(BuildContext context, ListingEditorState s) {
    final words = context.l10n.stays;
    final theme = Theme.of(context);
    final d = s.draft;
    void set(StayDraft next) =>
        context.read<ListingEditorBloc>().add(DraftChanged(next));
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.sm,
        AppSpace.page,
        AppSpace.xl,
      ),
      children: [
        if (s.moderationNote.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.xl),
            child: Text(
              s.moderationNote,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTones.of(context).warning,
              ),
            ),
          ),
        EditorPhotos(photos: d.photos, uploading: s.uploading),
        EditorBasics(draft: d, onChanged: set),
        EditorWhere(state: s, onChanged: set),
        EditorSpace(draft: d, onChanged: set),
        EditorPrice(draft: d, onChanged: set),
        EditorAmenities(draft: d, onChanged: set),
        EditorRules(draft: d, onChanged: set),
        EditorBooking(draft: d, onChanged: set),
        EditorSection(
          icon: Icons.assignment_rounded,
          title: words.registrationTitle,
          hint: words.registrationHint,
          children: [
            LabelledTextField(
              key: const Key('editor_registration'),
              label: words.registrationNumber,
              value: d.registrationNo,
              maxLength: 60,
              onChanged: (v) => set(d.copyWith(registrationNo: v)),
            ),
          ],
        ),
        if (!s.isNew) EditorBlockedNights(blocked: s.blockedDates),
        AppCard(
          padding: EdgeInsets.zero,
          child: CheckboxListTile(
            key: const Key('editor_noCameras'),
            contentPadding: const EdgeInsets.all(AppSpace.md),
            secondary: const FireTile(icon: Icons.videocam_off_rounded),
            value: _noCameras,
            onChanged: (v) => setState(() => _noCameras = v ?? false),
            title: Text(words.noCameras, style: theme.textTheme.titleSmall),
            subtitle: EditorNote(words.noCamerasHint),
          ),
        ),
      ],
    );
  }

  Widget _actions(BuildContext context, ListingEditorState s) {
    final words = context.l10n.stays;
    final bloc = context.read<ListingEditorBloc>();
    final live = s.status == StayListingStatus.live;
    final VoidCallback? save = s.uploading > 0
        ? null
        : () => bloc.add(const EditorSavePressed());
    if (live) {
      return StickyActionBar(
        action: PrimaryButton(
          key: const Key('editor_save'),
          label: words.saveChanges,
          isLoading: s.busy,
          onPressed: save,
        ),
      );
    }
    return StickyActionBar(
      action: ButtonPair(
        minWidth: 120,
        children: [
          SecondaryButton(
            key: const Key('editor_save'),
            label: words.saveDraft,
            isLoading: s.busy,
            onPressed: save,
          ),
          PrimaryButton(
            key: const Key('editor_publish'),
            label: words.publish,
            isLoading: s.busy,
            onPressed: _noCameras && s.uploading == 0
                ? () => bloc.add(const EditorPublishPressed())
                : null,
          ),
        ],
      ),
    );
  }
}

/// How much of what a listing must say is there, closing as the host types.
class _Progress extends StatelessWidget {
  const _Progress({required this.missing});

  final int missing;

  @override
  Widget build(BuildContext context) {
    final all = StayDraftGap.values.length;
    final theme = Theme.of(context);
    return HeatRing(
      size: 48,
      stroke: 4,
      gap: 2,
      value: (all - missing) / all,
      child: Center(
        child: missing == 0
            ? Icon(
                Icons.check_rounded,
                size: 22,
                color: AppTones.of(context).accentText,
              )
            : Text(
                '${all - missing}/$all',
                textScaler: TextScaler.noScaling,
                style: theme.textTheme.labelLarge,
              ),
      ),
    );
  }
}
