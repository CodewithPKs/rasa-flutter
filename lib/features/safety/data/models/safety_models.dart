import '../../domain/entities/safety_entities.dart';

String _s(Object? v) => v?.toString() ?? '';

class TrustedContactModel {
  const TrustedContactModel({required this.name, required this.phone});
  final String name;
  final String phone;

  factory TrustedContactModel.fromJson(Map<String, dynamic> json) =>
      TrustedContactModel(name: _s(json['name']), phone: _s(json['phone']));

  Map<String, dynamic> toJson() => {'name': name, 'phone': phone};

  factory TrustedContactModel.fromEntity(TrustedContact e) =>
      TrustedContactModel(name: e.name, phone: e.phone);

  TrustedContact toEntity() => TrustedContact(name: name, phone: phone);
}

class HelplineModel {
  const HelplineModel({required this.label, required this.number});
  final String label;
  final String number;

  factory HelplineModel.fromJson(Map<String, dynamic> json) =>
      HelplineModel(label: _s(json['label']), number: _s(json['number']));

  Map<String, dynamic> toJson() => {'label': label, 'number': number};

  factory HelplineModel.fromEntity(Helpline e) =>
      HelplineModel(label: e.label, number: e.number);

  Helpline toEntity() => Helpline(label: label, number: number);
}

class SosReceiptModel {
  const SosReceiptModel({
    required this.id,
    this.contacts = const [],
    this.helplines = const [],
  });
  final String id;
  final List<TrustedContactModel> contacts;
  final List<HelplineModel> helplines;

  factory SosReceiptModel.fromJson(Map<String, dynamic> json) =>
      SosReceiptModel(
        id: _s(json['id']),
        contacts: (json['contacts'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(TrustedContactModel.fromJson)
            .toList(),
        helplines: (json['helplines'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(HelplineModel.fromJson)
            .toList(),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'contacts': contacts.map((c) => c.toJson()).toList(),
    'helplines': helplines.map((h) => h.toJson()).toList(),
  };

  factory SosReceiptModel.fromEntity(SosReceipt e) => SosReceiptModel(
    id: e.id,
    contacts: e.contacts.map(TrustedContactModel.fromEntity).toList(),
    helplines: e.helplines.map(HelplineModel.fromEntity).toList(),
  );

  /// Falls back to India's numbers if the server sent none.
  SosReceipt toEntity() => SosReceipt(
    id: id,
    contacts: contacts.map((c) => c.toEntity()).toList(),
    helplines: helplines.isEmpty
        ? kDefaultHelplines
        : helplines.map((h) => h.toEntity()).toList(),
  );
}

class BlockedUserModel {
  const BlockedUserModel({
    required this.userId,
    required this.name,
    this.photo = '',
    this.blockedAt,
  });
  final String userId;
  final String name;
  final String photo;
  final String? blockedAt;

  factory BlockedUserModel.fromJson(Map<String, dynamic> json) =>
      BlockedUserModel(
        userId: _s(json['userId']),
        name: _s(json['name']),
        photo: _s(json['photo']),
        blockedAt: json['blockedAt']?.toString(),
      );

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'name': name,
    'photo': photo,
    'blockedAt': blockedAt,
  };

  factory BlockedUserModel.fromEntity(BlockedUser e) => BlockedUserModel(
    userId: e.userId,
    name: e.name,
    photo: e.photo,
    blockedAt: e.blockedAt?.toUtc().toIso8601String(),
  );

  BlockedUser toEntity() => BlockedUser(
    userId: userId,
    name: name.isEmpty ? 'Rasa user' : name,
    photo: photo,
    blockedAt: blockedAt == null ? null : DateTime.tryParse(blockedAt!),
  );
}
