import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'domain/entities/app_theme_mode.dart';
import 'presentation/providers/app_providers.dart';
import 'presentation/router/app_router.dart';
import 'presentation/theme/app_theme.dart';

class DigitraApp extends ConsumerStatefulWidget {
  const DigitraApp({super.key});

  @override
  ConsumerState<DigitraApp> createState() => _DigitraAppState();
}

class _DigitraAppState extends ConsumerState<DigitraApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(usagePermissionProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final selectedTheme = ref.watch(appThemeModeProvider).value;
    final themeMode = switch (selectedTheme) {
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    return MaterialApp.router(
      title: 'Digitra',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
