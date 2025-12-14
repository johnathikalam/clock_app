import 'package:alarm_clock/Providers/theme_provider.dart';
import 'package:alarm_clock/Services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'Screens/main_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init(); // Initialize the service
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black),
          titleTextStyle:
              TextStyle(color: Colors.black, fontSize: 35, fontFamily: 'Kanit'),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: Colors.black,
          unselectedItemColor: Colors.black54,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.black),
          bodyMedium: TextStyle(color: Colors.black87),
        ),
        colorScheme: const ColorScheme.light(
          background: Colors.white,
          primary: Colors.white,
          secondary: Colors.white70,
          onSecondary: Colors.black,
          surface: Color(0xFFF0F0F0), // For card backgrounds
        ),
        cardColor: const Color(0xFFF0F0F0),
        dialogBackgroundColor: Colors.white,
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF2D2F41),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF2D2F41),
          elevation: 0,
          iconTheme: IconThemeData(color: Color(0xFFEAECFF)),
          titleTextStyle:
              TextStyle(color: Color(0xFFEAECFF), fontSize: 35, fontFamily: 'Kanit'),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF2D2F41),
          selectedItemColor: Colors.white,
          unselectedItemColor: Color(0xFFEAECFF),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white70),
        ),
        colorScheme: const ColorScheme.dark(
          background: Color(0xFF2D2F41),
          primary: Color(0xFF2D2F41),
          secondary: Colors.white70,
          onSecondary: Color(0xFF2D2F41),
          surface: Color(0xFF3C3F58), // For card backgrounds
        ),
        cardColor: const Color(0xFF3C3F58),
        dialogBackgroundColor: const Color(0xFF3C3F58),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: Color(0xFF2D2F41),
        ),
      ),
      themeMode: themeMode,
      home: const MainScreen(),
    );
  }
}
