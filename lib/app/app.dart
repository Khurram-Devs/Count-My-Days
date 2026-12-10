import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/models/settings.dart';
import '../core/theme/still_theme.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../state/providers.dart';
import 'shell.dart';

class StilllivingApp extends ConsumerWidget {
  const StilllivingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Settings settings = ref.watch(settingsProvider);
    return MaterialApp(
      title: 'Stillliving',
      debugShowCheckedModeBanner: false,
      theme: StillTheme.light(),
      darkTheme: StillTheme.dark(),
      themeMode: settings.themeMode,
      themeAnimationDuration: const Duration(milliseconds: 250),
      home: const RootGate(),
    );
  }
}

class RootGate extends ConsumerWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Settings settings = ref.watch(settingsProvider);
    if (!settings.onboardingComplete) {
      return const OnboardingScreen();
    }
    return const AppShell();
  }
}
