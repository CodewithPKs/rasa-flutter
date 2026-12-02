import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../../domain/entities/safety_entities.dart';
import '../../../domain/usecases/safety_usecases.dart';

part 'privacy_event.dart';
part 'privacy_state.dart';

/// "Privacy & visibility": photos until match, incognito, who messages first,
/// verified-only, and hiding from people in my phone's contacts. A switch
/// saves at once and flips back if the server says no.
class PrivacyBloc extends Bloc<PrivacyEvent, PrivacyState> {
  PrivacyBloc({
    required GetPrivacy getPrivacy,
    required SetPrivacySwitch setPrivacySwitch,
    required HideFromContacts hideFromContacts,
    required StopHidingFromContacts stopHidingFromContacts,
  }) : _get = getPrivacy,
       _set = setPrivacySwitch,
       _hide = hideFromContacts,
       _unhide = stopHidingFromContacts,
       super(const PrivacyState()) {
    on<PrivacyOpened>(_onOpened);
    on<PrivacySwitchToggled>(_onToggled);
    on<HideFromContactsPressed>(
      (e, emit) => _contacts(emit, _hide, PrivacyNotice.contactsHidden),
    );
    on<StopHidingFromContactsPressed>(
      (e, emit) => _contacts(emit, _unhide, PrivacyNotice.contactsCleared),
    );
  }

  final GetPrivacy _get;
  final SetPrivacySwitch _set;
  final HideFromContacts _hide;
  final StopHidingFromContacts _unhide;

  Future<void> _onOpened(PrivacyOpened e, Emitter<PrivacyState> emit) async {
    emit(state.copyWith(status: PrivacyStatus.loading, failure: () => null));
    final res = await _get(const NoParams());
    res.match(
      (f) =>
          emit(state.copyWith(status: PrivacyStatus.failure, failure: () => f)),
      (s) => emit(state.copyWith(status: PrivacyStatus.ready, settings: s)),
    );
  }

  Future<void> _onToggled(
    PrivacySwitchToggled e,
    Emitter<PrivacyState> emit,
  ) async {
    if (!state.settings.hasProfile ||
        state.saving.contains(e.which) ||
        state.settings.valueOf(e.which) == e.on) {
      return;
    }
    emit(
      state.copyWith(
        settings: state.settings.withSwitch(e.which, on: e.on),
        saving: {...state.saving, e.which},
      ),
    );
    final res = await _set(PrivacySwitchParams(e.which, on: e.on));
    final saving = {...state.saving}..remove(e.which);
    res.match(
      (f) => emit(
        state.copyWith(
          settings: state.settings.withSwitch(e.which, on: !e.on),
          saving: saving,
          notice: PrivacyNotice.failed,
          noticeFailure: () => f,
          noticeTick: state.noticeTick + 1,
        ),
      ),
      (_) => emit(state.copyWith(saving: saving)),
    );
  }

  Future<void> _contacts(
    Emitter<PrivacyState> emit,
    UseCase<int, NoParams> run,
    PrivacyNotice done,
  ) async {
    if (state.contactsBusy) return;
    emit(state.copyWith(contactsBusy: true));
    final res = await run(const NoParams());
    res.match(
      (f) => emit(
        state.copyWith(
          contactsBusy: false,
          notice: PrivacyNotice.failed,
          noticeFailure: () => f,
          noticeTick: state.noticeTick + 1,
        ),
      ),
      (count) => emit(
        state.copyWith(
          contactsBusy: false,
          settings: state.settings.copyWith(hiddenContacts: count),
          notice: done,
          noticeFailure: () => null,
          noticeTick: state.noticeTick + 1,
        ),
      ),
    );
  }
}
