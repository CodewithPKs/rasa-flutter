import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';
import 'package:rasa/core/utils/input_rules.dart';

import '../../../domain/entities/safety_entities.dart';
import '../../../domain/usecases/safety_usecases.dart';

part 'trusted_contacts_event.dart';
part 'trusted_contacts_state.dart';

/// Edit the (up to 3) people an SOS goes to. The server checks the numbers.
class TrustedContactsBloc
    extends Bloc<TrustedContactsEvent, TrustedContactsState> {
  TrustedContactsBloc({
    required GetTrustedContacts getTrustedContacts,
    required SaveTrustedContacts saveTrustedContacts,
  }) : _get = getTrustedContacts,
       _save = saveTrustedContacts,
       super(const TrustedContactsState()) {
    on<TrustedContactsOpened>(_onOpened);
    on<TrustedContactAdded>(_onAdded);
    on<TrustedContactRemoved>(
      (e, emit) => emit(
        state.copyWith(
          rows: [...state.rows]..removeWhere((r) => r.id == e.id),
          failure: () => null,
        ),
      ),
    );
    on<TrustedContactEdited>(_onEdited);
    on<TrustedContactsSaved>(_onSaved);
  }

  final GetTrustedContacts _get;
  final SaveTrustedContacts _save;
  int _nextId = 0;

  Future<void> _onOpened(
    TrustedContactsOpened e,
    Emitter<TrustedContactsState> emit,
  ) async {
    emit(state.copyWith(status: TrustedContactsStatus.loading));
    final res = await _get(const NoParams());
    res.match(
      (f) => emit(
        state.copyWith(status: TrustedContactsStatus.failure, failure: () => f),
      ),
      (list) => emit(
        state.copyWith(
          status: TrustedContactsStatus.ready,
          rows: [
            for (final c in list)
              ContactDraft(id: _nextId++, name: c.name, phone: '+${c.phone}'),
          ],
          failure: () => null,
        ),
      ),
    );
  }

  void _onAdded(TrustedContactAdded e, Emitter<TrustedContactsState> emit) {
    if (state.rows.length >= kMaxTrustedContacts) return;
    emit(
      state.copyWith(
        rows: [
          ...state.rows,
          ContactDraft(id: _nextId++),
        ],
        failure: () => null,
      ),
    );
  }

  void _onEdited(TrustedContactEdited e, Emitter<TrustedContactsState> emit) {
    emit(
      state.copyWith(
        rows: [
          for (final r in state.rows)
            r.id == e.id
                ? ContactDraft(
                    id: r.id,
                    name: e.name ?? r.name,
                    phone: e.phone ?? r.phone,
                  )
                : r,
        ],
        failure: () => null,
      ),
    );
  }

  Future<void> _onSaved(
    TrustedContactsSaved e,
    Emitter<TrustedContactsState> emit,
  ) async {
    if (!state.canSave) return;
    emit(state.copyWith(saving: true, failure: () => null));
    final res = await _save([
      for (final r in state.rows)
        TrustedContact(name: r.name.trim(), phone: r.phone.trim()),
    ]);
    res.match(
      (f) => emit(state.copyWith(saving: false, failure: () => f)),
      (saved) => emit(
        state.copyWith(
          saving: false,
          saved: () => saved,
          savedTick: state.savedTick + 1,
        ),
      ),
    );
  }
}
