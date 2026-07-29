import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// `--radius: 0.75rem` in the website == 12px at the default 16px root size.
const double kRadius = 12;
const double kRadiusSm = 8; // radius - 4px
const double kRadiusMd = 10; // radius - 2px

class AppTheme {
  AppTheme._();

  static ThemeData light = _build(ColorTokens.light, Brightness.light);
  static ThemeData dark = _build(ColorTokens.dark, Brightness.dark);

  static ThemeData _build(ColorTokens t, Brightness brightness) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: t.primary,
      onPrimary: t.primaryForeground,
      secondary: t.secondary,
      onSecondary: t.secondaryForeground,
      error: t.destructive,
      onError: t.destructiveForeground,
      surface: t.card,
      onSurface: t.cardForeground,
      surfaceContainerHighest: t.muted,
      onSurfaceVariant: t.mutedForeground,
      outline: t.border,
      tertiary: t.sidebarPrimary,
      onTertiary: Colors.white,
    );

    final textTheme = GoogleFonts.interTextTheme(
      brightness == Brightness.dark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    ).apply(
      bodyColor: t.foreground,
      displayColor: t.foreground,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: t.background,
      textTheme: textTheme,
      fontFamily: GoogleFonts.inter().fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: t.background,
        foregroundColor: t.foreground,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      cardTheme: CardThemeData(
        color: t.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadius + 4),
          side: BorderSide(color: t.border, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(color: t.border, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.background,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kRadius),
          borderSide: BorderSide(color: t.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kRadius),
          borderSide: BorderSide(color: t.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kRadius),
          borderSide: BorderSide(color: t.ring, width: 2),
        ),
        labelStyle: TextStyle(color: t.mutedForeground, fontSize: 12, fontWeight: FontWeight.w500),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: t.primary,
          foregroundColor: t.primaryForeground,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: t.foreground,
          side: BorderSide(color: t.border),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: t.mutedForeground,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: t.sidebarBackground,
        indicatorColor: t.sidebarHover,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: active ? t.sidebarPrimary : t.sidebarMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return IconThemeData(color: active ? t.sidebarPrimary : t.sidebarMuted);
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: t.foreground,
        contentTextStyle: TextStyle(color: t.background),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
      ),
      extensions: [tokensExtension(t)],
    );
  }

  static AppColorsExtension tokensExtension(ColorTokens t) => AppColorsExtension(t);
}

/// Exposes the full brand token set (profit/loss/wastage/sidebar colors etc.)
/// via `Theme.of(context).extension<AppColorsExtension>()!.tokens`, for the
/// semantic colors Material's ColorScheme doesn't have a slot for.
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  final ColorTokens tokens;
  const AppColorsExtension(this.tokens);

  @override
  AppColorsExtension copyWith({ColorTokens? tokens}) => AppColorsExtension(tokens ?? this.tokens);

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) => this;
}

extension BuildContextTokens on BuildContext {
  ColorTokens get tokens => Theme.of(this).extension<AppColorsExtension>()!.tokens;
}
