import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/form_helper/form_parts.dart';
import 'package:rasa/features/location/presentation/widgets/city_list.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../widgets/stay_words.dart';
import '../bloc/listing_editor_bloc.dart';
import 'editor_parts.dart';

/// What the place is called, what guests get and how it is described.
class EditorBasics extends StatelessWidget {
  const EditorBasics({super.key, required this.draft, required this.onChanged});

  final StayDraft draft;
  final ValueChanged<StayDraft> onChanged;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final d = draft;
    return EditorSection(
      icon: Icons.home_rounded,
      title: words.basicsTitle,
      children: [
        LabelledTextField(
          key: const Key('editor_title'),
          label: words.titleLabel,
          hint: words.titleHint,
          value: d.title,
          validator: (v) =>
              v.trim().length < 3 ? context.l10n.common.tooShort(3) : null,
          maxLength: 80,
          onChanged: (v) => onChanged(d.copyWith(title: v)),
        ),
        EditorChips(
          label: words.kindTitle,
          options: StayKind.values,
          labelOf: words.kind,
          keyOf: (k) => Key('editor_kind_${k.apiValue}'),
          isPicked: (k) => d.kind == k,
          onPicked: (k) => onChanged(d.copyWith(kind: k)),
        ),
        LabelledTextField(
          key: const Key('editor_description'),
          label: words.describeLabel,
          hint: words.describeHint,
          value: d.description,
          maxLines: 4,
          maxLength: 2000,
          onChanged: (v) => onChanged(d.copyWith(description: v)),
        ),
      ],
    );
  }
}

/// The city and area guests see, and the address they get once booked.
class EditorWhere extends StatelessWidget {
  const EditorWhere({super.key, required this.state, required this.onChanged});

  final ListingEditorState state;
  final ValueChanged<StayDraft> onChanged;

  Future<void> _pickCity(BuildContext context) async {
    final c = await showCityPicker(context, current: state.draft.city);
    if (c == null) return;
    // A new city moves the pin to its centre until GPS sets it.
    onChanged(state.draft.copyWith(city: c.name, lat: c.lat, lng: c.lng));
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final d = state.draft;
    return EditorSection(
      icon: Icons.place_rounded,
      title: words.whereTitle,
      hint: words.whereHint,
      children: [
        PickerField(
          key: const Key('editor_city'),
          label: words.cityLabel,
          icon: Icons.location_city_outlined,
          placeholder: words.pickTheCity,
          value: d.city,
          onTap: () => _pickCity(context),
        ),
        LabelledTextField(
          key: const Key('editor_area'),
          label: words.areaLabel,
          hint: words.areaHint,
          value: d.area,
          validator: (v) =>
              v.trim().isEmpty ? context.l10n.common.required : null,
          maxLength: 80,
          onChanged: (v) => onChanged(d.copyWith(area: v)),
        ),
        LabelledTextField(
          key: const Key('editor_address'),
          label: words.addressLabel,
          hint: words.addressHint,
          value: d.addressLine,
          validator: (v) =>
              v.trim().isEmpty ? context.l10n.common.required : null,
          maxLines: 2,
          maxLength: 300,
          onChanged: (v) => onChanged(d.copyWith(addressLine: v)),
        ),
        LabelledTextField(
          key: const Key('editor_landmark'),
          label: words.landmarkLabel,
          value: d.landmark,
          maxLength: 120,
          onChanged: (v) => onChanged(d.copyWith(landmark: v)),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SecondaryButton(
              key: const Key('editor_useGps'),
              label: state.pinnedByGps ? words.pinAgain : words.pinWithGps,
              leadingIcon: Icons.my_location_rounded,
              isLoading: state.locating,
              onPressed: () => context.read<ListingEditorBloc>().add(
                const UseMyLocationPressed(),
              ),
            ),
            if (state.pinnedByGps || d.lat != null) ...[
              const SizedBox(height: AppSpace.sm),
              EditorNote(
                state.pinnedByGps ? words.pinnedWithGps : words.usingCityCentre,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// How many it sleeps.
class EditorSpace extends StatelessWidget {
  const EditorSpace({super.key, required this.draft, required this.onChanged});

  final StayDraft draft;
  final ValueChanged<StayDraft> onChanged;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final d = draft;
    return EditorSection(
      icon: Icons.bed_rounded,
      title: words.spaceTitle,
      gap: AppSpace.md,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: EditorCountTile(
                  label: words.guestsLabel,
                  value: d.maxGuests,
                  min: 1,
                  max: 16,
                  onChanged: (v) => onChanged(d.copyWith(maxGuests: v)),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: EditorCountTile(
                  label: words.bedroomsLabel,
                  value: d.bedrooms,
                  min: 0,
                  max: 20,
                  onChanged: (v) => onChanged(d.copyWith(bedrooms: v)),
                ),
              ),
            ],
          ),
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: EditorCountTile(
                  label: words.bedsLabel,
                  value: d.beds,
                  min: 1,
                  max: 30,
                  onChanged: (v) => onChanged(d.copyWith(beds: v)),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: EditorCountTile(
                  label: words.bathroomsLabel,
                  value: d.bathrooms,
                  min: 0,
                  max: 20,
                  onChanged: (v) => onChanged(d.copyWith(bathrooms: v)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
