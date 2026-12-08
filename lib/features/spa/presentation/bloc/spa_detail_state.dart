part of 'spa_detail_bloc.dart';

enum SpaDetailStatus { loading, ready, failure }

enum BookingStage { idle, processing, confirmed, failed }

class SpaDetailState extends Equatable {
  const SpaDetailState({
    this.status = SpaDetailStatus.loading,
    this.detail,
    this.serviceIndex = 0,
    this.mode = 'at_spa',
    this.pref = 'any',
    this.dayIndex = 0,
    this.slot,
    this.slots = const [],
    this.slotsLoading = false,
    this.quote,
    this.quoteLoading = false,
    this.booking = BookingStage.idle,
    this.confirmed,
    this.failure,
    this.notificationId = 0,
    required this.days,
  });

  final SpaDetailStatus status;
  final SpaDetail? detail;
  final int serviceIndex;
  final String mode;
  final String pref;
  final int dayIndex;
  final String? slot;
  final List<SlotInfo> slots;
  final bool slotsLoading;
  final BookingQuote? quote;
  final bool quoteLoading;
  final BookingStage booking;
  final Booking? confirmed;
  final Failure? failure;
  final int notificationId;
  final List<DateTime> days;

  /// The chosen service; null while loading or when the spa lists none.
  SpaService? get service {
    final services = detail?.services ?? const <SpaService>[];
    return services.isEmpty
        ? null
        : services[serviceIndex.clamp(0, services.length - 1)];
  }

  /// Whether the chosen service can be done at the customer's home.
  bool get homeVisitOffered =>
      (detail?.spa.homeVisitAvailable ?? false) &&
      (service?.homeVisitAvailable ?? false);

  /// A time is picked and its price is on screen.
  bool get canBook =>
      slot != null &&
      quote != null &&
      !quoteLoading &&
      booking != BookingStage.processing;

  SpaDetailState copyWith({
    SpaDetailStatus? status,
    SpaDetail? Function()? detail,
    int? serviceIndex,
    String? mode,
    String? pref,
    int? dayIndex,
    String? Function()? slot,
    List<SlotInfo>? slots,
    bool? slotsLoading,
    BookingQuote? Function()? quote,
    bool? quoteLoading,
    BookingStage? booking,
    Booking? Function()? confirmed,
    Failure? Function()? failure,
    int? notificationId,
  }) {
    return SpaDetailState(
      status: status ?? this.status,
      detail: detail != null ? detail() : this.detail,
      serviceIndex: serviceIndex ?? this.serviceIndex,
      mode: mode ?? this.mode,
      pref: pref ?? this.pref,
      dayIndex: dayIndex ?? this.dayIndex,
      slot: slot != null ? slot() : this.slot,
      slots: slots ?? this.slots,
      slotsLoading: slotsLoading ?? this.slotsLoading,
      quote: quote != null ? quote() : this.quote,
      quoteLoading: quoteLoading ?? this.quoteLoading,
      booking: booking ?? this.booking,
      confirmed: confirmed != null ? confirmed() : this.confirmed,
      failure: failure != null ? failure() : this.failure,
      notificationId: notificationId ?? this.notificationId,
      days: days,
    );
  }

  @override
  List<Object?> get props => [
    status,
    detail,
    serviceIndex,
    mode,
    pref,
    dayIndex,
    slot,
    slots,
    slotsLoading,
    quote,
    quoteLoading,
    booking,
    confirmed,
    failure,
    notificationId,
  ];
}
