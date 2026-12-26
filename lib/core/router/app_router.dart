import 'package:go_router/go_router.dart';

import '../../features/alarm/presentation/alarm_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/tasks/presentation/pending_list_screen.dart';
import '../../features/tasks/presentation/task_edit_screen.dart';

GoRouter buildRouter({required bool openAlarm}) {
  return GoRouter(
    // A full-screen intent brings the app up straight on the alarm.
    initialLocation: openAlarm ? '/alarm' : '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => const PendingListScreen()),
      GoRoute(path: '/alarm', builder: (_, __) => const AlarmScreen()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
      GoRoute(
        path: '/task/:id',
        builder: (_, state) => TaskEditScreen(
          taskId: int.parse(state.pathParameters['id']!),
        ),
      ),
    ],
  );
}
