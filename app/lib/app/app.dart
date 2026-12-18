import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/db/app_boot.dart';
import '../core/errors/app_error.dart';
import '../core/security/app_lock_controller.dart';
import '../l10n/app_localizations.dart';
import 'lifecycle.dart';
import 'router.dart';

/// The root widget: Material 3 teal theme (light/dark by system),
/// localization and the router. [boot] says how the app started.
class App extends ConsumerStatefulWidget {
  /// Creates the app. [router] can be replaced in tests.
  const App({super.key, required this.boot, this.router});

  /// How the app started: ready, locked or a fatal error.
  final BootResult boot;

  /// An optional router; the default is [buildRouter].
  final GoRouter? router;

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  GoRouter? _router;
  final ValueNotifier<int> _lockChanges = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    final boot = widget.boot;
    if (!_isFixedFatal(boot)) {
      ref.listenManual(appLockProvider, (previous, next) {
        if (previous?.phase != next.phase) _lockChanges.value++;
      });
      _router =
          widget.router ??
          buildRouter(
            initialLocation: switch (boot) {
              BootLocked() => '/lock',
              BootFatal() => '/key-unreadable',
              BootReady() => '/home',
            },
            redirect: (context, state) => lockRedirect(
              ref.read(appLockProvider),
              _visibleLocation(state),
            ),
            refreshListenable: _lockChanges,
          );
    }
  }

  /// The location the lock redirect judges. When the lock state changes, the
  /// router asks about the base location of the stack; a page pushed on top
  /// of it (the erase screen from Settings) is the one the user sees, so its
  /// location is used then (P9-T8, Q-84). A navigation to somewhere else is
  /// judged by its own target.
  String _visibleLocation(GoRouterState state) {
    final current = _router?.routerDelegate.currentConfiguration;
    if (current == null || state.matchedLocation != current.uri.path) {
      return state.matchedLocation;
    }
    return current.lastOrNull?.matchedLocation ?? state.matchedLocation;
  }

  /// E-KEY-201 at start has its own screen (P2-T8, owner Q-21); every other
  /// fatal error keeps the fixed fatal screen.
  static bool _isFixedFatal(BootResult boot) =>
      boot is BootFatal && boot.error.kind != AppErrorKind.keyUnreadable;

  @override
  void dispose() {
    _lockChanges.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      useMaterial3: true,
    );
    final darkTheme = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.teal,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
    );
    const delegates = <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ];
    final boot = widget.boot;
    if (boot is BootFatal && _isFixedFatal(boot)) {
      return MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        theme: theme,
        darkTheme: darkTheme,
        themeMode: ThemeMode.system,
        localizationsDelegates: delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: _FatalScreen(error: boot.error),
      );
    }
    return AppLifecycleHost(
      child: MaterialApp.router(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        theme: theme,
        darkTheme: darkTheme,
        themeMode: ThemeMode.system,
        localizationsDelegates: delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: _router,
      ),
    );
  }
}

/// The screen for an error that stops the app. E-DB-101 has its own title; the
/// error code (not translated) is always shown.
class _FatalScreen extends StatelessWidget {
  const _FatalScreen({required this.error});

  final AppError error;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (error.kind == AppErrorKind.cipherMissing)
                Text(
                  texts.boot_fatalCipherMissingTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
              Text(error.code, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
