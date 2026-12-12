import 'app_language.dart';
import 'strings/account_strings.dart';
import 'strings/appearance_strings.dart';
import 'strings/auth_strings.dart';
import 'strings/bookings_strings.dart';
import 'strings/common_strings.dart';
import 'strings/dating_strings.dart';
import 'strings/dost_strings.dart';
import 'strings/events_strings.dart';
import 'strings/home_strings.dart';
import 'strings/language_strings.dart';
import 'strings/location_strings.dart';
import 'strings/notifications_strings.dart';
import 'strings/payments_strings.dart';
import 'strings/plus_strings.dart';
import 'strings/profile_strings.dart';
import 'strings/reviews_strings.dart';
import 'strings/safety_strings.dart';
import 'strings/saved_strings.dart';
import 'strings/shell_strings.dart';
import 'strings/spa_strings.dart';
import 'strings/stays_strings.dart';
import 'strings/verification_strings.dart';
import 'strings/web_strings.dart';

/// Every word the app shows, in one [language], grouped by feature. Read it
/// with `context.l10n` (from `app_strings_scope.dart`); outside the widget
/// tree, e.g. in a test finder, use [english] or [hinglish].
class AppStrings {
  AppStrings._(this.language)
    : common = CommonStrings(language),
      account = AccountStrings(language),
      languagePicker = LanguageStrings(language),
      appearance = AppearanceStrings(language),
      auth = AuthStrings(language),
      bookings = BookingsStrings(language),
      dating = DatingStrings(language),
      dost = DostStrings(language),
      events = EventsStrings(language),
      home = HomeStrings(language),
      location = LocationStrings(language),
      notifications = NotificationsStrings(language),
      payments = PaymentsStrings(language),
      plus = PlusStrings(language),
      profile = ProfileStrings(language),
      reviews = ReviewsStrings(language),
      safety = SafetyStrings(language),
      saved = SavedStrings(language),
      shell = ShellStrings(language),
      spa = SpaStrings(language),
      stays = StaysStrings(language),
      verification = VerificationStrings(language),
      web = WebStrings(language);

  final AppLanguage language;

  /// Shared words: errors, retry, close, search, form fields.
  final CommonStrings common;

  /// The language picker itself.
  final LanguageStrings languagePicker;

  final AccountStrings account;
  final AppearanceStrings appearance;
  final AuthStrings auth;
  final BookingsStrings bookings;
  final DatingStrings dating;
  final DostStrings dost;
  final EventsStrings events;
  final HomeStrings home;
  final LocationStrings location;
  final NotificationsStrings notifications;
  final PaymentsStrings payments;
  final PlusStrings plus;
  final ProfileStrings profile;
  final ReviewsStrings reviews;
  final SafetyStrings safety;
  final SavedStrings saved;
  final ShellStrings shell;
  final SpaStrings spa;
  final StaysStrings stays;
  final VerificationStrings verification;

  /// Words only the website shows.
  final WebStrings web;

  static final AppStrings english = AppStrings._(AppLanguage.english);
  static final AppStrings hinglish = AppStrings._(AppLanguage.hinglish);

  static AppStrings of(AppLanguage language) => switch (language) {
    AppLanguage.english => english,
    AppLanguage.hinglish => hinglish,
  };
}
