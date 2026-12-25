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

  final curriculum = await CurriculumLoader.loadFromAssets();
  final database = await AppDatabase.open();
  final store = await AppStore.create(
    curriculum: curriculum,
    database: database,
  );

  runApp(NetOpsApp(store: store));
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
          SystemChrome.setSystemUIOverlayStyle(
            SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness:
                  isDark ? Brightness.light : Brightness.dark,
              systemNavigationBarColor:
                  isDark ? AppPalette.dark.surface : AppPalette.light.surface,
              systemNavigationBarIconBrightness:
                  isDark ? Brightness.light : Brightness.dark,
            ),
          );

          return MaterialApp(
            title: 'NetOps Field Manual',
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(AppPalette.light, Brightness.light),
            darkTheme: buildAppTheme(AppPalette.dark, Brightness.dark),
            themeMode: store.themeMode,
            home: const HomeShell(),
          );
        },
      ),
    );
  }
}
