import 'package:flutter/foundation.dart';
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/services/networking/networking.dart';

/// Sends a short report of errors the user never sees as a message (widgets
/// that fail to build, uncaught async errors) so release-only crashes show up
/// on the server. Never throws, skips repeats, and sends at most [maxPerRun]
/// reports per app run.
class ErrorReporter {
  ErrorReporter({required Networking networking, this.maxPerRun = 20})
    : _net = networking;

  final Networking _net;
  final int maxPerRun;
  final Set<int> _seen = {};

  static String _clip(String s, int max) =>
      s.length <= max ? s : s.substring(0, max);

  Future<void> report(
    Object error,
    StackTrace? stack, {
    String context = '',
    bool fatal = false,
  }) async {
    final message = error.toString();
    final trace = stack?.toString() ?? '';
    final key = Object.hash(message, trace.split('\n').take(4).join('\n'));
    if (_seen.contains(key) || _seen.length >= maxPerRun) return;
    _seen.add(key);
    try {
      await _net.postAPICall(
        endpoint: Endpoints.clientErrors,
        data: {
          'message': _clip(message, 500),
          'stack': _clip(trace, 4000),
          'context': _clip(context, 200),
          'fatal': fatal,
          'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
          'release': kReleaseMode,
        },
      );
    } catch (_) {
      // Reporting must never break the app.
    }
  }
}
