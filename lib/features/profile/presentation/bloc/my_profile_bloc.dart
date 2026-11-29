import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../domain/entities/my_profile.dart';
import '../../domain/usecases/my_profile_usecases.dart';

part 'my_profile_event.dart';
part 'my_profile_state.dart';

/// The signed-in user's own profile as shown on the Me tab and the Home nudge.
class MyProfileBloc extends Bloc<MyProfileEvent, MyProfileState> {
  MyProfileBloc({required GetMyProfile getMyProfile})
    : _get = getMyProfile,
      super(const MyProfileState()) {
    on<MyProfileRequested>(_onRequested);
  }

  final GetMyProfile _get;

  Future<void> _onRequested(
    MyProfileRequested e,
    Emitter<MyProfileState> emit,
  ) async {
    emit(state.copyWith(status: MyProfileStatus.loading));
    final res = await _get(const NoParams());
    res.match(
      (f) => emit(
        state.copyWith(status: MyProfileStatus.failure, failure: () => f),
      ),
      (p) => emit(
        state.copyWith(
          status: MyProfileStatus.ready,
          profile: p ?? const MyProfile(),
          failure: () => null,
        ),
      ),
    );
  }
}
