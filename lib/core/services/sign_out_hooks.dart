import 'dart:developer';

/// What features wipe from this phone when someone signs out, so the next
/// person on a shared phone starts clean (for example Rasa Dost's chats).
///
/// Features add a hook when they register; `AuthRepositoryImpl.signOut`
/// runs them all after the session itself is cleared.
class SignOutHooks {
  final List<Future<void> Function()> _hooks = [];

  void add(Future<void> Function() hook) => _hooks.add(hook);

  /// Runs every hook in the order added. One failing never stops the
  /// others or the sign-out.
  Future<void> runAll() async {
    for (final hook in List.of(_hooks)) {
      try {
        await hook();
      } catch (e) {
        log('[sign_out_hooks] a hook failed: $e');
      }
    }
  }
}
