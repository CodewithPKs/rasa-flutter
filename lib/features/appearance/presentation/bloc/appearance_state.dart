part of 'appearance_bloc.dart';

class AppearanceState extends Equatable {
  const AppearanceState({this.appearance = AppAppearance.dark});

  /// Dark until the saved choice is loaded or the user picks another.
  final AppAppearance appearance;

  AppearanceState copyWith({AppAppearance? appearance}) =>
      AppearanceState(appearance: appearance ?? this.appearance);

  @override
  List<Object?> get props => [appearance];
}
