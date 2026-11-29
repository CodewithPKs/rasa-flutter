import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/repositories/partner_repository.dart';
import '../../domain/usecases/list_spa.dart';

part 'list_spa_event.dart';
part 'list_spa_state.dart';

class ListSpaBloc extends Bloc<ListSpaEvent, ListSpaState> {
  ListSpaBloc({required ListSpa listSpa})
    : _listSpa = listSpa,
      super(const ListSpaState()) {
    on<ListSpaSubmitted>(_onSubmit);
  }

  final ListSpa _listSpa;

  Future<void> _onSubmit(ListSpaSubmitted e, Emitter<ListSpaState> emit) async {
    emit(state.copyWith(status: ListSpaStatus.submitting, failure: () => null));
    final res = await _listSpa(e.input);
    res.match(
      (f) => emit(
        state.copyWith(
          status: ListSpaStatus.failure,
          failure: () => f,
          tick: state.tick + 1,
        ),
      ),
      (_) => emit(
        state.copyWith(status: ListSpaStatus.success, tick: state.tick + 1),
      ),
    );
  }
}
