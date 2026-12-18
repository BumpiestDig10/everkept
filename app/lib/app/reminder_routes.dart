import 'package:go_router/go_router.dart';

import '../features/reminders/domain/reminder_models.dart';
import '../features/reminders/ui/reminder_form_screen.dart';
import '../features/reminders/ui/reminders_screen.dart';

/// The reminder routes (Phase 9). They are put together here, not in
/// `router.dart`, to keep that file under 400 lines (C-11, owner Q-62).
List<RouteBase> reminderRoutes() => <RouteBase>[
  GoRoute(
    path: '/more/reminders',
    builder: (context, state) => const RemindersScreen(),
    routes: <RouteBase>[
      GoRoute(
        path: 'new',
        builder: (context, state) => ReminderFormScreen(
          type:
              ReminderType.fromKey(state.uri.queryParameters['type'] ?? '') ??
              ReminderType.water,
        ),
      ),
      GoRoute(
        path: ':id/edit',
        builder: (context, state) =>
            ReminderFormScreen(reminderId: state.pathParameters['id']),
      ),
    ],
  ),
];
