import 'package:go_router/go_router.dart';

import '../features/symptoms/ui/symptom_detail_screen.dart';
import '../features/symptoms/ui/symptom_form_screen.dart';
import '../features/symptoms/ui/symptoms_screen.dart';
import '../features/timers/ui/running_timers_section.dart';

/// The symptom routes (5E): the list, `new`, the detail and `:id/edit`. `new`
/// is listed before `:id`. They are put together here, not in `router.dart`,
/// to keep that file under 400 lines (C-11, owner Q-51); the detail screen gets
/// the running-timer banner from here because feature folders may not import
/// each other's `ui/`.
List<RouteBase> symptomRoutes() => <RouteBase>[
  GoRoute(
    path: '/records/symptoms',
    builder: (context, state) => const SymptomsScreen(),
    routes: <RouteBase>[
      GoRoute(
        path: 'new',
        builder: (context, state) => const SymptomFormScreen(),
      ),
      GoRoute(
        path: ':id',
        builder: (context, state) => SymptomDetailScreen(
          symptomId: state.pathParameters['id']!,
          timerBanner: (context, id) => RunningTimersSection(onlyRecordId: id),
        ),
        routes: <RouteBase>[
          GoRoute(
            path: 'edit',
            builder: (context, state) =>
                SymptomFormScreen(symptomId: state.pathParameters['id']),
          ),
        ],
      ),
    ],
  ),
];
