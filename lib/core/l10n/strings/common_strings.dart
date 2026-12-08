import '../localized_strings.dart';

/// Words shared by every screen and by the core widgets: errors, retry,
/// close, back, search and the form fields, in English and Hinglish.
class CommonStrings extends LocalizedStrings {
  const CommonStrings(super.language);

  String get somethingBroke => pick(
    en: 'Oops, something broke 😅',
    hinglish: 'Arre, kuch gadbad ho gayi 😅',
  );

  String get partDidNotLoad => pick(
    en: "This part didn't load. Go back and open it again.",
    hinglish: 'Ye hissa load nahi hua. Peeche jaake dobara kholo.',
  );

  String get checkNetAndRetry => pick(
    en: 'Check your internet and try again.',
    hinglish: 'Net check karo aur dobara try karo.',
  );

  String get noInternet =>
      pick(en: 'No internet connection.', hinglish: 'Internet nahi chal raha.');

  String get retry => pick(en: 'Retry', hinglish: 'Dobara try karo');
  String get tryAgain => pick(en: 'Try again', hinglish: 'Dobara try karo');
  String get close => pick(en: 'Close', hinglish: 'Band karo');
  String get back => pick(en: 'Back', hinglish: 'Peeche');
  String get cancel => pick(en: 'Cancel', hinglish: 'Cancel');
  String get save => pick(en: 'Save', hinglish: 'Save karo');
  String get done => pick(en: 'Done', hinglish: 'Ho gaya');
  String get gotIt => pick(en: 'Got it', hinglish: 'Theek hai');
  String get search => pick(en: 'Search', hinglish: 'Search karo');

  String searchFor(String what) =>
      pick(en: 'Search $what...', hinglish: '$what search karo...');

  String get searchWithPhoto =>
      pick(en: 'Search with a photo', hinglish: 'Photo se search karo');

  String get selectDate => pick(en: 'Select date', hinglish: 'Date chuno');
  String get selectTime => pick(en: 'Select time', hinglish: 'Time chuno');
  String get addValue => pick(en: 'Add value', hinglish: 'Add karo');

  String get typeAndPressDone => pick(
    en: 'Type and press done or +',
    hinglish: 'Likho aur done ya + dabao',
  );

  String addAtLeast(int min) => pick(
    en: 'Please add at least $min value${min == 1 ? '' : 's'}.',
    hinglish: 'Kam se kam $min add karo.',
  );

  String addAtMost(int max) => pick(
    en: 'Please add at most $max value${max == 1 ? '' : 's'}.',
    hinglish: 'Zyada se zyada $max add karo.',
  );

  // ----- what is wrong with a field; plain in both languages

  String get required =>
      pick(en: 'Please fill this in.', hinglish: 'Ye bharna zaroori hai.');

  String get phoneInvalid => pick(
    en: 'Enter a valid mobile number.',
    hinglish: 'Sahi mobile number daalo.',
  );

  String tooShort(int min) => pick(
    en: 'Write at least $min characters.',
    hinglish: 'Kam se kam $min characters likho.',
  );

  String atLeastNumber(String min) =>
      pick(en: 'Must be $min or more.', hinglish: '$min ya usse zyada daalo.');

  String get pickFutureTime => pick(
    en: 'Pick a time that is still to come.',
    hinglish: 'Aage ka time chuno.',
  );

  String stars(int count) =>
      pick(en: '$count star${count == 1 ? '' : 's'}', hinglish: '$count star');
}
