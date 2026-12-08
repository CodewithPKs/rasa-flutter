import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';

import '../bloc/dost_status_bloc.dart';
import '../consent/widgets/dost_consent_sheet.dart';
import '../picker/pages/dost_picker_page.dart';
import 'dost_identity.dart';

/// "Feeling lonely? Talk it out" — the way in to Dost, as wide as its
/// parent. Needs a [DostStatusBloc] above it. Shows only when the server says
/// Dost is on; after an error it stays hidden and asks again when the app
/// comes back to the front.
class DostHomeCard extends StatefulWidget {
  const DostHomeCard({super.key});

  @override
  State<DostHomeCard> createState() => _DostHomeCardState();
}

class _DostHomeCardState extends State<DostHomeCard> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _retryIfFailed);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _retryIfFailed() {
    final bloc = context.read<DostStatusBloc>();
    if (bloc.state.phase == DostStatusPhase.failure) {
      bloc.add(const DostStatusRequested());
    }
  }

  /// The first time, what Dost is; then the persona picker.
  Future<void> _open() async {
    final bloc = context.read<DostStatusBloc>();
    if (!bloc.state.consented) {
      final accepted = await DostConsentSheet.show(context);
      if (!accepted || !mounted) return;
      bloc.add(const DostConsentAccepted());
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            BlocProvider.value(value: bloc, child: const DostPickerPage()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final show = context.select((DostStatusBloc b) => b.state.showCard);
    return AnimatedSize(
      duration: AppMotion.of(context, AppMotion.change),
      curve: AppMotion.curve,
      alignment: Alignment.topCenter,
      child: show
          ? Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.lg),
              child: _card(context),
            )
          : const SizedBox(width: double.infinity),
    );
  }

  /// A speech bubble in the trusted colour: Dost has said something first.
  Widget _card(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final words = context.l10n.dost;
    final ink = colors.onSecondary;
    return PressScale(
      child: Semantics(
        button: true,
        child: Material(
          key: const Key('home_dost'),
          color: colors.secondary,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppRadius.lg),
            topRight: Radius.circular(AppRadius.lg),
            bottomRight: Radius.circular(AppRadius.lg),
            bottomLeft: Radius.circular(AppSpace.xs),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _open,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const DostMark(size: 46, inverse: true),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          words.homeTitle,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontSize: 19,
                            height: 1.2,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          words.homeSubtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  DostAiTag(color: ink),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
