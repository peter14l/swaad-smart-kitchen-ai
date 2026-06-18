import 'package:flutter/material.dart';

class AppTheme {
  static const Color baseDark = Color(0xFF0C0F14);

  // Dark Theme Surface Palette (derived from base #0C0F14)
  static const Color darkSurface = Color(0xFF0C0F14);
  static const Color darkSurfaceDim = Color(0xFF080A0E);
  static const Color darkSurfaceBright = Color(0xFF1A1E26);
  static const Color darkSurfaceContainerLowest = Color(0xFF040508);
  static const Color darkSurfaceContainerLow = Color(0xFF111419);
  static const Color darkSurfaceContainer = Color(0xFF171B22);
  static const Color darkSurfaceContainerHigh = Color(0xFF1E232C);
  static const Color darkSurfaceContainerHighest = Color(0xFF262B36);
  static const Color darkOnSurface = Color(0xFFE8E8E8);
  static const Color darkOnSurfaceVariant = Color(0xFFA0A4AF);

  // Light Theme Surface Palette (warm cream, complementary to dark base)
  static const Color lightSurface = Color(0xFFFFF8F0);
  static const Color lightSurfaceDim = Color(0xFFE8E0D0);
  static const Color lightSurfaceBright = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLow = Color(0xFFFFF9F2);
  static const Color lightSurfaceContainer = Color(0xFFFFF3E6);
  static const Color lightSurfaceContainerHigh = Color(0xFFFFEDD9);
  static const Color lightSurfaceContainerHighest = Color(0xFFFFE6CC);
  static const Color lightOnSurface = Color(0xFF1C1B1F);
  static const Color lightOnSurfaceVariant = Color(0xFF49454F);

  // Accent Colors (shared brand)
  static const Color primary = Color(0xFFFF8C28);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF8A4E00);
  static const Color onPrimaryContainer = Color(0xFFFFD180);

  static const Color secondary = Color(0xFF66BB6A);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFF1B5E20);
  static const Color onSecondaryContainer = Color(0xFFA5D6A7);

  static const Color tertiary = Color(0xFF4FC3F7);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFF01579B);
  static const Color onTertiaryContainer = Color(0xFF81D4FA);

  // Light theme accent overrides
  static const Color lightPrimary = Color(0xFF8F4E00);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFFFE0B2);
  static const Color lightOnPrimaryContainer = Color(0xFF4A2800);

  static const Color lightSecondary = Color(0xFF2E7D32);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFFC8E6C9);
  static const Color lightOnSecondaryContainer = Color(0xFF1B5E20);

  static const Color lightTertiary = Color(0xFF0277BD);
  static const Color lightOnTertiary = Color(0xFFFFFFFF);
  static const Color lightTertiaryContainer = Color(0xFFB3E5FC);
  static const Color lightOnTertiaryContainer = Color(0xFF01579B);

  static const Color error = Color(0xFFEF5350);
  static const Color errorContainer = Color(0xFF3A0A0A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color onErrorContainer = Color(0xFFFFDAD6);

  static const Color lightError = Color(0xFFBA1A1A);
  static const Color lightErrorContainer = Color(0xFFFFDAD6);
  static const Color lightOnError = Color(0xFFFFFFFF);
  static const Color lightOnErrorContainer = Color(0xFF410002);

  static const Color darkOutline = Color(0xFF44474E);
  static const Color darkOutlineVariant = Color(0xFF2E3138);
  static const Color lightOutline = Color(0xFF79747E);
  static const Color lightOutlineVariant = Color(0xFFCAC4D0);

  static const Color darkInverseSurface = Color(0xFFE8E8E8);
  static const Color darkInverseOnSurface = Color(0xFF0C0F14);
  static const Color darkInversePrimary = Color(0xFFE65100);
  static const Color lightInverseSurface = Color(0xFF313033);
  static const Color lightInverseOnSurface = Color(0xFFF4EFF4);
  static const Color lightInversePrimary = Color(0xFFFFB77A);

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme(
      brightness: Brightness.light,
      primary: lightPrimary,
      onPrimary: lightOnPrimary,
      primaryContainer: lightPrimaryContainer,
      onPrimaryContainer: lightOnPrimaryContainer,
      secondary: lightSecondary,
      onSecondary: lightOnSecondary,
      secondaryContainer: lightSecondaryContainer,
      onSecondaryContainer: lightOnSecondaryContainer,
      tertiary: lightTertiary,
      onTertiary: lightOnTertiary,
      tertiaryContainer: lightTertiaryContainer,
      onTertiaryContainer: lightOnTertiaryContainer,
      surface: lightSurface,
      onSurface: lightOnSurface,
      surfaceDim: lightSurfaceDim,
      surfaceBright: lightSurfaceBright,
      onSurfaceVariant: lightOnSurfaceVariant,
      surfaceContainerLowest: lightSurfaceContainerLowest,
      surfaceContainerLow: lightSurfaceContainerLow,
      surfaceContainer: lightSurfaceContainer,
      surfaceContainerHigh: lightSurfaceContainerHigh,
      surfaceContainerHighest: lightSurfaceContainerHighest,
      outline: lightOutline,
      outlineVariant: lightOutlineVariant,
      error: lightError,
      onError: lightOnError,
      errorContainer: lightErrorContainer,
      onErrorContainer: lightOnErrorContainer,
      inverseSurface: lightInverseSurface,
      onInverseSurface: lightInverseOnSurface,
      inversePrimary: lightInversePrimary,
    ),
    scaffoldBackgroundColor: lightSurface,
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: lightPrimary,
        foregroundColor: lightOnPrimary,
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        elevation: 2,
      ),
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'BeVietnamPro',
        fontSize: 40,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.02,
        color: lightOnSurface,
      ),
      displayMedium: TextStyle(
        fontFamily: 'BeVietnamPro',
        fontSize: 32,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: lightOnSurface,
      ),
      displaySmall: TextStyle(
        fontFamily: 'BeVietnamPro',
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: lightOnSurface,
      ),
      headlineLarge: TextStyle(
        fontFamily: 'BeVietnamPro',
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: lightOnSurface,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'BeVietnamPro',
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: lightOnSurface,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'BeVietnamPro',
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: lightOnSurface,
      ),
      titleLarge: TextStyle(
        fontFamily: 'OpenSans',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: lightOnSurface,
      ),
      titleMedium: TextStyle(
        fontFamily: 'OpenSans',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.05,
        color: lightOnSurface,
      ),
      titleSmall: TextStyle(
        fontFamily: 'OpenSans',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.05,
        color: lightOnSurface,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'OpenSans',
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: lightOnSurface,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'OpenSans',
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: lightOnSurface,
      ),
      bodySmall: TextStyle(
        fontFamily: 'OpenSans',
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: lightOnSurfaceVariant,
      ),
    ).apply(displayColor: lightOnSurface, bodyColor: lightOnSurface),
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme(
      brightness: Brightness.dark,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: secondary,
      onSecondary: onSecondary,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: onSecondaryContainer,
      tertiary: tertiary,
      onTertiary: onTertiary,
      tertiaryContainer: tertiaryContainer,
      onTertiaryContainer: onTertiaryContainer,
      surface: darkSurface,
      onSurface: darkOnSurface,
      surfaceDim: darkSurfaceDim,
      surfaceBright: darkSurfaceBright,
      onSurfaceVariant: darkOnSurfaceVariant,
      surfaceContainerLowest: darkSurfaceContainerLowest,
      surfaceContainerLow: darkSurfaceContainerLow,
      surfaceContainer: darkSurfaceContainer,
      surfaceContainerHigh: darkSurfaceContainerHigh,
      surfaceContainerHighest: darkSurfaceContainerHighest,
      outline: darkOutline,
      outlineVariant: darkOutlineVariant,
      error: error,
      onError: onError,
      errorContainer: errorContainer,
      onErrorContainer: onErrorContainer,
      inverseSurface: darkInverseSurface,
      onInverseSurface: darkInverseOnSurface,
      inversePrimary: darkInversePrimary,
    ),
    scaffoldBackgroundColor: darkSurface,
    cardTheme: CardThemeData(
      color: darkSurfaceContainer,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        elevation: 2,
      ),
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'BeVietnamPro',
        fontSize: 40,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.02,
        color: darkOnSurface,
      ),
      displayMedium: TextStyle(
        fontFamily: 'BeVietnamPro',
        fontSize: 32,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: darkOnSurface,
      ),
      displaySmall: TextStyle(
        fontFamily: 'BeVietnamPro',
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: darkOnSurface,
      ),
      headlineLarge: TextStyle(
        fontFamily: 'BeVietnamPro',
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: darkOnSurface,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'BeVietnamPro',
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: darkOnSurface,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'BeVietnamPro',
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: darkOnSurface,
      ),
      titleLarge: TextStyle(
        fontFamily: 'OpenSans',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: darkOnSurface,
      ),
      titleMedium: TextStyle(
        fontFamily: 'OpenSans',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.05,
        color: darkOnSurface,
      ),
      titleSmall: TextStyle(
        fontFamily: 'OpenSans',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.05,
        color: darkOnSurface,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'OpenSans',
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: darkOnSurface,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'OpenSans',
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: darkOnSurface,
      ),
      bodySmall: TextStyle(
        fontFamily: 'OpenSans',
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: darkOnSurfaceVariant,
      ),
    ).apply(displayColor: darkOnSurface, bodyColor: darkOnSurface),
  );
}
