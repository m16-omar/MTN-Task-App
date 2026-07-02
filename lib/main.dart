import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/time_entry_provider.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    ChangeNotifierProvider(
      create: (_) => TimeEntryProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Colors matching screenshots
    const primaryYellow = Color(0xFFFFCC00);
    const darkNavy = Color(0xFF0C253F);
    const lightBackground = Color(0xFFF9FAF9);
    
    return MaterialApp(
      title: 'MTN Time Tracker',
      debugShowCheckedModeBanner: false,
      
      // Balanced Light Theme (Matching screenshot styling exactly)
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryYellow,
          brightness: Brightness.light,
          primary: primaryYellow,
          secondary: darkNavy,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: lightBackground,
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0.5,
          shadowColor: Colors.black.withValues(alpha: 0.05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.grey.shade100, width: 1),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: darkNavy,
          ),
          iconTheme: IconThemeData(color: darkNavy, size: 24),
        ),
        textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme).copyWith(
          titleLarge: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            color: darkNavy,
          ),
          bodyLarge: GoogleFonts.inter(
            color: darkNavy.withValues(alpha: 0.9),
          ),
        ),
      ),
      
      // Sleek Dark Theme matching the same premium style
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryYellow,
          brightness: Brightness.dark,
          primary: primaryYellow,
          secondary: Colors.white,
          surface: const Color(0xFF161A22),
        ),
        scaffoldBackgroundColor: const Color(0xFF0F111A),
        cardTheme: CardThemeData(
          color: const Color(0xFF161A22),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.grey.shade900, width: 1),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
          iconTheme: IconThemeData(color: Colors.white, size: 24),
        ),
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
          titleLarge: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      
      themeMode: ThemeMode.light, // Defaulting to light theme to showcase replica first
      
      home: const HomeScreen(),
    );
  }
}
