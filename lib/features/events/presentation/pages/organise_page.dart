import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/location/domain/entities/user_location.dart';
import 'package:rasa/features/location/presentation/widgets/city_list.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';

import '../../domain/usecases/events_usecases.dart';
import '../bloc/organiser_bloc.dart';

class OrganisePage extends StatelessWidget {
  const OrganisePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<OrganiserBloc>()..add(const OrganiserStatusRequested()),
      child: const _OrganiseView(),
    );
  }
}

class _OrganiseView extends StatefulWidget {
  const _OrganiseView();
  @override
  State<_OrganiseView> createState() => _OrganiseViewState();
}

class _OrganiseViewState extends State<_OrganiseView> {
  final _title = TextEditingController();
  final _venue = TextEditingController();
  final _price = TextEditingController(text: '299');
  final _capacity = TextEditingController(text: '40');
  // Defaults to where the organiser is browsing; any live city can be picked.
  late String _city = () {
    final c = context.read<LocationBloc>().state.city;
    return cityNamed(c) != null ? c : kRasaCities.first.name;
  }();
  DateTime? _when;

  @override
  void dispose() {
    _title.dispose();
    _venue.dispose();
    _price.dispose();
    _capacity.dispose();
    super.dispose();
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
    if (t == null) return;
    setState(() => _when = DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  void _submit(BuildContext context) {
    final price = int.tryParse(_price.text.trim()) ?? -1;
    final cap = int.tryParse(_capacity.text.trim()) ?? -1;
    if (_title.text.trim().isEmpty ||
        _venue.text.trim().isEmpty ||
        _when == null ||
        price < 0 ||
        cap < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fill the title, venue, date, price and capacity'),
        ),
      );
      return;
    }
    // Organisers don't drop a map pin: the event sits at the city centre.
    final city = cityNamed(_city) ?? kRasaCities.first;
    final coords = [city.lng, city.lat];
    context.read<OrganiserBloc>().add(
      OrganiserEventSubmitted(
        CreateEventParams(
          title: _title.text.trim(),
          venue: _venue.text.trim(),
          city: _city,
          lng: coords[0].toDouble(),
          lat: coords[1].toDouble(),
          startAtIso: _when!.toUtc().toIso8601String(),
          priceMinor: price * 100,
          capacity: cap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        iconTheme: const IconThemeData(color: AppColors.fg),
        title: const Text(
          'Organise an event',
          style: TextStyle(color: AppColors.fg, fontWeight: FontWeight.w700),
        ),
      ),
      body: MelaBackground(
        child: BlocConsumer<OrganiserBloc, OrganiserState>(
          listenWhen: (a, b) => a.tick != b.tick,
          listener: (context, state) {
            if (state.created) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Event published! 🎉')),
              );
              Navigator.of(context).maybePop();
            } else if (state.failure != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.failure!.message)));
            } else if (state.isOrganiser) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('You can now organise events!')),
              );
            }
          },
          builder: (context, state) {
            if (state.status != OrganiserStatus.ready) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              );
            }
            return state.isOrganiser
                ? _form(context, state)
                : _gate(context, state);
          },
        ),
      ),
    );
  }

  Widget _gate(BuildContext context, OrganiserState state) {
    final contact = context.read<AuthBloc>().state.user?.phone;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.pink, Color(0xFF7B1E3C)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.celebration_rounded,
                color: Colors.white,
                size: 30,
              ),
              const SizedBox(height: 8),
              const Text(
                'Host your own event for ₹9',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'A one-time ₹9 pass lets you create and publish events, set your own ticket price, and sell to the Rasa community.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        MelaCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final f in const [
                'Create unlimited events',
                'Set your own ticket amount',
                'Appear in Events for everyone',
                'ID checks + house rules built in',
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: AppColors.accent,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          f,
                          style: const TextStyle(color: AppColors.fg),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        MelaButton(
          label: 'Become an organiser · ₹9',
          isLoading: state.becoming,
          onPressed: () => context.read<OrganiserBloc>().add(
            OrganiserBecomePressed(
              contact: contact == null ? null : '+$contact',
            ),
          ),
        ),
      ],
    );
  }

  Widget _form(BuildContext context, OrganiserState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
      children: [
        _label('Event title'),
        _field(_title, 'e.g. Rooftop Open Mic'),
        const SizedBox(height: 16),
        _label('Venue'),
        _field(_venue, 'e.g. Rajwada Rooftop'),
        const SizedBox(height: 16),
        _label('City'),
        const SizedBox(height: 6),
        GestureDetector(
          key: const Key('organise_city'),
          onTap: () async {
            final picked = await showCityPicker(context, current: _city);
            if (picked != null) setState(() => _city = picked.name);
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0x12FFFFFF),
              borderRadius: BorderRadius.circular(16),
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
                    _city,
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
        const SizedBox(height: 16),
        _label('When'),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: _pickWhen,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0x12FFFFFF),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.event_rounded,
                  color: AppColors.muted,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  _when == null ? 'Pick date & time' : _fmt(_when!),
                  style: TextStyle(
                    color: _when == null ? AppColors.muted : AppColors.fg,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Ticket price (₹)'),
                  _field(_price, '299', number: true),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Capacity'),
                  _field(_capacity, '40', number: true),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        MelaButton(
          label: 'Publish event',
          isLoading: state.creating,
          onPressed: () => _submit(context),
        ),
      ],
    );
  }

  String _fmt(DateTime d) {
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final ap = d.hour >= 12 ? 'PM' : 'AM';
    return '${d.day} ${m[d.month - 1]}, $h:${d.minute.toString().padLeft(2, '0')} $ap';
  }

  Widget _label(String t) => Text(
    t.toUpperCase(),
    style: const TextStyle(
      color: AppColors.muted,
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.8,
    ),
  );

  Widget _field(TextEditingController c, String hint, {bool number = false}) =>
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0x12FFFFFF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
          ),
          child: TextField(
            controller: c,
            keyboardType: number ? TextInputType.number : TextInputType.text,
            style: const TextStyle(color: AppColors.fg),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: hint,
              hintStyle: const TextStyle(color: AppColors.muted),
            ),
          ),
        ),
      );
}
