import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'routing/app_router.dart';

class App extends StatelessWidget {
  final bool onboardingDone;
  const App({super.key, required this.onboardingDone});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '幼兒園查詢',
      theme: AppTheme.light,
      routerConfig: buildRouter(onboardingDone: onboardingDone),
      debugShowCheckedModeBanner: false,
    );
  }
}
