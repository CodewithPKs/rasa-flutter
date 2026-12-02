import '../../domain/entities/app_notification.dart';

class AppNotificationModel {
  const AppNotificationModel(this.n);
  final AppNotification n;

  factory AppNotificationModel.fromJson(Map<String, dynamic> j) {
    final data = j['data'];
    return AppNotificationModel(
      AppNotification(
        id: (j['_id'] ?? j['id'] ?? '').toString(),
        type: (j['type'] ?? '').toString(),
        title: (j['title'] ?? '').toString(),
        body: (j['body'] ?? '').toString(),
        data: data is Map
            ? data.map((k, v) => MapEntry(k.toString(), v.toString()))
            : const {},
        read: j['readAt'] != null,
        createdAt: DateTime.tryParse((j['createdAt'] ?? '').toString()),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': n.id,
    'type': n.type,
    'title': n.title,
    'body': n.body,
    'data': n.data,
    'readAt': n.read ? (n.createdAt ?? DateTime(2000)).toIso8601String() : null,
    'createdAt': n.createdAt?.toIso8601String(),
  };

  factory AppNotificationModel.fromEntity(AppNotification e) =>
      AppNotificationModel(e);
  AppNotification toEntity() => n;
}
