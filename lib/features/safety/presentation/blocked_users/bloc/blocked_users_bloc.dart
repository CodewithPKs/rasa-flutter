import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../../domain/entities/safety_entities.dart';
import '../../../domain/usecases/safety_usecases.dart';

part 'blocked_users_event.dart';
part 'blocked_users_state.dart';

class BlockedUsersBloc extends Bloc<BlockedUsersEvent, BlockedUsersState> {
  BlockedUsersBloc({
    required GetBlockedUsers getBlockedUsers,
    required UnblockUser unblockUser,
  }) : _get = getBlockedUsers,
       _unblock = unblockUser,
       super(const BlockedUsersState()) {
    on<BlockedUsersOpened>(_onOpened);
    on<UnblockPressed>(_onUnblock);
  }

  final GetBlockedUsers _get;
  final UnblockUser _unblock;

  Future<void> _onOpened(
    BlockedUsersOpened e,
    Emitter<BlockedUsersState> emit,
  ) async {
    emit(state.copyWith(status: BlockedUsersStatus.loading));
    final res = await _get(const NoParams());
    res.match(
      (f) => emit(
        state.copyWith(status: BlockedUsersStatus.failure, failure: () => f),
      ),
      (list) => emit(
        state.copyWith(
          status: BlockedUsersStatus.ready,
          people: list,
          failure: () => null,
        ),
      ),
    );
  }

  Future<void> _onUnblock(
    UnblockPressed e,
    Emitter<BlockedUsersState> emit,
  ) async {
    emit(state.copyWith(busyId: () => e.userId));
    final res = await _unblock(e.userId);
    res.match(
      (f) => emit(
        state.copyWith(
          busyId: () => null,
          failure: () => f,
          failureTick: state.failureTick + 1,
        ),
      ),
      (_) => emit(
        state.copyWith(
          busyId: () => null,
          people: state.people.where((p) => p.userId != e.userId).toList(),
        ),
      ),
    );
  }
}
