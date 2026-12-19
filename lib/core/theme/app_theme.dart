
import 'package:flutter/material.dart';

class AppTheme {
  // Warna utama SIGAP
  static const Color primaryRed = Color(0xFFB4232F);
  static const Color accentRed = Color(0xFFD94A52);

  // Warna pendukung
  static const Color navy = Color(0xFF172B45);
  static const Color secondaryNavy = Color(0xFF29415F);

  // Warna netral
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGrey = Color(0xFFF4F6F8);
  static const Color darkGrey = Color(0xFF263445);
  static const Color mediumGrey = Color(0xFF718096);
  static const Color borderGrey = Color(0xFFE2E8F0);

  // Warna status
  static const Color success = Color(0xFF25845A);
  static const Color warning = Color(0xFFE6A23C);
  static const Color error = Color(0xFFB4232F);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Roboto',

    scaffoldBackgroundColor: lightGrey,

    colorScheme: const ColorScheme.light(
      primary: primaryRed,
      secondary: navy,
      surface: white,
      error: error,
      onPrimary: white,
      onSecondary: white,
      onSurface: darkGrey,
    ),

    // AppBar
    appBarTheme: const AppBarTheme(
      backgroundColor: white,
      foregroundColor: navy,
      elevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        color: navy,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
      iconTheme: IconThemeData(
        color: navy,
      ),
    ),

    // Elevated Button
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryRed,
        foregroundColor: white,
        disabledBackgroundColor: borderGrey,
        disabledForegroundColor: mediumGrey,
        minimumSize: const Size(double.infinity, 50),
        elevation: 0,
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),

    // Outlined Button
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: navy,
        minimumSize: const Size(double.infinity, 48),
        side: const BorderSide(color: borderGrey),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),

    // Text Field
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 15,
      ),
      labelStyle: const TextStyle(
        color: mediumGrey,
        fontSize: 14,
      ),
      hintStyle: const TextStyle(
        color: mediumGrey,
        fontSize: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderGrey),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderGrey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: primaryRed,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: error),
      ),
    ),

    // Card
    cardTheme: CardThemeData(
      color: white,
      elevation: 0,
      margin: EdgeInsets.zero,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: borderGrey),
      ),
    ),

    // Navigation Bar
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: white,
      indicatorColor: const Color(0xFFFCE8EA),
      elevation: 0,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: primaryRed,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            );
          }

          return const TextStyle(
            color: mediumGrey,
            fontSize: 12,
          );
        },
      ),
    ),

    // Divider
    dividerTheme: const DividerThemeData(
      color: borderGrey,
      thickness: 1,
      space: 1,
    ),
  );
}
