part of 'spa_list_bloc.dart';

sealed class SpaListEvent {
  const SpaListEvent();
}

class SpaListRequested extends SpaListEvent {
  const SpaListRequested(this.city);
  final String city;
}

class SpaListQueryChanged extends SpaListEvent {
  const SpaListQueryChanged({required this.city, required this.query});
  final String city;
  final String query;
}
