part of 'spa_list_bloc.dart';

enum SpaListStatus { initial, loading, success, failure }

class SpaListState extends Equatable {
  const SpaListState({
    this.status = SpaListStatus.initial,
    this.spas = const [],
    this.query = '',
    this.failure,
  });

  final SpaListStatus status;
  final List<Spa> spas;
  final String query;
  final Failure? failure;

  SpaListState copyWith({
    SpaListStatus? status,
    List<Spa>? spas,
    String? query,
    Failure? Function()? failure,
  }) {
    return SpaListState(
      status: status ?? this.status,
      spas: spas ?? this.spas,
      query: query ?? this.query,
      failure: failure != null ? failure() : this.failure,
    );
  }

  @override
  List<Object?> get props => [status, spas, query, failure];
}
