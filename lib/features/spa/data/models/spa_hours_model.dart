import '../../domain/entities/spa.dart';

/// One `workingHours` entry of a spa: `{weekday, open, close, closed}`.
class SpaHoursModel {
  const SpaHoursModel({
    required this.weekday,
    required this.open,
    required this.close,
    this.closed = false,
  });

  final int weekday;
  final String open;
  final String close;
  final bool closed;

  factory SpaHoursModel.fromJson(Map<String, dynamic> json) => SpaHoursModel(
    weekday: (json['weekday'] as num? ?? 0).toInt(),
    open: (json['open'] ?? '').toString(),
    close: (json['close'] ?? '').toString(),
    closed: json['closed'] == true,
  );

  Map<String, dynamic> toJson() => {
    'weekday': weekday,
    'open': open,
    'close': close,
    'closed': closed,
  };

  factory SpaHoursModel.fromEntity(SpaHours e) => SpaHoursModel(
    weekday: e.weekday,
    open: e.open,
    close: e.close,
    closed: e.closed,
  );

  SpaHours toEntity() =>
      SpaHours(weekday: weekday, open: open, close: close, closed: closed);
}
