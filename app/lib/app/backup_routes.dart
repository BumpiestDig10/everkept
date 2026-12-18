import 'package:go_router/go_router.dart';

import '../features/backup/ui/backup_screen.dart';
import '../features/backup/ui/duplicate_compare_screen.dart';
import '../features/backup/ui/duplicate_list_screen.dart';
import '../features/backup/ui/restore_screen.dart';

/// The backup routes (Phase 8). They are put together here, not in
/// `router.dart`, to keep that file under 400 lines (C-11, owner Q-62).
List<RouteBase> backupRoutes() => <RouteBase>[
  GoRoute(
    path: '/more/backup',
    builder: (context, state) => const BackupScreen(),
  ),
  GoRoute(
    path: '/more/restore',
    builder: (context, state) => const RestoreScreen(),
    routes: <RouteBase>[
      GoRoute(
        path: 'duplicates',
        builder: (context, state) => const DuplicateListScreen(),
        routes: <RouteBase>[
          GoRoute(
            path: ':n',
            builder: (context, state) => DuplicateCompareScreen(
              index: int.tryParse(state.pathParameters['n']!) ?? -1,
            ),
          ),
        ],
      ),
    ],
  ),
];

/// The restore of the "data can't be unlocked" screen (E-KEY-201). It sits
/// outside the onboarding guard, like `/key-unreadable` (`02` §14 Import 7).
GoRoute keyRestoreRoute() => GoRoute(
  path: '/key-unreadable/restore',
  builder: (context, state) => const RestoreScreen(fromUnreadable: true),
);
