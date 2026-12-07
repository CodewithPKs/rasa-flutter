import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_language.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../domain/usecases/language_usecases.dart';

part 'language_event.dart';
part 'language_state.dart';

/// The app-wide language. `App` draws every screen in it; the language
/// sheet changes it. One instance, made in `bootstrap()`.
class LanguageBloc extends Bloc<LanguageEvent, LanguageState> {
  LanguageBloc({
    required GetAppLanguage getLanguage,
    required SetAppLanguage setLanguage,
  }) : _getLanguage = getLanguage,
       _setLanguage = setLanguage,
       super(const LanguageState()) {
    on<LanguageStarted>(_onStarted);
    on<LanguageChanged>(_onChanged);
  }

  final GetAppLanguage _getLanguage;
  final SetAppLanguage _setLanguage;

  Future<void> _onStarted(
    LanguageStarted event,
    Emitter<LanguageState> emit,
  ) async {
    final result = await _getLanguage(const NoParams());
    result.match(
      (_) {},
      (language) => emit(state.copyWith(language: language)),
    );
  }

  /// Switches at once; the save runs after. If the phone can't save it, the
  /// app still speaks the new language until it restarts.
  Future<void> _onChanged(
    LanguageChanged event,
    Emitter<LanguageState> emit,
  ) async {
    if (event.language == state.language) return;
    emit(state.copyWith(language: event.language));
    await _setLanguage(event.language);
  }
}
