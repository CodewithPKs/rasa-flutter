import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

import '../../widgets/danger_button.dart';
import '../bloc/safety_center_bloc.dart';

/// The big red button, as a beacon. Hold 2 seconds so a pocket tap can't fire
/// it; meanwhile a ring around it closes and the waves light up outwards.
class HoldToSos extends StatefulWidget {
  const HoldToSos({super.key, required this.locating});
  final bool locating;

  @override
  State<HoldToSos> createState() => _HoldToSosState();
}

class _HoldToSosState extends State<HoldToSos> {
  static const Duration _hold = Duration(seconds: 2);
  static const double _size = 156;
  static const double _ring = 188;

  Timer? _timer;
  bool _holding = false;

  void _start() {
    if (widget.locating) return;
    setState(() => _holding = true);
    _timer = Timer(_hold, () {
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
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    final words = context.l10n.safety;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(end: _holding ? 1 : 0),
          // Exactly the hold on the way in; gone at once when let go.
          duration: _holding ? _hold : Duration.zero,
          builder: (context, held, button) => WinePanel.rings(
            focus: const Alignment(0, -0.32),
            lit: held,
            child: Column(
              children: [
                Semantics(
                  button: true,
                  label: words.sosButtonLabel,
                  child: GestureDetector(
                    key: const Key('safety_sosButton'),
                    onTapDown: (_) => _start(),
                    onTapUp: (_) => _cancel(),
                    onTapCancel: _cancel,
                    child: SizedBox.square(
                      dimension: _ring,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox.square(
                            dimension: _ring - 8,
                            child: CircularProgressIndicator(
                              value: held,
                              strokeWidth: 8,
                              color: tones.art.champagne,
                              backgroundColor: tones.onPhoto.withValues(
                                alpha: 0.2,
                              ),
                            ),
                          ),
                          button!,
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.md),
                Text(
                  widget.locating ? words.gettingLocation : words.sosHowItWorks,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: tones.onPhoto,
                  ),
                ),
              ],
            ),
          ),
          child: Container(
            width: _size,
            height: _size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tones.art.red,
              border: Border.all(color: tones.onPhoto, width: 4),
            ),
            child: widget.locating
                ? SizedBox.square(
                    dimension: 44,
                    child: CircularProgressIndicator(
                      color: tones.onPhoto,
                      strokeWidth: 4,
                    ),
                  )
                : Text(
                    words.sos,
                    textScaler: TextScaler.noScaling,
                    // The interface font: SOS is never editorial.
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 46,
                      height: 1,
                      letterSpacing: 1,
                      color: tones.onPhoto,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: AppSpace.md),
        DangerButton(
          key: const Key('safety_call112'),
          label: words.call112Now,
          icon: Icons.call_rounded,
          onPressed: () =>
              context.read<SafetyCenterBloc>().add(const SosCallTapped('112')),
        ),
      ],
    );
  }
}
