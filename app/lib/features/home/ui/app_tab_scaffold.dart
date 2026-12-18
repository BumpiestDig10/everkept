import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/security/app_lock_controller.dart';
import '../../../l10n/app_localizations.dart';

/// The frame of the four main tabs (`03_UI_SCREENS.md` §1): an app bar with
/// the profile switcher chip on the left and the Lock now icon on the right
/// (only when the lock is on), the tab's [body], and the bottom navigation.
class AppTabScaffold extends ConsumerWidget {
  /// Creates the frame. [index] is 0 Today, 1 Records, 2 Timeline, 3 More.
  /// [profileChip] is the profile switcher chip; the router passes it in
  /// because feature folders may not import each other's `ui/`.
  const AppTabScaffold({
    super.key,
    required this.index,
    required this.profileChip,
    required this.body,
  });

  /// The selected tab.
  final int index;

  /// The widget at the left of the app bar.
  final Widget profileChip;

  /// The content of the tab.
  final Widget body;

  /// The path of each tab, in order.
  static const List<String> paths = ['/home', '/records', '/timeline', '/more'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final lockOn = ref.watch(appLockProvider.select((s) => s.lockOn));
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Align(
          alignment: AlignmentDirectional.centerStart,
          child: profileChip,
        ),
        actions: [
          if (lockOn)
            IconButton(
              tooltip: texts.home_lockNowTooltip,
              icon: const Icon(Icons.lock_outline),
              onPressed: () => ref.read(appLockProvider.notifier).lock(),
            ),
        ],
      ),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) {
          if (value != index) context.go(paths[value]);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.today_outlined),
            selectedIcon: const Icon(Icons.today),
            label: texts.nav_today,
          ),
          NavigationDestination(
            icon: const Icon(Icons.folder_outlined),
            selectedIcon: const Icon(Icons.folder),
            label: texts.nav_records,
          ),
          NavigationDestination(
            icon: const Icon(Icons.timeline_outlined),
            selectedIcon: const Icon(Icons.timeline),
            label: texts.nav_timeline,
          ),
          NavigationDestination(
            icon: const Icon(Icons.more_horiz),
            label: texts.nav_more,
          ),
        ],
      ),
    );
  }
}
