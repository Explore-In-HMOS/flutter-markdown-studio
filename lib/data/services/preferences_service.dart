import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  SharedPreferences? _prefs;

  Future<SharedPreferences> get _instance async => _prefs ??= await SharedPreferences.getInstance();

  Future<String?> getString(String key) async => (await _instance).getString(key);

  Future<bool?> getBool(String key) async => (await _instance).getBool(key);

  Future<void> setString(String key, String value) async {
    await (await _instance).setString(key, value);
  }

  Future<void> setBool(String key, bool value) async {
    await (await _instance).setBool(key, value);
  }
}
