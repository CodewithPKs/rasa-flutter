import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Hands a job to another app on the phone: the dialer, SMS, WhatsApp, maps,
/// or the share sheet. The only file that imports `url_launcher` or
/// `share_plus`. Every method returns false when no app could take it, so
/// the caller can show a fallback instead of failing silently.
abstract interface class ExternalActions {
  /// Opens the dialer with [number] filled in (the person presses call).
  Future<bool> call(String number);

  /// Opens the SMS app to [numbers] with [body] typed in.
  Future<bool> sms(List<String> numbers, String body);

  /// Opens a WhatsApp chat with [phone] (E.164 digits, no '+') and [body].
  Future<bool> whatsApp(String phone, String body);

  /// Opens a web link (maps, help pages) in the browser or its app.
  Future<bool> openUrl(String url);

  /// The phone's share sheet with [text].
  Future<void> share(String text, {String? subject});
}

class DeviceExternalActions implements ExternalActions {
  const DeviceExternalActions();

  Future<bool> _launch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> call(String number) =>
      _launch(Uri(scheme: 'tel', path: number.replaceAll(' ', '')));

  @override
  Future<bool> sms(List<String> numbers, String body) {
    final to = numbers.map((n) => n.startsWith('+') ? n : '+$n').join(',');
    return _launch(
      Uri(scheme: 'sms', path: to, queryParameters: {'body': body}),
    );
  }

  @override
  Future<bool> whatsApp(String phone, String body) => _launch(
    Uri.https('wa.me', '/${phone.replaceAll('+', '')}', {'text': body}),
  );

  @override
  Future<bool> openUrl(String url) {
    final uri = Uri.tryParse(url);
    return uri == null ? Future.value(false) : _launch(uri);
  }

  @override
  Future<void> share(String text, {String? subject}) async {
    await SharePlus.instance.share(ShareParams(text: text, subject: subject));
  }
}
