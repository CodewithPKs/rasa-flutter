part of 'stays_browse_bloc.dart';

enum StaysBrowseStatus { initial, loading, ready, failure }

class StaysBrowseState extends Equatable {
  const StaysBrowseState({
    this.status = StaysBrowseStatus.initial,
    this.search = const StaySearch(),
    this.stays = const [],
    this.failure,
  });

  final StaysBrowseStatus status;
  final StaySearch search;
  final List<StayCard> stays;
  final Failure? failure;

  StaysBrowseState copyWith({
    StaysBrowseStatus? status,
    StaySearch? search,
    List<StayCard>? stays,
    Failure? Function()? failure,
  }) => StaysBrowseState(
    status: status ?? this.status,
    search: search ?? this.search,
    stays: stays ?? this.stays,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [status, search, stays, failure];
}
