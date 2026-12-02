import 'package:flutter/services.dart';

/// Screenshot and screen-recording protection while people's photos are on
/// screen. Screens [hold] it while visible and [release] it when they leave;
/// protection stays on while anyone holds it. On Android this toggles
/// FLAG_SECURE (MainActivity, channel `rasa/screen_guard`); elsewhere it does
/// nothing.
abstract interface class ScreenGuard {
  void hold();
  void release();
}

class ChannelScreenGuard implements ScreenGuard {
  const ChannelScreenGuard();

  static const _channel = MethodChannel('rasa/screen_guard');

  /// How many visible screens want protection (shared by every instance).
  static int _holders = 0;

  @override
  void hold() {
    _holders++;
    if (_holders == 1) _set(on: true);
  }

  @override
  void release() {
    if (_holders == 0) return;
    _holders--;
    if (_holders == 0) _set(on: false);
  }

  Future<void> _set({required bool on}) async {
    try {
      await _channel.invokeMethod<bool>('secure', {'on': on});
    } catch (_) {
      // Not available (tests, other platforms): protection is best effort.
    }
  }
}
