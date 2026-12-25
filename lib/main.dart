import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/curriculum_loader.dart';
import 'db/app_database.dart';
import 'screens/home_shell.dart';
import 'state/app_store.dart';
import 'theme/app_theme.dart';
import 'theme/app_tokens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    final curriculum = await CurriculumLoader.loadFromAssets();
    final database = await AppDatabase.openStorage();
    final store = await AppStore.create(
      curriculum: curriculum,
      database: database,
    );

    runApp(NetOpsApp(store: store));
  } catch (error) {
    runApp(_StartupErrorApp(message: error.toString()));
  }
}

class NetOpsApp extends StatelessWidget {
  const NetOpsApp({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return AppStoreScope(
      store: store,
      child: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final isDark = store.themeMode == ThemeMode.dark;
          final overlayStyle = SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
            systemNavigationBarColor:
                isDark ? AppPalette.dark.surface : AppPalette.light.surface,
            systemNavigationBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
          );

          return MaterialApp(
            title: 'NetOps Field Manual',
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(AppPalette.light, Brightness.light),
            darkTheme: buildAppTheme(AppPalette.dark, Brightness.dark),
            themeMode: store.themeMode,
            builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
              value: overlayStyle,
              child: child ?? const SizedBox.shrink(),
            ),
            home: const HomeShell(),
          );
        },
      ),
    );
  }
}

class _StartupErrorApp extends StatelessWidget {
  const _StartupErrorApp({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.dark;
    return MaterialApp(
      title: 'NetOps Field Manual',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(palette, Brightness.dark),
      home: Scaffold(
        backgroundColor: palette.bg,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: palette.danger, width: 1),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: palette.dangerText,
                          size: 22,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          'Startup Failed',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'NetOps Field Manual could not initialize local '
                      'curriculum or storage. Please close and reopen the app.',
                      style: TextStyle(
                        fontSize: 14,
                        color: palette.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SelectableText(
                      message,
                      style: monoTextStyle(
                        palette,
                        fontSize: 12,
                        color: palette.dangerText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
