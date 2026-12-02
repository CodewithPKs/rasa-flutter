import 'package:flutter_contacts/flutter_contacts.dart';

/// The phone's address book, read only for "Hide me from my contacts". The
/// only file that imports `flutter_contacts`.
abstract interface class ContactBook {
  /// Every phone number in the address book, or null when the person
  /// declined the contacts permission.
  Future<List<String>?> phoneNumbers();
}

class DeviceContactBook implements ContactBook {
  const DeviceContactBook();

  @override
  Future<List<String>?> phoneNumbers() async {
    var status = await FlutterContacts.permissions.check(PermissionType.read);
    if (status != PermissionStatus.granted &&
        status != PermissionStatus.limited) {
      status = await FlutterContacts.permissions.request(PermissionType.read);
    }
    if (status != PermissionStatus.granted &&
        status != PermissionStatus.limited) {
      return null;
    }
    final contacts = await FlutterContacts.getAll(
      properties: {ContactProperty.phone},
    );
    final numbers = <String>{};
    for (final c in contacts) {
      for (final p in c.phones) {
        final n = (p.normalizedNumber?.isNotEmpty ?? false)
            ? p.normalizedNumber!
            : p.number;
        if (n.replaceAll(RegExp(r'\D'), '').length >= 10) numbers.add(n);
      }
    }
    return numbers.take(2000).toList();
  }
}
