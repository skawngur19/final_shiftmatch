import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalAppStore {
  static const String _snapshotKey = 'shiftmatch.marketplace.v1';

  Future<Map<String, dynamic>?> loadSnapshot() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_snapshotKey);
    if (stored == null) return null;

    final decoded = jsonDecode(stored);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid saved marketplace data.');
    }
    return decoded;
  }

  Future<void> saveSnapshot(Map<String, dynamic> snapshot) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _snapshotKey,
      jsonEncode(snapshot),
    );
    if (!saved) {
      throw StateError('Unable to save marketplace data locally.');
    }
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    final removed = await preferences.remove(_snapshotKey);
    if (!removed && preferences.containsKey(_snapshotKey)) {
      throw StateError('Unable to clear local marketplace data.');
    }
  }
}
