import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _themeModePrefKey = 'costchef_theme_mode';

/// Net-new: the website has no dark mode (no `.dark` CSS block), so this is
/// purely a mobile-native addition. Persists the user's choice across
/// restarts.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system) {
    _restore();
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_themeModePrefKey);
    if (stored == 'light') emit(ThemeMode.light);
    if (stored == 'dark') emit(ThemeMode.dark);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModePrefKey, mode.name);
  }
}
