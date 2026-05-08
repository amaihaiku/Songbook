import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'settings_provider.g.dart';

enum NotationSystem {
  international,
  hungarian,
}

class AppSettings {
  final ThemeMode themeMode;
  final NotationSystem notationSystem;
  final double fontSize;

  AppSettings({
    this.themeMode = ThemeMode.dark,
    this.notationSystem = NotationSystem.international,
    this.fontSize = 20.0,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    NotationSystem? notationSystem,
    double? fontSize,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      notationSystem: notationSystem ?? this.notationSystem,
      fontSize: fontSize ?? this.fontSize,
    );
  }
}

@riverpod
class Settings extends _$Settings {
  @override
  AppSettings build() {
    _loadSettings();
    return AppSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('isDark') ?? true;
    final isHu = prefs.getBool('isHu') ?? false;
    final fontSize = prefs.getDouble('fontSize') ?? 20.0;

    state = AppSettings(
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      notationSystem: isHu ? NotationSystem.hungarian : NotationSystem.international,
      fontSize: fontSize,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', mode == ThemeMode.dark);
  }

  Future<void> setNotationSystem(NotationSystem system) async {
    state = state.copyWith(notationSystem: system);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isHu', system == NotationSystem.hungarian);
  }

  Future<void> setFontSize(double size) async {
    state = state.copyWith(fontSize: size);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('fontSize', size);
  }
}
