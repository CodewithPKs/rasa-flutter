import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/services/usage/usage_stats.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/events/presentation/bloc/event_detail_bloc.dart';
import 'package:rasa/features/events/presentation/bloc/organiser_bloc.dart';
import 'package:rasa/features/plus/presentation/bloc/plus_bloc.dart';
import 'package:rasa/features/profile/presentation/builder/bloc/profile_builder_bloc.dart';
import 'package:rasa/features/spa/presentation/bloc/spa_detail_bloc.dart';

/// The one list of steps the app counts, so blocs stay free of statistics.
/// Dating, chats, Dost, safety and verification are never counted.
class UsageObserver extends BlocObserver {
  const UsageObserver(this._stats);
  final UsageStats _stats;

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    final name = switch (event) {
      AuthOtpRequested() => 'otp_requested',
      SpaDetailRequested() => 'spa_viewed',
      SpaBookPressed() => 'spa_book_pressed',
      EventDetailRequested() => 'event_viewed',
      EventBookPressed() => 'event_book_pressed',
      OrganiserBecomePressed() => 'organiser_pass_pressed',
      OrganiserEventSubmitted() => 'event_publish_pressed',
      PlusRequested() => 'plus_viewed',
      PlusSubscribePressed() => 'plus_subscribe_pressed',
      BuilderSaveRequested() => 'profile_save_pressed',
      _ => null,
    };
    if (name != null) _stats.count(name);
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    final before = change.currentState;
    final after = change.nextState;
    if (before is AuthState &&
        after is AuthState &&
        before.status == AuthStatus.unauthenticated &&
        after.status == AuthStatus.authenticated) {
      _stats.count('signed_in');
    }
  }
}
