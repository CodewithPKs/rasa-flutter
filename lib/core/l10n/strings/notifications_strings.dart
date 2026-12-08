import '../localized_strings.dart';

/// Words on the notifications inbox, in English and Hinglish. Each
/// notification's own title and body come from the server.
class NotificationsStrings extends LocalizedStrings {
  const NotificationsStrings(super.language);

  /// On a notification that arrives while the app is open.
  String get open => pick(en: 'Open', hinglish: 'Dekho');

  String get title => pick(en: 'Notifications', hinglish: 'Notifications');

  String get markAllRead =>
      pick(en: 'Mark all read', hinglish: 'Sab read mark karo');

  /// The inbox didn't load and the failure has no words of its own.
  String get loadFailed => pick(
    en: 'Couldn’t load your notifications',
    hinglish: 'Notifications load nahi ho paaye',
  );

  String get empty =>
      pick(en: 'Nothing new yet', hinglish: 'Abhi kuch naya nahi');

  String get emptyHint => pick(
    en: 'News about your bookings, matches and stays will show up here.',
    hinglish: 'Bookings, matches aur stays ki khabar yahan dikhegi.',
  );

  String unread(int count) =>
      pick(en: '$count unread', hinglish: '$count naye');

  /// The bell's tooltip, read out by a screen reader too.
  String bell(int unreadCount) =>
      unreadCount == 0 ? title : '$title, ${unread(unreadCount)}';

  String get today => pick(en: 'Today', hinglish: 'Aaj');

  String get yesterday => pick(en: 'Yesterday', hinglish: 'Kal');
}
