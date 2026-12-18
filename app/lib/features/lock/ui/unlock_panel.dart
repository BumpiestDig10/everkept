import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/security/app_lock_controller.dart';
import '../../../core/security/lockout_policy.dart';
import '../../../core/security/security_providers.dart';
import '../../../core/ui/pin_entry.dart';
import '../../../l10n/app_localizations.dart';

/// Asks for the PIN (or the fingerprint) and shows the wrong-PIN counter and
/// the lockout countdown. The caller decides what an unlock means: the lock
/// screen opens the journal, a settings flow reads a fresh key.
class UnlockPanel extends ConsumerStatefulWidget {
  /// Creates the panel. [onFingerprint] `null` hides the fingerprint button.
  const UnlockPanel({super.key, required this.onPin, this.onFingerprint});

  /// Called with the PIN; returns how it ended.
  final Future<UnlockResult> Function(String pin) onPin;

  /// Called when the fingerprint button is pressed.
  final Future<UnlockResult> Function()? onFingerprint;

  @override
  ConsumerState<UnlockPanel> createState() => _UnlockPanelState();
}

enum _Notice { wrongPin, fingerprintUnavailable, fingerprintOff, generic }

class _UnlockPanelState extends ConsumerState<UnlockPanel> {
  int _failCount = 0;
  DateTime? _waitUntil;
  Timer? _ticker;
  _Notice? _notice;
  AppError? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadStatus());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _loadStatus() async {
    final status = await ref.read(lockoutPolicyProvider).status();
    if (mounted) setState(() => _apply(status));
  }

  void _apply(LockoutStatus status) {
    _failCount = status.failCount;
    _ticker?.cancel();
    if (!status.isLocked) {
      _waitUntil = null;
      return;
    }
    _waitUntil = ref.read(clockProvider).now().add(status.remaining);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_remaining() == Duration.zero) {
          _waitUntil = null;
          _ticker?.cancel();
        }
      });
    });
  }

  Duration _remaining() {
    final until = _waitUntil;
    if (until == null) return Duration.zero;
    final left = until.difference(ref.read(clockProvider).now());
    return left.isNegative ? Duration.zero : left;
  }

  Future<void> _submit(String pin) async {
    setState(() => _busy = true);
    final result = await _guarded(() => widget.onPin(pin));
    if (!mounted) return;
    if (_goToKeyUnreadable(result)) return;
    setState(() {
      _busy = false;
      _error = result.error;
      switch (result.outcome) {
        case UnlockOutcome.success:
          _notice = null;
        case UnlockOutcome.wrongPin:
          _notice = _Notice.wrongPin;
          _apply(result.lockout!);
        case UnlockOutcome.lockedOut:
          _notice = null;
          _apply(result.lockout!);
        case UnlockOutcome.failed:
          _notice = _Notice.generic;
        case UnlockOutcome.cancelled:
        case UnlockOutcome.invalidated:
        case UnlockOutcome.unavailable:
          _notice = _Notice.fingerprintUnavailable;
      }
    });
  }

  /// Runs an unlock call so that the panel can never stay busy (MT-LOCK-04):
  /// an error that escapes it becomes a failed result, and the keypad and the
  /// fingerprint button work again.
  Future<UnlockResult> _guarded(Future<UnlockResult> Function() call) async {
    try {
      return await call();
    } on AppError catch (error) {
      return UnlockResult(UnlockOutcome.failed, error: error);
    } on Object {
      return const UnlockResult(UnlockOutcome.failed);
    }
  }

  Future<void> _fingerprint() async {
    setState(() => _busy = true);
    final result = await _guarded(widget.onFingerprint!);
    if (!mounted) return;
    if (_goToKeyUnreadable(result)) return;
    setState(() {
      _busy = false;
      _error = result.error;
      _notice = switch (result.outcome) {
        UnlockOutcome.success || UnlockOutcome.cancelled => null,
        UnlockOutcome.failed => _Notice.generic,
        UnlockOutcome.invalidated => _Notice.fingerprintOff,
        _ => _Notice.fingerprintUnavailable,
      };
    });
  }

  /// E-KEY-201 (the key or the database cannot be read) leads to its own
  /// screen (P2-T8); returns whether it did.
  bool _goToKeyUnreadable(UnlockResult result) {
    if (result.error?.kind != AppErrorKind.keyUnreadable) return false;
    context.go('/key-unreadable');
    return true;
  }

  static String _formatWait(Duration d) {
    final seconds = d.inSeconds + (d.inMilliseconds % 1000 > 0 ? 1 : 0);
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final ss = (seconds % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$ss' : '$m:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final remaining = _remaining();
    final waiting = remaining > Duration.zero;
    final notice = switch (_notice) {
      _Notice.wrongPin => texts.lock_wrongPin(_failCount),
      _Notice.fingerprintUnavailable => texts.lock_fingerprintUnavailable,
      _Notice.fingerprintOff => texts.lock_fingerprintTurnedOff,
      _Notice.generic => texts.error_generic,
      null => null,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (waiting)
          Text(
            texts.lock_tooManyTries(_formatWait(remaining)),
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
            textAlign: TextAlign.center,
          ),
        if (notice != null)
          Text(
            notice,
            style: TextStyle(color: theme.colorScheme.error),
            textAlign: TextAlign.center,
          ),
        if (_error != null && _notice == _Notice.generic)
          Text(_error!.code, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        PinEntry(enabled: !waiting && !_busy, onSubmit: _submit),
        const SizedBox(height: 8),
        if (widget.onFingerprint != null)
          TextButton.icon(
            onPressed: _busy ? null : _fingerprint,
            icon: const Icon(Icons.fingerprint),
            label: Text(texts.lock_useFingerprint),
          ),
      ],
    );
  }
}
