import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';
import 'core/theme/still_palette.dart';
import 'core/theme/still_theme.dart';
import 'state/providers.dart';

Future<void> main() async {
  final BootstrapResult result;
  try {
    result = await bootstrap();
  } on Object catch (error, stackTrace) {
    runApp(StartupFailureApp(error: error, stackTrace: stackTrace));
    return;
  }

  runApp(
    ProviderScope(
      overrides: [
        initialSnapshotProvider.overrideWithValue(result.snapshot),
        appRepositoryProvider.overrideWithValue(result.repository),
        reminderServiceProvider.overrideWithValue(result.reminders),
        homeWidgetServiceProvider.overrideWithValue(result.homeWidget),
        appVersionProvider.overrideWithValue(result.appVersion),
      ],
      child: const StilllivingApp(),
    ),
  );
}

/// Shown only when local storage or platform initialisation fails outright.
class StartupFailureApp extends StatelessWidget {
  const StartupFailureApp({
    super.key,
    required this.error,
    required this.stackTrace,
  });

  final Object error;
  final StackTrace stackTrace;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stillliving',
      debugShowCheckedModeBanner: false,
      theme: StillTheme.light(),
      darkTheme: StillTheme.dark(),
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Builder(
                builder: (BuildContext context) {
                  final StillPalette palette = context.still;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: palette.ember,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'STILLLIVING',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: palette.muted,
                                  letterSpacing: 1.6,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'Stillliving could not open its local storage.',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Your data stays on this device. Restart the app to try '
                        'again. If this keeps happening, export a backup from '
                        'another device or reinstall the app.',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: palette.muted),
                      ),
                      if (kDebugMode) ...<Widget>[
                        const SizedBox(height: 20),
                        Text(
                          error.toString(),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: palette.danger),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
