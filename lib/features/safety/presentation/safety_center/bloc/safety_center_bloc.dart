import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../../domain/entities/safety_entities.dart';
import '../../../domain/usecases/safety_usecases.dart';

part 'safety_center_event.dart';
part 'safety_center_state.dart';

/// The safety center and its SOS. An SOS never depends on Rasa's server: the
/// phone dials 112 and texts the trusted contacts itself; the server only
/// keeps a record for head office (best effort, works offline without it).
class SafetyCenterBloc extends Bloc<SafetyCenterEvent, SafetyCenterState> {
  SafetyCenterBloc({
    required GetTrustedContacts getTrustedContacts,
    required GetSosLocation getSosLocation,
    required RaiseSos raiseSos,
    required ExternalActions actions,
  }) : _getContacts = getTrustedContacts,
       _getLocation = getSosLocation,
       _raiseSos = raiseSos,
       _actions = actions,
       super(const SafetyCenterState()) {
    on<SafetyCenterOpened>(_onOpened);
    on<SafetyContactsChanged>(
      (e, emit) => emit(state.copyWith(contacts: e.contacts)),
    );
    on<SosHeld>(_onSosHeld);
    on<SosClosed>((e, emit) => emit(state.copyWith(sosPhase: SosPhase.idle)));
    on<SosCallTapped>(
      (e, emit) => _launch(emit, () => _actions.call(e.number), e.number),
    );
    on<SosTextTapped>(_onText);
    on<SosWhatsAppTapped>(
      (e, emit) => _launch(
        emit,
        () => _actions.whatsApp(e.contact.phone, state.message),
        null,
      ),
    );
    on<SosShareTapped>((e, emit) => _actions.share(state.message));
  }

  final GetTrustedContacts _getContacts;
  final GetSosLocation _getLocation;
  final RaiseSos _raiseSos;
  final ExternalActions _actions;

  Future<void> _onOpened(
    SafetyCenterOpened e,
    Emitter<SafetyCenterState> emit,
  ) async {
    emit(state.copyWith(status: SafetyCenterStatus.loading));
    final res = await _getContacts(const NoParams());
    res.match(
      // Contacts are a nice-to-have here; the SOS works without them.
      (_) => emit(state.copyWith(status: SafetyCenterStatus.ready)),
      (list) => emit(
        state.copyWith(status: SafetyCenterStatus.ready, contacts: list),
      ),
    );
  }

  Future<void> _onSosHeld(SosHeld e, Emitter<SafetyCenterState> emit) async {
    if (state.sosPhase == SosPhase.locating) return;
    emit(
      state.copyWith(
        sosPhase: SosPhase.locating,
        location: () => null,
        receipt: () => null,
        logged: false,
      ),
    );
    final location = (await _getLocation(
      const NoParams(),
    )).getOrElse((_) => null);
    final res = await _raiseSos(
      SosParams(location: location, context: e.context, contextId: e.contextId),
    );
    final receipt = res.match(
      // Offline or server down: still show every way to get help.
      (_) => SosReceipt(id: '', contacts: state.contacts),
      (r) => r.contacts.isEmpty && state.contacts.isNotEmpty
          ? SosReceipt(
              id: r.id,
              contacts: state.contacts,
              helplines: r.helplines,
            )
          : r,
    );
    emit(
      state.copyWith(
        sosPhase: SosPhase.ready,
        location: () => location,
        receipt: () => receipt,
        logged: res.isRight(),
        contacts: receipt.contacts.isEmpty ? null : receipt.contacts,
      ),
    );
  }

  Future<void> _onText(SosTextTapped e, Emitter<SafetyCenterState> emit) async {
    final numbers = (state.receipt?.contacts ?? state.contacts)
        .map((c) => c.phone)
        .toList();
    if (numbers.isEmpty) return;
    await _launch(emit, () => _actions.sms(numbers, state.message), null);
  }

  Future<void> _launch(
    Emitter<SafetyCenterState> emit,
    Future<bool> Function() run,
    String? number,
  ) async {
    final ok = await run();
    if (!ok) {
      emit(
        state.copyWith(
          launchFailedTick: state.launchFailedTick + 1,
          launchFailedNumber: () => number,
        ),
      );
    }
  }
}
