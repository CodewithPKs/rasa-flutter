part of 'my_profile_bloc.dart';

enum MyProfileStatus { initial, loading, ready, failure }

class MyProfileState extends Equatable {
  const MyProfileState({
    this.status = MyProfileStatus.initial,
    this.profile = const MyProfile(),
    this.failure,
  });

  final MyProfileStatus status;

  /// An empty profile until one is saved.
  final MyProfile profile;
  final Failure? failure;

  MyProfileState copyWith({
    MyProfileStatus? status,
    MyProfile? profile,
    Failure? Function()? failure,
  }) {
    return MyProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      failure: failure != null ? failure() : this.failure,
    );
  }

  @override
  List<Object?> get props => [status, profile, failure];
}
