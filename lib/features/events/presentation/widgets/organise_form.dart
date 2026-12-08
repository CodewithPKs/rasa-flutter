import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/events_strings.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/utils/input_rules.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/sticky_action_bar.dart';
import 'package:rasa/features/location/domain/entities/user_location.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/location/presentation/widgets/city_list.dart';

import '../../domain/entities/event_entities.dart';
import '../../domain/usecases/events_usecases.dart';
import '../bloc/organiser_bloc.dart';
import 'event_mini_card.dart';
import 'package:rasa/core/widgets/form_helper/form_parts.dart';

/// A new event in three short steps down one page: what it is, where and
/// when, and the tickets.
class OrganiseForm extends StatefulWidget {
  const OrganiseForm({super.key, required this.creating});

  final bool creating;

  @override
  State<OrganiseForm> createState() => _OrganiseFormState();
}

class _OrganiseFormState extends State<OrganiseForm> {
  String _title = '';
  String _venue = '';
  String _price = '299';
  String _capacity = '40';
  // Defaults to where the organiser is browsing; any live city can be picked.
  late String _city = () {
    final c = context.read<LocationBloc>().state.city;
    return cityNamed(c) != null ? c : kRasaCities.first.name;
  }();
  DateTime? _when;

  final _form = GlobalKey<FormState>();

  /// From the first try to publish on, the date says what is wrong too.
  bool _tried = false;

  bool get _whenOk => _when != null && _when!.isAfter(DateTime.now());

  Future<void> _pickCity() async {
    final picked = await showCityPicker(context, current: _city);
    if (picked != null && mounted) setState(() => _city = picked.name);
  }

  Future<void> _pickWhen() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 120)),
      initialDate: now.add(const Duration(days: 1)),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 19, minute: 0),
    );
    if (t == null || !mounted) return;
    setState(() => _when = DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  void _submit() {
    final price = int.tryParse(_price.trim()) ?? -1;
    final cap = int.tryParse(_capacity.trim()) ?? -1;
    setState(() => _tried = true);
    final fieldsOk = _form.currentState!.validate();
    if (!fieldsOk || !_whenOk) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.events.fillEverything)),
      );
      return;
    }
    // Organisers don't drop a map pin: the event sits at the city centre.
    final city = cityNamed(_city) ?? kRasaCities.first;
    context.read<OrganiserBloc>().add(
      OrganiserEventSubmitted(
        CreateEventParams(
          title: _title.trim(),
          venue: _venue.trim(),
          city: _city,
          lng: city.lng,
          lat: city.lat,
          startAtIso: _when!.toUtc().toIso8601String(),
          priceMinor: price * 100,
          capacity: cap,
        ),
      ),
    );
  }

  /// The ticket guests will see, filling in as the form does. Before a date
  /// is picked it shows tomorrow at seven, where the pickers open.
  Widget _preview(EventsStrings words) {
    final soon = DateTime.now().add(const Duration(days: 1));
    return ExcludeSemantics(
      child: IgnorePointer(
        child: EventMiniCard(
          seed: 0,
          lead: true,
          onTap: () {},
          event: Event(
            id: '',
            title: _title.trim().isEmpty ? words.yourEventHere : _title.trim(),
            description: '',
            city: _city,
            venue: _venue.trim(),
            lng: 0,
            lat: 0,
            startAt: _when ?? DateTime(soon.year, soon.month, soon.day, 19),
            priceMinor: (int.tryParse(_price.trim()) ?? 0) * 100,
            capacity: 0,
            ticketsSold: 0,
            photos: const [],
            houseRules: const [],
            minAge: 18,
            maxAge: 60,
            nearbyEnabled: false,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    const gap = SizedBox(height: AppSpace.lg);
    final common = context.l10n.common;
    final digits = [InputRules.digits];
    String? atLeast3(String v) =>
        v.trim().length < 3 ? common.tooShort(3) : null;
    return Column(
      children: [
        // Not lazy, so a field scrolled away keeps what was typed.
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.page,
              AppSpace.sm,
              AppSpace.page,
              AppSpace.xxl,
            ),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Reveal(child: _preview(words)),
                  gap,
                  Reveal(
                    order: 1,
                    child: _Step(1, words.stepWhat, [
                      LabelledTextField(
                        key: const Key('organise_titleField'),
                        label: words.eventTitle,
                        hint: words.eventTitleHint,
                        value: _title,
                        maxLength: 80,
                        validator: atLeast3,
                        onChanged: (v) => setState(() => _title = v),
                      ),
                    ]),
                  ),
                  gap,
                  Reveal(
                    order: 2,
                    child: _Step(2, words.stepWhereWhen, [
                      LabelledTextField(
                        key: const Key('organise_venueField'),
                        label: words.venue,
                        hint: words.venueHint,
                        value: _venue,
                        maxLength: 120,
                        validator: atLeast3,
                        onChanged: (v) => setState(() => _venue = v),
                      ),
                      gap,
                      PickerField(
                        key: const Key('organise_city'),
                        label: words.city,
                        icon: Icons.location_city_outlined,
                        placeholder: words.city,
                        value: _city,
                        onTap: _pickCity,
                      ),
                      gap,
                      PickerField(
                        key: const Key('organise_when'),
                        label: words.when,
                        icon: Icons.event_outlined,
                        placeholder: words.pickDateTime,
                        value: _when == null
                            ? null
                            : DateFormat('EEE d MMM, h:mm a').format(_when!),
                        errorText: !_tried || _whenOk
                            ? null
                            : _when == null
                            ? common.required
                            : common.pickFutureTime,
                        onTap: _pickWhen,
                      ),
                    ]),
                  ),
                  gap,
                  Reveal(
                    order: 3,
                    child: _Step(3, words.tickets, [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: LabelledTextField(
                              key: const Key('organise_priceField'),
                              label: words.ticketPrice,
                              hint: '299',
                              value: _price,
                              maxLength: 6,
                              validator: (v) =>
                                  v.isEmpty ? common.required : null,
                              type: TextInputType.number,
                              formatters: digits,
                              onChanged: (v) => setState(() => _price = v),
                            ),
                          ),
                          const SizedBox(width: AppSpace.lg),
                          Expanded(
                            child: LabelledTextField(
                              key: const Key('organise_capacityField'),
                              label: words.capacity,
                              hint: '40',
                              value: _capacity,
                              maxLength: 5,
                              validator: (v) => (int.tryParse(v) ?? 0) < 1
                                  ? common.atLeastNumber('1')
                                  : null,
                              type: TextInputType.number,
                              formatters: digits,
                              onChanged: (v) => _capacity = v,
                            ),
                          ),
                        ],
                      ),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        ),
        StickyActionBar(
          action: PrimaryButton(
            key: const Key('organise_publish'),
            label: words.publish,
            isLoading: widget.creating,
            onPressed: _submit,
          ),
        ),
      ],
    );
  }
}

/// One step: its number in fire, its question, its fields.
class _Step extends StatelessWidget {
  const _Step(this.number, this.title, this.children);

  final int number;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(AppSpace.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FireHeading(number: number, title: title),
        const SizedBox(height: AppSpace.lg),
        ...children,
      ],
    ),
  );
}
