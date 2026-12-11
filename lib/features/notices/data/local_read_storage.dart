import 'package:shared_preferences/shared_preferences.dart';

class LocalReadStorage {
  LocalReadStorage(this._prefs);

  static const _readIdsKey = 'read_notice_ids';
  final SharedPreferences _prefs;

  Set<String> loadReadIds() {
    return (_prefs.getStringList(_readIdsKey) ?? const <String>[]).toSet();
  }

  Future<void> saveReadIds(Set<String> readIds) async {
    await _prefs.setStringList(_readIdsKey, readIds.toList()..sort());
  }
}
