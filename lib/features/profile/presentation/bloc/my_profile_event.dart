part of 'my_profile_bloc.dart';

sealed class MyProfileEvent {
  const MyProfileEvent();
}

class MyProfileRequested extends MyProfileEvent {
  const MyProfileRequested();
}
