import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/app_network_image.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';
import 'package:rasa/core/widgets/sheets/option_tile.dart';
import 'package:rasa/features/location/presentation/widgets/city_list.dart';
import 'package:rasa/features/verification/presentation/verify/pages/verify_page.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../widgets/stay_format.dart';
import '../../widgets/stay_words.dart';
import '../../widgets/stays_failure_message.dart';
import '../bloc/listing_editor_bloc.dart';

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
    return BlocProvider(
      create: (_) =>
          sl<ListingEditorBloc>()
            ..add(EditorStarted(listing: listing, fresh: fresh)),
      child: const _EditorView(),
    );
  }
}

class _EditorView extends StatefulWidget {
  const _EditorView();
  @override
  State<_EditorView> createState() => _EditorViewState();
}

class _EditorViewState extends State<_EditorView> {
  bool _noCameras = false;

  ListingEditorBloc get _bloc => context.read<ListingEditorBloc>();
  void _set(StayDraft d) => _bloc.add(DraftChanged(d));

  Future<void> _addPhotos() async {
    final files = await ImagePicker().pickMultiImage(
      maxWidth: 1600,
      imageQuality: 82,
    );
    for (final f in files) {
      final bytes = await f.readAsBytes();
      final lower = f.path.toLowerCase();
      final type = lower.endsWith('.png')
          ? 'image/png'
          : lower.endsWith('.webp')
          ? 'image/webp'
          : 'image/jpeg';
      if (!mounted) return;
      _bloc.add(PhotoPicked(bytes, type));
    }
  }

  Future<void> _blockDates(List<NightRange> current) async {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: start,
      lastDate: start.add(const Duration(days: 365)),
      helpText: context.l10n.stays.notHostingNights,
      saveText: context.l10n.stays.block,
    );
    if (picked == null || !picked.end.isAfter(picked.start)) return;
    _bloc.add(
      BlockedDatesChanged([
        ...current,
        NightRange(from: isoDay(picked.start), to: isoDay(picked.end)),
      ]),
    );
  }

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
          listener: (context, s) async {
            final navigator = Navigator.of(context);
            final go = await AppInfoSheet.show(
              context,
              title: words.verifyToGoLive,
              icon: Icons.verified_user_rounded,
              message: words.verifyToGoLiveBody,
              actionLabel: words.startWithSelfie,
            );
            if (go) {
              navigator.push(
                MaterialPageRoute(builder: (_) => const VerifyPage()),
              );
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          iconTheme: const IconThemeData(color: AppColors.fg),
          title: BlocSelector<ListingEditorBloc, ListingEditorState, bool>(
            selector: (s) => s.isNew,
            builder: (_, isNew) => Text(
              isNew ? words.newListing : words.editListing,
              style: const TextStyle(
                color: AppColors.fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        body: MelaBackground(
          child: BlocBuilder<ListingEditorBloc, ListingEditorState>(
            builder: (context, s) => Column(
              children: [
                Expanded(child: _form(context, s)),
                _actions(context, s),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children, {String? sub}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: MelaCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: MelaText.h3(context)),
              if (sub != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(sub, style: MelaText.muted(context, size: 12)),
                ),
              const SizedBox(height: 10),
              ...children,
            ],
          ),
        ),
      );

  Widget _text(
    String key,
    String label,
    String value,
    ValueChanged<String> onChanged, {
    String hint = '',
    int maxLines = 1,
    int? maxLength,
    TextInputType? type,
    List<TextInputFormatter>? formatters,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: KeyedSubtree(
      key: Key('editor_$key'),
      child:
          UniversalFormField(
            fieldType: UFFType.text,
            label: label,
            withTitle: true,
            initialValue: value,
            onChanged: (v) => onChanged('${v ?? ''}'),
          ).build(
            textInputConfig: TextInputConfig(
              hintText: hint,
              maxLines: maxLines,
              maxLength: maxLength,
              textInputType: type,
              inputFormatters: formatters,
            ),
          ),
    ),
  );

  Widget _stepper(
    String label,
    int value,
    int min,
    int max,
    ValueChanged<int> on,
  ) => Row(
    children: [
      Expanded(
        child: Text(label, style: const TextStyle(color: AppColors.fg)),
      ),
      IconButton(
        tooltip: context.l10n.stays.less,
        icon: const Icon(Icons.remove_circle_outline, color: AppColors.muted),
        onPressed: value > min ? () => on(value - 1) : null,
      ),
      SizedBox(
        width: 28,
        child: Text(
          '$value',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.fg,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      IconButton(
        tooltip: context.l10n.stays.more,
        icon: const Icon(Icons.add_circle_outline, color: AppColors.muted),
        onPressed: value < max ? () => on(value + 1) : null,
      ),
    ],
  );

  Widget _switch(
    String key,
    String label,
    bool value,
    ValueChanged<bool> on, {
    String? sub,
  }) => SwitchListTile(
    key: Key('editor_$key'),
    contentPadding: EdgeInsets.zero,
    value: value,
    activeThumbColor: AppColors.accentInk,
    activeTrackColor: AppColors.accent,
    onChanged: on,
    title: Text(label, style: const TextStyle(color: AppColors.fg)),
    subtitle: sub == null
        ? null
        : Text(sub, style: MelaText.muted(context, size: 12)),
  );

  Widget _form(BuildContext context, ListingEditorState s) {
    final words = context.l10n.stays;
    final d = s.draft;
    final rupees = d.pricePerNightMinor ~/ 100;
    final earn = (d.pricePerNightMinor * 0.85 / 100).round();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        if (s.moderationNote.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              s.moderationNote,
              style: const TextStyle(color: AppColors.accent),
            ),
          ),
        _section(words.photosTitle, sub: words.photosHint, [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final url in d.photos)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AppNetworkImage(url: url, width: 96, height: 96),
                    ),
                    Positioned(
                      right: 2,
                      top: 2,
                      child: GestureDetector(
                        onTap: () => _bloc.add(PhotoRemoved(url)),
                        child: const CircleAvatar(
                          radius: 12,
                          backgroundColor: Color(0xAA000000),
                          child: Icon(
                            Icons.close_rounded,
                            size: 14,
                            color: AppColors.fg,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              for (var i = 0; i < s.uploading; i++)
                const SizedBox(
                  width: 96,
                  height: 96,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  ),
                ),
              if (d.photos.length + s.uploading < kMaxStayPhotos)
                GestureDetector(
                  key: const Key('editor_addPhotos'),
                  onTap: _addPhotos,
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: AppColors.surface2,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: const Icon(
                      Icons.add_a_photo_rounded,
                      color: AppColors.accent,
                    ),
                  ),
                ),
            ],
          ),
        ]),
        _section(words.basicsTitle, [
          _text(
            'title',
            words.titleLabel,
            d.title,
            (v) => _set(d.copyWith(title: v)),
            hint: words.titleHint,
            maxLength: 80,
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final k in StayKind.values)
                MelaChip(
                  key: Key('editor_kind_${k.apiValue}'),
                  label: words.kind(k),
                  selected: d.kind == k,
                  onTap: () => _set(d.copyWith(kind: k)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _text(
            'description',
            words.describeLabel,
            d.description,
            (v) => _set(d.copyWith(description: v)),
            hint: words.describeHint,
            maxLines: 4,
            maxLength: 2000,
          ),
        ]),
        _section(words.whereTitle, sub: words.whereHint, [
          GestureDetector(
            key: const Key('editor_city'),
            onTap: () async {
              final c = await showCityPicker(context, current: d.city);
              if (c == null) return;
              // A new city moves the pin to its centre until GPS sets it.
              _set(d.copyWith(city: c.name, lat: c.lat, lng: c.lng));
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_city_rounded,
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      d.city.isEmpty ? words.pickTheCity : d.city,
                      style: const TextStyle(
                        color: AppColors.fg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Icon(Icons.expand_more_rounded, color: AppColors.muted),
                ],
              ),
            ),
          ),
          _text(
            'area',
            words.areaLabel,
            d.area,
            (v) => _set(d.copyWith(area: v)),
            hint: words.areaHint,
            maxLength: 80,
          ),
          _text(
            'address',
            words.addressLabel,
            d.addressLine,
            (v) => _set(d.copyWith(addressLine: v)),
            hint: words.addressHint,
            maxLines: 2,
            maxLength: 300,
          ),
          _text(
            'landmark',
            words.landmarkLabel,
            d.landmark,
            (v) => _set(d.copyWith(landmark: v)),
            maxLength: 120,
          ),
          MelaButton(
            key: const Key('editor_useGps'),
            label: s.pinnedByGps ? words.pinnedWithGps : words.pinWithGps,
            icon: Icons.my_location_rounded,
            style: MelaButtonStyle.line,
            isLoading: s.locating,
            onPressed: () => _bloc.add(const UseMyLocationPressed()),
          ),
          if (!s.pinnedByGps && d.lat != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                words.usingCityCentre,
                style: MelaText.muted(context, size: 11),
              ),
            ),
        ]),
        _section(words.spaceTitle, [
          _stepper(
            words.guestsLabel,
            d.maxGuests,
            1,
            16,
            (v) => _set(d.copyWith(maxGuests: v)),
          ),
          _stepper(
            words.bedroomsLabel,
            d.bedrooms,
            0,
            20,
            (v) => _set(d.copyWith(bedrooms: v)),
          ),
          _stepper(
            words.bedsLabel,
            d.beds,
            1,
            30,
            (v) => _set(d.copyWith(beds: v)),
          ),
          _stepper(
            words.bathroomsLabel,
            d.bathrooms,
            0,
            20,
            (v) => _set(d.copyWith(bathrooms: v)),
          ),
        ]),
        _section(words.priceTitle, [
          _text(
            'price',
            words.priceLabel,
            rupees == 0 ? '' : '$rupees',
            (v) => _set(
              d.copyWith(pricePerNightMinor: (int.tryParse(v) ?? 0) * 100),
            ),
            hint: words.priceHint,
            type: TextInputType.number,
            formatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          _text(
            'cleaning',
            words.cleaningFeeLabel,
            d.cleaningFeeMinor == 0 ? '' : '${d.cleaningFeeMinor ~/ 100}',
            (v) => _set(
              d.copyWith(cleaningFeeMinor: (int.tryParse(v) ?? 0) * 100),
            ),
            type: TextInputType.number,
            formatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          if (d.pricePerNightMinor > 0)
            Text(
              words.youEarnAbout(inr(earn * 100)),
              style: MelaText.muted(context, size: 12),
            ),
        ]),
        _section(words.amenitiesTitle, [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // The listing saves each amenity's apiValue, the same in every
              // language; only the chip's words follow the app language.
              for (final a in StayAmenity.values)
                MelaChip(
                  label: words.amenity(a),
                  selected: d.amenities.contains(a.apiValue),
                  onTap: () => _set(
                    d.copyWith(
                      amenities: d.amenities.contains(a.apiValue)
                          ? (List.of(d.amenities)..remove(a.apiValue))
                          : [...d.amenities, a.apiValue],
                    ),
                  ),
                ),
            ],
          ),
        ]),
        _section(words.houseRules, [
          _switch(
            'couple',
            words.couplesWelcome,
            d.rules.coupleFriendly,
            (v) => _set(d.copyWith(rules: d.rules.copyWith(coupleFriendly: v))),
            sub: words.couplesWelcomeHint,
          ),
          _switch(
            'localIds',
            words.localIdsAccepted,
            d.rules.localIdsAccepted,
            (v) =>
                _set(d.copyWith(rules: d.rules.copyWith(localIdsAccepted: v))),
          ),
          _switch(
            'smoking',
            words.smokingAllowed,
            d.rules.smokingAllowed,
            (v) => _set(d.copyWith(rules: d.rules.copyWith(smokingAllowed: v))),
          ),
          _switch(
            'pets',
            words.petsWelcome,
            d.rules.petsAllowed,
            (v) => _set(d.copyWith(rules: d.rules.copyWith(petsAllowed: v))),
          ),
          const SizedBox(height: 6),
          Text(words.checkInFrom, style: MelaText.muted(context, size: 12)),
          Wrap(
            spacing: 8,
            children: [
              for (final t in const ['12:00', '14:00', '16:00'])
                MelaChip(
                  label: clock12(t),
                  selected: d.rules.checkInFrom == t,
                  onTap: () =>
                      _set(d.copyWith(rules: d.rules.copyWith(checkInFrom: t))),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(words.checkOutBy, style: MelaText.muted(context, size: 12)),
          Wrap(
            spacing: 8,
            children: [
              for (final t in const ['10:00', '11:00', '12:00'])
                MelaChip(
                  label: clock12(t),
                  selected: d.rules.checkOutBy == t,
                  onTap: () =>
                      _set(d.copyWith(rules: d.rules.copyWith(checkOutBy: t))),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _text(
            'extraRules',
            words.extraRulesLabel,
            d.rules.extra,
            (v) => _set(d.copyWith(rules: d.rules.copyWith(extra: v))),
            hint: words.extraRulesHint,
            maxLines: 2,
            maxLength: 600,
          ),
          Text(words.alwaysRules, style: MelaText.muted(context, size: 11)),
        ]),
        _section(words.bookingTitle, [
          _stepper(
            words.minNights,
            d.minNights,
            1,
            30,
            (v) => _set(d.copyWith(minNights: v)),
          ),
          _stepper(
            words.maxNights,
            d.maxNights,
            1,
            90,
            (v) => _set(d.copyWith(maxNights: v)),
          ),
          _switch(
            'instant',
            words.instantBook,
            d.instantBook,
            (v) => _set(d.copyWith(instantBook: v)),
            sub: d.instantBook ? words.instantBookOn : words.instantBookOff,
          ),
          const SizedBox(height: 6),
          Text(
            words.cancellationPolicy,
            style: MelaText.muted(context, size: 12),
          ),
          for (final p in CancellationPolicyKind.values)
            OptionTile(
              key: Key('editor_policy_${p.apiValue}'),
              label: words.policyName(p),
              subtitle: words.policyLine(p),
              selected: d.cancellationPolicy == p,
              onTap: () => _set(d.copyWith(cancellationPolicy: p)),
            ),
        ]),
        _section(words.registrationTitle, sub: words.registrationHint, [
          _text(
            'registration',
            words.registrationNumber,
            d.registrationNo,
            (v) => _set(d.copyWith(registrationNo: v)),
            maxLength: 60,
          ),
        ]),
        if (!s.isNew)
          _section(words.blockedNightsTitle, sub: words.blockedNightsHint, [
            for (final r in s.blockedDates)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      words.stayRange(r.from, r.to),
                      style: const TextStyle(color: AppColors.fg),
                    ),
                  ),
                  IconButton(
                    tooltip: words.unblock,
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.muted,
                    ),
                    onPressed: () => _bloc.add(
                      BlockedDatesChanged(
                        s.blockedDates.where((x) => x != r).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            MelaButton(
              key: const Key('editor_blockDates'),
              label: words.blockNights,
              icon: Icons.event_busy_rounded,
              style: MelaButtonStyle.line,
              onPressed: () => _blockDates(s.blockedDates),
            ),
          ]),
        CheckboxListTile(
          key: const Key('editor_noCameras'),
          contentPadding: EdgeInsets.zero,
          value: _noCameras,
          activeColor: AppColors.accent,
          onChanged: (v) => setState(() => _noCameras = v ?? false),
          title: Text(
            words.noCameras,
            style: const TextStyle(
              color: AppColors.fg,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            words.noCamerasHint,
            style: MelaText.muted(context, size: 12),
          ),
        ),
      ],
    );
  }

  Widget _actions(BuildContext context, ListingEditorState s) {
    final words = context.l10n.stays;
    final live = s.status == StayListingStatus.live;
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        10 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: MelaButton(
              key: const Key('editor_save'),
              label: live ? words.saveChanges : words.saveDraft,
              style: MelaButtonStyle.line,
              isLoading: s.busy && !live,
              onPressed: s.uploading > 0
                  ? null
                  : () => _bloc.add(const EditorSavePressed()),
            ),
          ),
          if (!live) ...[
            const SizedBox(width: 10),
            Expanded(
              child: MelaButton(
                key: const Key('editor_publish'),
                label: words.publish,
                isLoading: s.busy,
                onPressed: _noCameras && s.uploading == 0
                    ? () => _bloc.add(const EditorPublishPressed())
                    : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
