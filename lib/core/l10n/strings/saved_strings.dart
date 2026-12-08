import '../localized_strings.dart';

/// Words for saved and recently opened places, in English and Hinglish.
class SavedStrings extends LocalizedStrings {
  const SavedStrings(super.language);

  String get title => pick(en: 'Saved', hinglish: 'Saved');

  String get rowHint => pick(
    en: 'Places you want to come back to',
    hinglish: 'Jahan dobara aana hai',
  );

  String get save => pick(en: 'Save', hinglish: 'Save karo');

  String get remove =>
      pick(en: 'Remove from saved', hinglish: 'Saved se hatao');

  String get emptyTitle =>
      pick(en: 'Nothing saved yet', hinglish: 'Abhi kuch save nahi hai');

  String get emptyBody => pick(
    en: 'Tap the heart on a spa, event or stay to keep it here.',
    hinglish: 'Kisi spa, event ya stay ka heart dabao, yahan mil jayega.',
  );

  String get recent => pick(en: 'Recently viewed', hinglish: 'Abhi abhi dekha');

  String get spa => pick(en: 'Spa', hinglish: 'Spa');
  String get event => pick(en: 'Event', hinglish: 'Event');
  String get stay => pick(en: 'Stay', hinglish: 'Stay');
}
