import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../domain/entities/app_appearance.dart';
import '../../domain/usecases/appearance_usecases.dart';

part 'appearance_event.dart';
part 'appearance_state.dart';

/// The app-wide look. `App` picks the theme from it; the appearance
/// sheet changes it. One instance, made in `bootstrap()`.
class AppearanceBloc extends Bloc<AppearanceEvent, AppearanceState> {
  AppearanceBloc({
    required GetAppearance getAppearance,
    required SetAppearance setAppearance,
  }) : _getAppearance = getAppearance,
       _setAppearance = setAppearance,
       super(const AppearanceState()) {
    on<AppearanceStarted>(_onStarted);
    on<AppearanceChanged>(_onChanged);
  }

  final GetAppearance _getAppearance;
  final SetAppearance _setAppearance;

  Future<void> _onStarted(
    AppearanceStarted event,
    Emitter<AppearanceState> emit,
  ) async {
    final result = await _getAppearance(const NoParams());
    result.match(
      (_) {},
      (appearance) => emit(state.copyWith(appearance: appearance)),
    );
  }

  /// Switches at once; the save runs after. If the phone can't save it, the
  /// app still keeps the new look until it restarts.
  Future<void> _onChanged(
    AppearanceChanged event,
    Emitter<AppearanceState> emit,
  ) async {
    if (event.appearance == state.appearance) return;
    emit(state.copyWith(appearance: event.appearance));
    await _setAppearance(event.appearance);
  }
}
