import 'package:flutter/material.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

class DailyWorkApp extends StatelessWidget {
  const DailyWorkApp({super.key, required this.openAlarm});

  /// True when a full-screen intent or a notification tap started the app.
  final bool openAlarm;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'DailyWork',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      routerConfig: buildRouter(openAlarm: openAlarm),
    );
  }
}
