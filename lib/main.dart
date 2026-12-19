import 'package:flutter/material.dart';

import 'data/app_constants.dart';
import 'screens/home_screen.dart';
import 'services/auth_service.dart';
import 'services/preferences_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ManaMedakApp());
}

class ManaMedakApp extends StatefulWidget {
  const ManaMedakApp({super.key});

  @override
  State<ManaMedakApp> createState() => _ManaMedakAppState();
}

class _ManaMedakAppState extends State<ManaMedakApp> {
  final PreferencesService _prefsService = PreferencesService();
  late final AuthService _authService;

  // Default language is Telugu as required.
  bool _isTelugu = true;

  @override
  void initState() {
    super.initState();
    _authService = AuthService(prefs: _prefsService);
    _initApp();
  }

  Future<void> _initApp() async {
    final savedTelugu = await _prefsService.loadIsTelugu();
    await _authService.init();
    if (!mounted) return;
    setState(() => _isTelugu = savedTelugu);
  }

  Future<void> _toggleLanguage() async {
    final next = !_isTelugu;
    setState(() => _isTelugu = next);
    await _prefsService.saveIsTelugu(next);
  }

  @override
  void dispose() {
    _authService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(AppColors.primaryGreenValue);
    const accentOrange = Color(AppColors.accentOrangeValue);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryGreen,
      primary: primaryGreen,
      secondary: accentOrange,
      surface: Colors.white,
    );

    return MaterialApp(
      title: 'Mana Medak - Gramina Upadhi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFF4F7F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: primaryGreen,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: primaryGreen,
            side: const BorderSide(color: primaryGreen, width: 1.3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1.5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      home: HomeScreen(
        isTelugu: _isTelugu,
        onToggleLanguage: _toggleLanguage,
        prefsService: _prefsService,
        authService: _authService,
      ),
    );
  }
}
