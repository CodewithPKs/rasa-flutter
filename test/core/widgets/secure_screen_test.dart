import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/services/screen_guard.dart';
import 'package:rasa/core/widgets/secure_screen.dart';

class _Guard implements ScreenGuard {
  int holders = 0;
  @override
  void hold() => holders++;
  @override
  void release() => holders--;
}

void main() {
  testWidgets('holds while active, lets go when hidden or gone', (
    tester,
  ) async {
    final guard = _Guard();
    Widget at({required bool active}) =>
        SecureScreen(active: active, guard: guard, child: const SizedBox());

    await tester.pumpWidget(at(active: false));
    expect(guard.holders, 0);
    await tester.pumpWidget(at(active: true));
    expect(guard.holders, 1);
    await tester.pumpWidget(at(active: true));
    expect(guard.holders, 1, reason: 'a rebuild does not hold twice');
    await tester.pumpWidget(at(active: false));
    expect(guard.holders, 0);
    await tester.pumpWidget(at(active: true));
    await tester.pumpWidget(const SizedBox());
    expect(guard.holders, 0, reason: 'leaving the tree releases');
  });

  testWidgets('the channel guard stays on while any screen holds it', (
    tester,
  ) async {
    final sent = <bool>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('rasa/screen_guard'),
      (call) async {
        sent.add((call.arguments as Map)['on'] as bool);
        return true;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('rasa/screen_guard'),
        null,
      ),
    );

    const guard = ChannelScreenGuard();
    guard
      ..hold() // Discover
      ..hold() // a chat on top
      ..release(); // chat closed: Discover still visible
    await tester.pump();
    expect(sent, [true]);
    guard.release(); // left Discover
    await tester.pump();
    expect(sent, [true, false]);
    guard.release(); // an extra release never goes negative
    guard.hold();
    await tester.pump();
    expect(sent, [true, false, true]);
    guard.release();
    await tester.pump();
  });
}
