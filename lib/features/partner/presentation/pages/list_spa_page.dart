import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';

import '../../domain/repositories/partner_repository.dart';
import '../bloc/list_spa_bloc.dart';

const _cityCoords = {
  'Indore': [75.8577, 22.7196],
  'Bhopal': [77.4126, 23.2599],
};
const _categories = {
  'Massage': 'massage',
  'Facial': 'facial',
  'Hair': 'hair',
  'Body': 'body',
};

class ListSpaPage extends StatelessWidget {
  const ListSpaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ListSpaBloc>(),
      child: const _ListSpaView(),
    );
  }
}

class _ListSpaView extends StatefulWidget {
  const _ListSpaView();
  @override
  State<_ListSpaView> createState() => _ListSpaViewState();
}

class _ListSpaViewState extends State<_ListSpaView> {
  final _biz = TextEditingController();
  final _contact = TextEditingController();
  final _phone = TextEditingController();
  final _spa = TextEditingController();
  final _area = TextEditingController();
  final _address = TextEditingController();
  final _licence = TextEditingController();
  final _svcName = TextEditingController(text: 'Swedish massage');
  final _svcDuration = TextEditingController(text: '60');
  final _svcPrice = TextEditingController(text: '1499');
  String _city = 'Indore';
  String _category = 'Massage';
  bool _homeVisit = false;

  @override
  void dispose() {
    for (final c in [
      _biz,
      _contact,
      _phone,
      _spa,
      _area,
      _address,
      _licence,
      _svcName,
      _svcDuration,
      _svcPrice,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit(BuildContext context) {
    final duration = int.tryParse(_svcDuration.text.trim()) ?? -1;
    final price = int.tryParse(_svcPrice.text.trim()) ?? -1;
    final required = [
      _biz,
      _contact,
      _phone,
      _spa,
      _area,
      _address,
      _licence,
      _svcName,
    ];
    if (required.any((c) => c.text.trim().isEmpty) ||
        duration < 5 ||
        price < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill every field (duration ≥ 5 min)'),
        ),
      );
      return;
    }
    final coords = _cityCoords[_city]!;
    context.read<ListSpaBloc>().add(
      ListSpaSubmitted(
        ListSpaInput(
          businessName: _biz.text.trim(),
          contactName: _contact.text.trim(),
          businessPhone: _phone.text.trim(),
          spaName: _spa.text.trim(),
          city: _city,
          area: _area.text.trim(),
          addressLine: _address.text.trim(),
          licenceNo: _licence.text.trim(),
          lng: coords[0].toDouble(),
          lat: coords[1].toDouble(),
          homeVisit: _homeVisit,
          serviceName: _svcName.text.trim(),
          serviceCategory: _categories[_category]!,
          serviceDurationMin: duration,
          servicePriceRupees: price,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Prefill business phone with the signed-in number.
    final phone = context.read<AuthBloc>().state.user?.phone;
    if (_phone.text.isEmpty && phone != null) _phone.text = phone;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        iconTheme: const IconThemeData(color: AppColors.fg),
        title: const Text(
          'List your spa',
          style: TextStyle(color: AppColors.fg, fontWeight: FontWeight.w700),
        ),
      ),
      body: MelaBackground(
        child: BlocConsumer<ListSpaBloc, ListSpaState>(
          listenWhen: (a, b) => a.tick != b.tick,
          listener: (context, state) {
            if (state.status == ListSpaStatus.success) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Submitted! Our team reviews new spas within 24 hours.',
                  ),
                ),
              );
              Navigator.of(context).maybePop();
            } else if (state.failure != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.failure!.message)));
            }
          },
          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
              children: [
                Text(
                  'List your licensed spa or salon and start taking bookings on Rasa. We verify the trade licence before it goes live.',
                  style: MelaText.muted(context),
                ),
                const SizedBox(height: 18),
                _section('Business'),
                _field(_biz, 'Business name'),
                _field(_contact, 'Contact person'),
                _field(_phone, 'Business phone', number: true),
                const SizedBox(height: 16),
                _section('Spa'),
                _field(_spa, 'Spa / salon name'),
                _cityPicker(),
                _field(_area, 'Area (e.g. Vijay Nagar)'),
                _field(_address, 'Full address'),
                _field(_licence, 'Trade licence number'),
                SwitchListTile(
                  value: _homeVisit,
                  activeThumbColor: AppColors.accentInk,
                  activeTrackColor: AppColors.accent,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (v) => setState(() => _homeVisit = v),
                  title: const Text(
                    'Offer at-home visits',
                    style: TextStyle(
                      color: AppColors.fg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _section('First service'),
                _field(_svcName, 'Service name'),
                _categoryPicker(),
                Row(
                  children: [
                    Expanded(
                      child: _field(_svcDuration, 'Minutes', number: true),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _field(_svcPrice, 'Price (₹)', number: true),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                MelaButton(
                  label: 'Submit for review',
                  isLoading: state.status == ListSpaStatus.submitting,
                  onPressed: () => _submit(context),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _section(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      t.toUpperCase(),
      style: const TextStyle(
        color: AppColors.accent,
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
      ),
    ),
  );

  Widget _cityPicker() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        for (final c in const ['Indore', 'Bhopal'])
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: MelaChip(
              label: c,
              selected: _city == c,
              onTap: () => setState(() => _city = c),
            ),
          ),
      ],
    ),
  );

  Widget _categoryPicker() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Wrap(
      spacing: 8,
      children: [
        for (final c in _categories.keys)
          MelaChip(
            label: c,
            selected: _category == c,
            onTap: () => setState(() => _category = c),
          ),
      ],
    ),
  );

  Widget _field(TextEditingController c, String hint, {bool number = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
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
