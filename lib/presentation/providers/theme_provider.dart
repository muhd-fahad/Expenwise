import 'package:material_ui/material_ui.dart';

import '../../core/constants/preference_keys.dart';
import '../../data/datasources/preferences_datasource.dart';

class ThemeProvider extends ChangeNotifier {
  final PreferencesDataSource _preferences;

  ThemeProvider(this._preferences);

  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  // Load saved theme

  Future<void> init() async {
    try {
      final savedTheme = await _preferences.getString(PreferenceKeys.themeMode);

      _themeMode = switch (savedTheme) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

      notifyListeners();
    } catch (error) {
      debugPrint('Unable to load theme: $error');
    }
  }

  // Change and persist theme

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;

    _themeMode = mode;
    notifyListeners();

    try {
      await _preferences.setString(PreferenceKeys.themeMode, mode.name);
    } catch (error) {
      debugPrint('Unable to save theme: $error');
    }
  }
}
