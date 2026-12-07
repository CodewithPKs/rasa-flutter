import '../localized_strings.dart';

/// Words on the notifications inbox, in English and Hinglish. Each
/// notification's own title and body come from the server.
class NotificationsStrings extends LocalizedStrings {
  const NotificationsStrings(super.language);

  String get title => pick(en: 'Notifications', hinglish: 'Notifications');

  String get markAllRead =>
      pick(en: 'Mark all read', hinglish: 'Sab read mark karo');

  /// The inbox didn't load and the failure has no words of its own.
  String get loadFailed => pick(
    en: 'Couldn’t load your notifications',
    hinglish: 'Notifications load nahi ho paaye',
  );

  String get empty =>
      pick(en: 'Nothing new yet 🔔', hinglish: 'Abhi kuch naya nahi 🔔');
}
