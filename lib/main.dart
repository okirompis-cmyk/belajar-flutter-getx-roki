import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app/routes/app_pages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const KasirWarungApp());
}

class KasirWarungApp extends StatelessWidget {
  const KasirWarungApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Kasir ROCHIS',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en'), Locale('id')],
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      theme: _rochisTheme(),
    );
  }
}

ThemeData _rochisTheme() {
  const primary = Color(0xFFF59E0B);
  const accent = Color(0xFFFFA000);
  const dark = Color(0xFF5C2A10);
  const secondary = Color(0xFFD93B2B);
  const background = Color(0xFFFFFDF7);
  const warmBackground = Color(0xFFFFF9EE);
  const shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(16)),
  );
  final colors = ColorScheme.fromSeed(seedColor: primary).copyWith(
    primary: primary,
    onPrimary: const Color(0xFF301500),
    primaryContainer: const Color(0xFFFFE4B0),
    onPrimaryContainer: dark,
    secondary: secondary,
    secondaryContainer: const Color(0xFFFFE8E2),
    onSecondaryContainer: const Color(0xFF962416),
    surface: Colors.white,
    surfaceContainerLow: warmBackground,
    onSurface: dark,
  );
  return ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(
      backgroundColor: warmBackground,
      foregroundColor: dark,
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: Color(0xFFF3E5D5)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: shape),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: warmBackground,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: accent,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          color: dark,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w500,
        ),
      ),
    ),
  );
}
