import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';

import '../../../domain/entities/safety_entities.dart';
import '../../blocked_users/pages/blocked_users_page.dart';
import '../../trusted_contacts/pages/trusted_contacts_page.dart';
import '../bloc/safety_center_bloc.dart';
import '../widgets/sos_panel.dart';

/// Safety center: hold-to-SOS, trusted contacts, blocked people, how to report.
class SafetyCenterPage extends StatelessWidget {
  const SafetyCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SafetyCenterBloc>()..add(const SafetyCenterOpened()),
      child: const _SafetyCenterView(),
    );
  }
}

class _SafetyCenterView extends StatelessWidget {
  const _SafetyCenterView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<SafetyCenterBloc, SafetyCenterState>(
      listenWhen: (a, b) => a.launchFailedTick != b.launchFailedTick,
      listener: (context, state) {
        final n = state.launchFailedNumber;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              n == null
                  ? 'Could not open the app on this phone.'
                  : 'Could not open the dialer — dial $n yourself.',
            ),
          ),
        );
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          iconTheme: const IconThemeData(color: AppColors.fg),
          title: const Text(
            'Safety center',
            style: TextStyle(color: AppColors.fg, fontWeight: FontWeight.w700),
          ),
        ),
        body: MelaBackground(
          child: BlocBuilder<SafetyCenterBloc, SafetyCenterState>(
            builder: (context, state) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                children: [
                  if (state.sosPhase == SosPhase.ready)
                    SosPanel(state: state)
                  else
                    _HoldToSos(locating: state.sosPhase == SosPhase.locating),
                  const SizedBox(height: 18),
                  _links(context, state),
                  const SizedBox(height: 14),
                  const _Tips(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _links(BuildContext context, SafetyCenterState state) {
    final names = state.contacts.map((c) => c.name).join(', ');
    return MelaCard(
      child: Column(
        children: [
          ListTile(
            key: const Key('safety_trustedContacts'),
            leading: const Icon(Icons.phone_rounded, color: AppColors.leaf),
            title: const Text(
              'Trusted contacts',
              style: TextStyle(
                color: AppColors.fg,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              state.contacts.isEmpty
                  ? 'Add up to 3 people your SOS goes to'
                  : names,
              style: MelaText.muted(context, size: 12),
            ),
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.muted,
            ),
            onTap: () async {
              final bloc = context.read<SafetyCenterBloc>();
              final saved = await Navigator.of(context)
                  .push<List<TrustedContact>>(
                    MaterialPageRoute(
                      builder: (_) => const TrustedContactsPage(),
                    ),
                  );
              if (saved != null) bloc.add(SafetyContactsChanged(saved));
            },
          ),
          const Divider(height: 1, color: AppColors.line),
          ListTile(
            key: const Key('safety_blocked'),
            leading: const Icon(Icons.block_rounded, color: AppColors.muted),
            title: const Text(
              'Blocked people',
              style: TextStyle(
                color: AppColors.fg,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              'They can’t see you or message you anywhere on Rasa',
              style: MelaText.muted(context, size: 12),
            ),
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.muted,
            ),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const BlockedUsersPage())),
          ),
          const Divider(height: 1, color: AppColors.line),
          ListTile(
            key: const Key('safety_howToReport'),
            leading: const Icon(Icons.flag_rounded, color: AppColors.pink),
            title: const Text(
              'Report someone',
              style: TextStyle(
                color: AppColors.fg,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              'A person at Rasa reviews every report',
              style: MelaText.muted(context, size: 12),
            ),
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.muted,
            ),
            onTap: () => AppInfoSheet.show(
              context,
              title: 'How to report',
              icon: Icons.flag_rounded,
              message:
                  'Open their chat or profile and tap ⋮ → Report. Reporting '
                  'blocks them too, and they are not told who reported. '
                  'If you are in danger right now, call 112.',
              actionLabel: 'Got it',
            ),
          ),
        ],
      ),
    );
  }
}

/// The big red button. Hold 2 seconds so a pocket tap can't fire it.
class _HoldToSos extends StatefulWidget {
  const _HoldToSos({required this.locating});
  final bool locating;

  @override
  State<_HoldToSos> createState() => _HoldToSosState();
}

class _HoldToSosState extends State<_HoldToSos> {
  Timer? _timer;
  bool _holding = false;

  void _start() {
    if (widget.locating) return;
    setState(() => _holding = true);
    _timer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _holding = false);
      context.read<SafetyCenterBloc>().add(const SosHeld());
    });
  }

  void _cancel() {
    _timer?.cancel();
    if (mounted) setState(() => _holding = false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final big = _holding || widget.locating;
    return Column(
      children: [
        const SizedBox(height: 10),
        Center(
          child: Semantics(
            button: true,
            label: 'SOS. Hold for 2 seconds.',
            child: GestureDetector(
              key: const Key('safety_sosButton'),
              onTapDown: (_) => _start(),
              onTapUp: (_) => _cancel(),
              onTapCancel: _cancel,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: big ? 190 : 176,
                height: big ? 190 : 176,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.danger,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.danger.withValues(alpha: 0.28),
                      spreadRadius: big ? 22 : 14,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: widget.locating
                    ? const SizedBox(
                        width: 44,
                        height: 44,
                        child: CircularProgressIndicator(
                          color: AppColors.fg,
                          strokeWidth: 4,
                        ),
                      )
                    : const Text(
                        'SOS',
                        style: TextStyle(
                          color: AppColors.fg,
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          widget.locating
              ? 'Getting your location…'
              : 'Hold for 2 seconds. You get one-tap buttons to call 112 and '
                    'to text your location to your trusted contacts.',
          textAlign: TextAlign.center,
          style: MelaText.muted(context, size: 12),
        ),
        const SizedBox(height: 10),
        MelaButton(
          key: const Key('safety_call112'),
          label: 'Call 112 now',
          icon: Icons.call_rounded,
          style: MelaButtonStyle.line,
          expand: false,
          onPressed: () =>
              context.read<SafetyCenterBloc>().add(const SosCallTapped('112')),
        ),
      ],
    );
  }
}

class _Tips extends StatelessWidget {
  const _Tips();

  static const _tips = [
    'Meet in public for the first few dates.',
    'Don’t move to WhatsApp or a video call with someone you just met — '
        'that’s how most sextortion starts.',
    'Never send money, your UPI PIN or an OTP to someone you met here.',
    'Home visits only with therapists shown in the app.',
  ];

  @override
  Widget build(BuildContext context) {
    return MelaCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final t in _tips)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: AppColors.leaf,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      t,
                      style: const TextStyle(color: AppColors.fg, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
