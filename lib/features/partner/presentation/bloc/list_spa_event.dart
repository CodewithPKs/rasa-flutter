part of 'list_spa_bloc.dart';

sealed class ListSpaEvent {
  const ListSpaEvent();
}

class ListSpaSubmitted extends ListSpaEvent {
  const ListSpaSubmitted(this.input);
  final ListSpaInput input;
}
