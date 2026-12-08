import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/form_helper/form_parts.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/wine_panel.dart';

import '../../../domain/entities/door_entities.dart';
import '../../../domain/failures/door_failures.dart';
import '../../utils/events_failure_message.dart';
import '../bloc/door_bloc.dart';

/// The door of one event: how many are inside, a field for the code on a
/// guest's ticket, and a big answer.
class DoorPage extends StatelessWidget {
  const DoorPage({super.key, required this.event});

  final HostedEvent event;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<DoorBloc>()..add(DoorOpened(event)),
    child: _DoorView(event: event),
  );
}

class _DoorView extends StatefulWidget {
  const _DoorView({required this.event});

  final HostedEvent event;

  @override
  State<_DoorView> createState() => _DoorViewState();
}

class _DoorViewState extends State<_DoorView> {
  String _code = '';
  bool _missing = false;

  /// The field is emptied by a new key after someone is let in.
  int _field = 0;

  void _submit() {
    final code = _code.trim();
    setState(() => _missing = code.isEmpty);
    if (code.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    context.read<DoorBloc>().add(DoorCodeSubmitted(code));
  }

  void _onAnswer(BuildContext context, DoorState state) {
    if (state.admission == null) {
      HapticFeedback.vibrate();
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _code = '';
      _field++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    return Scaffold(
      body: Column(
        children: [
          PageHeader(
            title: words.door,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: BlocConsumer<DoorBloc, DoorState>(
              listenWhen: (a, b) => a.tick != b.tick,
              listener: _onAnswer,
              builder: (context, state) => ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.page,
                  AppSpace.sm,
                  AppSpace.page,
                  AppSpace.xxl,
                ),
                children: [
                  _Count(title: widget.event.title, state: state),
                  const SizedBox(height: AppSpace.page),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        KeyedSubtree(
                          key: ValueKey('door_code_$_field'),
                          child: LabelledTextField(
                            key: const Key('door_code'),
                            label: words.ticketCodeLabel,
                            value: '',
                            hint: words.ticketCodeHint,
                            errorText: _missing
                                ? words.ticketCodeMissing
                                : null,
                            formatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp('[a-zA-Z0-9 -]'),
                              ),
                              LengthLimitingTextInputFormatter(20),
                            ],
                            onChanged: (v) => setState(() {
                              _code = v;
                              _missing = false;
                            }),
                          ),
                        ),
                        const SizedBox(height: AppSpace.lg),
                        PrimaryButton(
                          key: const Key('door_letIn'),
                          label: words.letIn,
                          isLoading: state.checking,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                  if (!state.checking &&
                      (state.admission != null || state.failure != null)) ...[
                    const SizedBox(height: AppSpace.page),
                    _Answer(admission: state.admission, failure: state.failure),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "12 of 64 inside", on wine.
class _Count extends StatelessWidget {
  const _Count({required this.title, required this.state});

  final String title;
  final DoorState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    return WinePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.titleMedium?.copyWith(color: tones.art.champagne),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            context.l10n.events.insideOf(state.checkedIn, state.sold),
            style: text.displaySmall?.copyWith(
              color: tones.onPhoto,
              fontFeatures: const [FontFeature.liningFigures()],
            ),
          ),
          const SizedBox(height: AppSpace.md),
          ClipRRect(
            borderRadius: AppRadius.smAll,
            child: LinearProgressIndicator(
              value: state.sold == 0
                  ? 0
                  : (state.checkedIn / state.sold).clamp(0, 1),
              minHeight: 6,
              color: tones.art.champagne,
              backgroundColor: tones.onPhoto.withValues(alpha: 0.2),
            ),
          ),
        ],
      ),
    );
  }
}

/// Let in, or stop: readable at arm's length, and read out loud.
class _Answer extends StatelessWidget {
  const _Answer({required this.admission, required this.failure});

  final Admission? admission;
  final Failure? failure;

  static (String, String) _why(Failure failure, AppStrings l10n) {
    final words = l10n.events;
    if (failure is! TicketRefusedFailure) {
      return (words.doorNotChecked, eventsFailureMessage(failure, l10n));
    }
    return (
      words.doorStop,
      switch (failure.problem) {
        TicketProblem.notATicket => words.doorNotATicket,
        TicketProblem.otherEvent => words.doorOtherEvent,
        TicketProblem.alreadyIn => words.doorAlreadyIn,
        TicketProblem.notValid => words.doorNotValid,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final words = context.l10n.events;
    final a = admission;
    final color = a != null
        ? AppTones.of(context).success
        : theme.colorScheme.error;
    final (title, body) = a != null
        ? (words.doorWelcome(a.holderName), words.doorPeople(a.quantity))
        : _why(failure!, context.l10n);
    return Semantics(
      liveRegion: true,
      child: Container(
        key: Key(a != null ? 'door_in' : 'door_refused'),
        padding: const EdgeInsets.all(AppSpace.page),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: AppRadius.lgAll,
          border: Border.all(color: color, width: 2),
        ),
        child: Row(
          children: [
            Icon(
              a != null ? Icons.check_circle_rounded : Icons.cancel_rounded,
              size: 48,
              color: color,
            ),
            const SizedBox(width: AppSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: AppSpace.xs),
                  Text(body, style: theme.textTheme.bodyLarge),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
