import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../bloc/dost_status_bloc.dart';
import '../consent/widgets/dost_consent_sheet.dart';
import '../picker/pages/dost_picker_page.dart';

/// "Feeling lonely? Talk it out 💬" — Dost's only way in, at the top of Home.
/// Needs a [DostStatusBloc] above it. Shows only when the server says Dost
/// is on; after an error it stays hidden and asks again when the app comes
/// back to the front.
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
    final words = context.l10n.dost;
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: show
          ? Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: MelaCard(
                key: const Key('home_dost'),
                onTap: _open,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.accentSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.forum_rounded,
                        color: AppColors.pink,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            words.homeTitle,
                            style: const TextStyle(
                              color: AppColors.fg,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            words.homeSubtitle,
                            style: MelaText.muted(context, size: 12),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.muted,
                    ),
                  ],
                ),
              ),
            )
          : const SizedBox(width: double.infinity),
    );
  }
}
