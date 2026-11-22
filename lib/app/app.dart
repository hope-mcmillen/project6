import 'package:flutter/material.dart';

import '../core/logging/app_log.dart';
import '../core/theme/app_theme.dart';
import 'age_confirmation.dart';
import 'app_dependencies.dart';
import 'connection_status.dart';
import 'startup_gate.dart';

class FitCheckApp extends StatelessWidget {
  const FitCheckApp({
    super.key,
    this.ageConfirmation = const AgeConfirmation(),
    this.connection = const DeviceConnectionStatus(),
  });

  final AgeConfirmation ageConfirmation;
  final ConnectionStatus connection;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'FitCheck AI',
    debugShowCheckedModeBanner: false,
    navigatorObservers: [AppNavigatorObserver()],
    theme: buildAppTheme(Brightness.light),
    darkTheme: buildAppTheme(Brightness.dark),
    // Above the navigator, so every route can reach these.
    builder: (context, child) => AppDependencies(
      ageConfirmation: ageConfirmation,
      connection: connection,
      child: child ?? const SizedBox.shrink(),
    ),
    home: const StartupGate(),
  );
}
