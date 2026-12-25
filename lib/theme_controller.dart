// Copyright (C) 2026 Tobias Bucci
//
// This file is part of digitales_register.
//
// digitales_register is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// digitales_register is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with digitales_register.  If not, see <http://www.gnu.org/licenses/>.

import 'package:dr/theme/app_palette.dart';
import 'package:dr/ui/glass_dialog.dart';
import 'package:dr/ui/glass_surface.dart';
import 'package:dr/ui/liquid_glass.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const accentPreferenceKey = "accent";

/// Freely picked accent of older versions; migrated to the nearest curated
/// accent on load and then deleted.
const legacyContrastColorPreferenceKey = "contrastColor";
const _themeBrightnessPreferenceKey = "isDark";
const _followDeviceThemePreferenceKey = "followDeviceTheme";
const platformOverridePreferenceKey = "platformOverride";
const seasonalDecorationsPreferenceKey = "seasonalDecorations";
const liquidGlassPreferenceKey = "liquidGlass";
const extraAnimationsPreferenceKey = "extraAnimations";
const fullGlassPreferenceKey = "fullLiquidGlass";

enum AppThemePreference {
  light,
  dark,
  system,
}

class AppThemeController extends ChangeNotifier with WidgetsBindingObserver {
  AppThemeController();

  AppThemePreference _themePreference = AppThemePreference.system;
  AppAccent _accent = AppAccent.blue;
  bool _platformOverride = false;
  bool _seasonalDecorations = true;
  bool _liquidGlass = true;
  bool _extraAnimations = true;
  bool _fullGlass = false;

  AppThemePreference get themePreference => _themePreference;
  AppAccent get accent => _accent;
  bool get platformOverride => _platformOverride;

  /// Whether the decorations of the season (snow in winter) are shown.
  bool get seasonalDecorations => _seasonalDecorations;

  /// Whether popups are drawn as liquid glass.
  bool get liquidGlass => _liquidGlass;

  /// Haptic ticks, rounded press highlights and large titles.
  bool get extraAnimations => _extraAnimations;

  /// Whether buttons bend what is behind them too, for faster phones.
  bool get fullGlass => _fullGlass;

  ThemeMode get themeMode {
    switch (_themePreference) {
      case AppThemePreference.light:
        return ThemeMode.light;
      case AppThemePreference.dark:
        return ThemeMode.dark;
      case AppThemePreference.system:
        return ThemeMode.system;
    }
  }

  Future<void> load() async {
    WidgetsBinding.instance.addObserver(this);
    final prefs = await SharedPreferences.getInstance();
    final legacyColor = prefs.getInt(legacyContrastColorPreferenceKey);
    final savedAccent = prefs.getString(accentPreferenceKey);
    if (savedAccent != null) {
      _accent = AppAccent.fromName(savedAccent);
    } else if (legacyColor != null) {
      _accent = AppAccent.nearest(Color(legacyColor));
      await prefs.setString(accentPreferenceKey, _accent.name);
    }
    if (prefs.containsKey(legacyContrastColorPreferenceKey)) {
      await prefs.remove(legacyContrastColorPreferenceKey);
    }

    _platformOverride = prefs.getBool(platformOverridePreferenceKey) ?? false;
    _seasonalDecorations =
        prefs.getBool(seasonalDecorationsPreferenceKey) ?? true;

    _liquidGlass = prefs.getBool(liquidGlassPreferenceKey) ?? true;
    _extraAnimations = prefs.getBool(extraAnimationsPreferenceKey) ?? true;
    _fullGlass = prefs.getBool(fullGlassPreferenceKey) ?? false;

    final followDevice = prefs.getBool(_followDeviceThemePreferenceKey) ?? true;
    if (followDevice) {
      _themePreference = AppThemePreference.system;
    } else {
      final isDark = prefs.getBool(_themeBrightnessPreferenceKey) ?? false;
      _themePreference =
          isDark ? AppThemePreference.dark : AppThemePreference.light;
    }
    notifyListeners();
  }

  @override
  void didChangePlatformBrightness() {
    if (_themePreference == AppThemePreference.system) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  ThemeData buildTheme({
    required Brightness brightness,
    required bool amoledMode,
  }) {
    final isDark = brightness == Brightness.dark;
    final amoled = amoledMode && isDark;
    final scheme = AppPalette.scheme(
      brightness: brightness,
      amoled: amoled,
      accent: _accent,
    );
    // Buttons get the sheen and rim of glass. Painted, not the shader of the
    // popups: that would cost a pass over the screen for every button.
    final glassButton = _liquidGlass
        ? ButtonStyle(
            backgroundBuilder: (context, states, child) {
              final content = child ?? const SizedBox.shrink();
              if (_fullGlass && liquidGlassActive(context)) {
                return LiquidGlass(
                  radius: 999,
                  lens: true,
                  tint: scheme.onSurface.withValues(alpha: 0.08),
                  child: content,
                );
              }
              return DecoratedBox(
                decoration: ShapeDecoration(
                  color: scheme.onSurface.withValues(
                    alpha: states.contains(WidgetState.disabled) ? 0.03 : 0.08,
                  ),
                  shape: const StadiumBorder(),
                ),
                child: GlassEdge(
                  shape: const StadiumBorder(),
                  child: content,
                ),
              );
            },
          )
        : null;
    final baseTheme = ThemeData(
      filledButtonTheme: FilledButtonThemeData(style: glassButton),
      elevatedButtonTheme: ElevatedButtonThemeData(style: glassButton),
      outlinedButtonTheme: OutlinedButtonThemeData(style: glassButton),
      textButtonTheme: TextButtonThemeData(style: glassButton),
      iconButtonTheme: IconButtonThemeData(style: glassButton),
      colorScheme: scheme,
      brightness: brightness,
      primaryColor: scheme.primary,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      dividerColor: scheme.outlineVariant,
      tabBarTheme: TabBarThemeData(indicatorColor: scheme.primary),
      listTileTheme: _extraAnimations
          ? ListTileThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            )
          : null,
    );
    final appBarTheme = baseTheme.appBarTheme.copyWith(
      centerTitle: false,
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: amoled ? 0 : (isDark ? 10 : 6),
      shadowColor: scheme.shadow.withValues(alpha: isDark ? 0.36 : 0.12),
      surfaceTintColor: amoled
          ? Colors.transparent
          : isDark
              ? scheme.surfaceContainerHighest.withValues(alpha: 0.18)
              : scheme.surfaceTint.withValues(alpha: 0.08),
      shape: Border(
        bottom: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: isDark ? 0.5 : 0.55),
        ),
      ),
    );
    if (!amoled) {
      return baseTheme.copyWith(appBarTheme: appBarTheme);
    }

    // On AMOLED, page-level surfaces stay pure black. Raised surfaces use the
    // near-black containers with a thin outline instead of shadows.
    final outlinedShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: scheme.outlineVariant),
    );
    return baseTheme.copyWith(
      cardColor: scheme.surfaceContainerLow,
      shadowColor: Colors.black,
      appBarTheme: appBarTheme,
      cardTheme: baseTheme.cardTheme.copyWith(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        shape: outlinedShape,
      ),
      drawerTheme: baseTheme.drawerTheme.copyWith(
        backgroundColor: Colors.black,
      ),
      dialogTheme: baseTheme.dialogTheme.copyWith(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: baseTheme.bottomSheetTheme.copyWith(
        backgroundColor: scheme.surfaceContainer,
        modalBackgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
      ),
      popupMenuTheme: baseTheme.popupMenuTheme.copyWith(
        color: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }

  Future<void> setThemePreference(AppThemePreference preference) async {
    _themePreference = preference;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(
      _followDeviceThemePreferenceKey,
      preference == AppThemePreference.system,
    );
    if (preference != AppThemePreference.system) {
      await prefs.setBool(
        _themeBrightnessPreferenceKey,
        preference == AppThemePreference.dark,
      );
    }
  }

  Future<void> setAccent(AppAccent accent) async {
    if (accent == _accent) return;
    _accent = accent;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(accentPreferenceKey, accent.name);
  }

  Future<void> setSeasonalDecorations(bool value) async {
    _seasonalDecorations = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(seasonalDecorationsPreferenceKey, value);
  }

  Future<void> setLiquidGlass(bool value) async {
    _liquidGlass = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(liquidGlassPreferenceKey, value);
  }

  Future<void> setExtraAnimations(bool value) async {
    _extraAnimations = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(extraAnimationsPreferenceKey, value);
  }

  Future<void> setFullGlass(bool value) async {
    _fullGlass = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(fullGlassPreferenceKey, value);
  }

  Future<void> setPlatformOverride(bool value) async {
    _platformOverride = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(platformOverridePreferenceKey, value);
    // If platform override is enabled, stop following device theme.
    await prefs.setBool(_followDeviceThemePreferenceKey, !value);
  }
}

final AppThemeController themeController = AppThemeController();
