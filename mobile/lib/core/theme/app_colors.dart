import 'package:flutter/material.dart';

/// Brand color tokens, ported 1:1 from `src/index.css` (HSL custom properties)
/// in the bloom-kitchen-costs website. Using [HSLColor] keeps every value a
/// direct transcription of the `hsl(H S% L%)` source rather than hand-rounded
/// RGB, so this stays easy to diff against the CSS if the site's palette changes.
///
/// The website only ever defined a single (light-content / dark-sidebar)
/// palette — there is no `.dark` block in its CSS, so `ColorTokens.dark` below
/// is a new, from-scratch dark theme designed to preserve the same brand
/// relationships (blue accent, green=profit, red=loss, amber=wastage).
class ColorTokens {
  final Color background;
  final Color foreground;
  final Color card;
  final Color cardForeground;
  final Color popover;
  final Color popoverForeground;
  final Color primary;
  final Color primaryForeground;
  final Color secondary;
  final Color secondaryForeground;
  final Color muted;
  final Color mutedForeground;
  final Color accent;
  final Color accentForeground;
  final Color destructive;
  final Color destructiveForeground;
  final Color success;
  final Color warning;
  final Color profit;
  final Color loss;
  final Color wastage;
  final Color border;
  final Color input;
  final Color ring;
  final Color sidebarBackground;
  final Color sidebarForeground;
  final Color sidebarMuted;
  final Color sidebarPrimary; // the blue "active" accent
  final Color sidebarHover;
  final Color sidebarBorder;

  const ColorTokens({
    required this.background,
    required this.foreground,
    required this.card,
    required this.cardForeground,
    required this.popover,
    required this.popoverForeground,
    required this.primary,
    required this.primaryForeground,
    required this.secondary,
    required this.secondaryForeground,
    required this.muted,
    required this.mutedForeground,
    required this.accent,
    required this.accentForeground,
    required this.destructive,
    required this.destructiveForeground,
    required this.success,
    required this.warning,
    required this.profit,
    required this.loss,
    required this.wastage,
    required this.border,
    required this.input,
    required this.ring,
    required this.sidebarBackground,
    required this.sidebarForeground,
    required this.sidebarMuted,
    required this.sidebarPrimary,
    required this.sidebarHover,
    required this.sidebarBorder,
  });

  static Color _hsl(double h, double s, double l) =>
      HSLColor.fromAHSL(1.0, h, s / 100, l / 100).toColor();

  /// Direct port of the `:root` block in src/index.css.
  static final ColorTokens light = ColorTokens(
    background: _hsl(0, 0, 99),
    foreground: _hsl(240, 10, 4),
    card: _hsl(0, 0, 100),
    cardForeground: _hsl(240, 10, 4),
    popover: _hsl(0, 0, 100),
    popoverForeground: _hsl(240, 10, 4),
    primary: _hsl(240, 6, 10),
    primaryForeground: _hsl(0, 0, 98),
    secondary: _hsl(240, 5, 96),
    secondaryForeground: _hsl(240, 6, 10),
    muted: _hsl(240, 5, 96),
    mutedForeground: _hsl(240, 4, 46),
    accent: _hsl(240, 5, 96),
    accentForeground: _hsl(240, 6, 10),
    destructive: _hsl(0, 84, 60),
    destructiveForeground: _hsl(0, 0, 100),
    success: _hsl(142, 72, 29),
    warning: _hsl(38, 92, 50),
    profit: _hsl(142, 72, 29),
    loss: _hsl(0, 84, 60),
    wastage: _hsl(38, 92, 50),
    border: _hsl(240, 6, 90),
    input: _hsl(240, 6, 90),
    ring: _hsl(240, 6, 10),
    sidebarBackground: _hsl(240, 6, 7),
    sidebarForeground: _hsl(240, 5, 85),
    sidebarMuted: _hsl(240, 4, 50),
    sidebarPrimary: _hsl(217, 91, 60),
    sidebarHover: _hsl(240, 6, 12),
    sidebarBorder: _hsl(240, 6, 14),
  );

  /// New dark palette (site has none), keeping the same brand relationships.
  static final ColorTokens dark = ColorTokens(
    background: _hsl(240, 6, 7),
    foreground: _hsl(240, 5, 92),
    card: _hsl(240, 6, 10),
    cardForeground: _hsl(240, 5, 92),
    popover: _hsl(240, 6, 10),
    popoverForeground: _hsl(240, 5, 92),
    primary: _hsl(0, 0, 98),
    primaryForeground: _hsl(240, 6, 10),
    secondary: _hsl(240, 6, 14),
    secondaryForeground: _hsl(0, 0, 98),
    muted: _hsl(240, 6, 14),
    mutedForeground: _hsl(240, 4, 60),
    accent: _hsl(240, 6, 14),
    accentForeground: _hsl(0, 0, 98),
    destructive: _hsl(0, 72, 55),
    destructiveForeground: _hsl(0, 0, 100),
    success: _hsl(142, 60, 45),
    warning: _hsl(38, 85, 55),
    profit: _hsl(142, 60, 45),
    loss: _hsl(0, 72, 55),
    wastage: _hsl(38, 85, 55),
    border: _hsl(240, 6, 18),
    input: _hsl(240, 6, 18),
    ring: _hsl(217, 91, 60),
    sidebarBackground: _hsl(240, 6, 5),
    sidebarForeground: _hsl(240, 5, 85),
    sidebarMuted: _hsl(240, 4, 50),
    sidebarPrimary: _hsl(217, 91, 60),
    sidebarHover: _hsl(240, 6, 12),
    sidebarBorder: _hsl(240, 6, 16),
  );
}
