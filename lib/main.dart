import 'package:eventmanagementapp/splashscreen.dart';
import 'package:eventmanagementapp/walkthrough.dart';
import 'package:eventmanagementapp/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

import 'create account.dart';
import 'home.dart';
import 'login.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load saved theme
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('dark_mode') ?? false;

  // Theme controller
  final themeNotifier = ValueNotifier<ThemeMode>(
    isDark ? ThemeMode.dark : ThemeMode.light,
  );

  runApp(MyApp(themeNotifier: themeNotifier));
}

class MyApp extends StatelessWidget {
  final ValueNotifier<ThemeMode> themeNotifier;

  const MyApp({
    super.key,
    required this.themeNotifier,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: themeNotifier,
        builder: (context, currentMode, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,

            // Current Theme Mode
            themeMode: currentMode,

            // ================= LIGHT THEME =================
            theme: ThemeData.light().copyWith(
              scaffoldBackgroundColor: Colors.white,

              cardColor: Colors.white,

              dividerColor: Colors.grey.shade300,

              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.white,
                elevation: 0,
                iconTheme: IconThemeData(color: Colors.black),
                titleTextStyle: TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              colorScheme: ColorScheme.light(
                primary: const Color(0xFFCC2222),
                secondary: const Color(0xFFCC2222),
              ),

              switchTheme: SwitchThemeData(
                thumbColor: WidgetStateProperty.all(
                  const Color(0xFFCC2222),
                ),
                trackColor: WidgetStateProperty.all(
                  const Color(0xFFCC2222).withOpacity(0.4),
                ),
              ),

              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFCC2222),
                  foregroundColor: Colors.white,
                ),
              ),

              textTheme: GoogleFonts.poppinsTextTheme(
                ThemeData.light().textTheme,
              ).apply(
                bodyColor: Colors.black,
                displayColor: Colors.black,
              ),
            ),

            // ================= DARK THEME =================
            darkTheme: ThemeData.dark().copyWith(
              scaffoldBackgroundColor: const Color(0xFF121212),

              cardColor: const Color(0xFF1E1E1E),

              dividerColor: Colors.grey.shade800,

              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF121212),
                elevation: 0,
                iconTheme: IconThemeData(color: Colors.white),
                titleTextStyle: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              colorScheme: ColorScheme.dark(
                primary: const Color(0xFFCC2222),
                secondary: const Color(0xFFCC2222),
              ),

              switchTheme: SwitchThemeData(
                thumbColor: WidgetStateProperty.all(
                  const Color(0xFFCC2222),
                ),
                trackColor: WidgetStateProperty.all(
                  const Color(0xFFCC2222).withOpacity(0.4),
                ),
              ),

              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFCC2222),
                  foregroundColor: Colors.white,
                ),
              ),

              textTheme: GoogleFonts.poppinsTextTheme(
                ThemeData.dark().textTheme,
              ).apply(
                bodyColor: Colors.white,
                displayColor: Colors.white,
              ),
            ),

            // ================= ROUTES =================
            initialRoute: '/',

            routes: {
              '/': (context) => SplashScreen(),

              '/walkthrough': (context) => WalkthroughScreen(),

              '/login': (context) => LoginScreen(),

              '/home': (context) => HomeScreen(
                themeNotifier: themeNotifier,
              ),

              '/create': (context) => CreateScreen(),
            },
          );
        },
      ),
    );
  }
}