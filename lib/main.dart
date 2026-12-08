import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:inventory_app/config/router/router_config.dart';
import 'package:inventory_app/config/theme/app_theme.dart';
import 'package:inventory_app/database/database_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

const _darkModeKey = 'dark_mode';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) databaseFactory = databaseFactoryFfiWeb;
  await DatabaseHelper.instance.database;

  final prefs = await SharedPreferences.getInstance();
  runApp(MainApp(isDark: prefs.getBool(_darkModeKey) ?? false));
}

class MainApp extends StatefulWidget {
  final bool isDark;

  const MainApp({super.key, required this.isDark});

  static MainAppState of(BuildContext context) =>
      context.findAncestorStateOfType<MainAppState>()!;

  @override
  State<MainApp> createState() => MainAppState();
}

class MainAppState extends State<MainApp> {
  late bool isDark = widget.isDark;

  Future<void> toggleTheme() async {
    setState(() => isDark = !isDark);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Inventario',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      routerConfig: appRouter,
    );
  }
}
