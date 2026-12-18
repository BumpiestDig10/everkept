/// Marks the time the app spends in a screen that it opened itself (camera,
/// photo picker, file picker, save dialog, share sheet), so that time does not
/// count towards the 5-minute auto-lock (D-10, `04_ARCHITECTURE.md` §5).
///
/// Wrap every such call in [run] (C-16).
class ExternalActivityGuard {
  int _depth = 0;

  /// True while at least one wrapped call is running.
  bool get active => _depth > 0;

  /// Runs [action] with [active] set. It is cleared again in `finally`, also
  /// when [action] throws. Calls may be nested.
  Future<T> run<T>(Future<T> Function() action) async {
    _depth++;
    try {
      return await action();
    } finally {
      _depth--;
    }
  }
}
