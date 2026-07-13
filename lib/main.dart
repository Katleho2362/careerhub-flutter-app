import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'router/app_router.dart'; // WAS: import 'screens/home_screen.dart';

void main() {
  runApp(const ProviderScope(child: CareerHubApp()));
}

class CareerHubApp extends StatelessWidget {
  const CareerHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF4338CA);
    final lightScheme = ColorScheme.fromSeed(seedColor: seedColor);
    final darkScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );

    return MaterialApp.router(
      // WAS: MaterialApp(
      title: 'CareerHub',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: lightScheme,
        scaffoldBackgroundColor: const Color(0xFFF7F7FB),
        textTheme: GoogleFonts.interTextTheme().copyWith(
          titleLarge: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: lightScheme.onSurface,
          ),
          titleMedium: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: lightScheme.onSurface,
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(0xFFF7F7FB),
          elevation: 0,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: lightScheme.onSurface,
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: darkScheme,
        scaffoldBackgroundColor: darkScheme.surface,
        textTheme: GoogleFonts.interTextTheme().copyWith(
          titleLarge: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: darkScheme.onSurface,
          ),
          titleMedium: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: darkScheme.onSurface,
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: darkScheme.surface,
          elevation: 0,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: darkScheme.onSurface,
          ),
        ),
      ),
      themeMode: ThemeMode.system,
      routerConfig: appRouter, // WAS: home: const HomeScreen(),
    );
  }
}
