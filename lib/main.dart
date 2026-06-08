import 'package:flutter/material.dart';
import 'core/api_client.dart';
import 'core/constants.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/home/customer_home.dart';

void main() {
  runApp(const ReservaSeatApp());
}

class ReservaSeatApp extends StatefulWidget {
  const ReservaSeatApp({super.key});

  @override
  State<ReservaSeatApp> createState() => _ReservaSeatAppState();
}

class _ReservaSeatAppState extends State<ReservaSeatApp> {
  late final ApiClient _api;
  Map<String, dynamic>? _user;

  @override
  void initState() {
    super.initState();
    _api = ApiClient(ApiClient.defaultBaseUrl);
  }

  void _setSession(String token, Map<String, dynamic> user) {
    setState(() {
      _api.token = token;
      _user = user;
    });
  }

  void _logout() {
    setState(() {
      _api.token = null;
      _user = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ReservaSeat',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: sage,
          primary: sage,
          onPrimary: Colors.white,
          surface: cardBg,
          onSurface: ink,
          surfaceContainerHighest: paper,
        ),
        scaffoldBackgroundColor: paper,
        fontFamily: 'Roboto',
        appBarTheme: AppBarTheme(
          backgroundColor: paper,
          foregroundColor: ink,
          elevation: 2,
          scrolledUnderElevation: 2,
          shadowColor: ink.withValues(alpha: 0.20),
          surfaceTintColor: Colors.transparent,
          centerTitle: true,
          titleTextStyle: const TextStyle(
            color: ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Roboto',
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: EdgeInsets.zero,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: dividerColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: dividerColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: sage, width: 1.5),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: sage,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              fontFamily: 'Roboto',
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: sage,
            side: const BorderSide(color: sage),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: Colors.grey.shade100,
          selectedColor: sage.withOpacity(0.15),
          labelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          side: BorderSide.none,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: cardBg,
          elevation: 0,
          height: 68,
          indicatorColor: sage.withValues(alpha: 0.20),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: sageDark, size: 24);
            }
            return const IconThemeData(color: subtleGrey, size: 24);
          }),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                color: sageDark,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              );
            }
            return const TextStyle(
              color: subtleGrey,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            );
          }),
        ),
        dividerColor: dividerColor,
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: _user == null
          ? AuthScreen(api: _api, onAuthenticated: _setSession)
          : CustomerHome(api: _api, user: _user!, onLogout: _logout),
    );
  }
}
