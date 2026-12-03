import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/services/sign_out_hooks.dart';

void main() {
  test('runs every hook in the order they were added', () async {
    final ran = <String>[];
    final hooks = SignOutHooks()
      ..add(() async => ran.add('first'))
      ..add(() async => ran.add('second'));

    await hooks.runAll();

    expect(ran, ['first', 'second']);
  });

  test('a failing hook never stops the others', () async {
    final ran = <String>[];
    final hooks = SignOutHooks()
      ..add(() async => throw StateError('storage is broken'))
      ..add(() async => ran.add('dost'));

    await hooks.runAll();

    expect(ran, ['dost']);
  });

  test('with no hooks it does nothing', () async {
    await SignOutHooks().runAll();
  });
}
