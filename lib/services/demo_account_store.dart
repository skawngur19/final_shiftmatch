import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class DemoAccountStore {
  static const String _studentAccountsKey = 'shiftmatch.student_accounts.v1';
  static const String _businessAccountsKey = 'shiftmatch.business_accounts.v1';

  Future<List<Map<String, dynamic>>> loadStudentAccounts() =>
      _loadRecords(_studentAccountsKey);

  Future<List<Map<String, dynamic>>> loadBusinessAccounts() =>
      _loadRecords(_businessAccountsKey);

  Future<void> saveStudentAccounts(List<Map<String, dynamic>> accounts) =>
      _saveRecords(_studentAccountsKey, accounts);

  Future<void> saveBusinessAccounts(List<Map<String, dynamic>> accounts) =>
      _saveRecords(_businessAccountsKey, accounts);

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    final studentRemoved = await preferences.remove(_studentAccountsKey);
    final businessRemoved = await preferences.remove(_businessAccountsKey);
    if ((!studentRemoved && preferences.containsKey(_studentAccountsKey)) ||
        (!businessRemoved && preferences.containsKey(_businessAccountsKey))) {
      throw StateError('Unable to clear local account data.');
    }
  }

  Future<List<Map<String, dynamic>>> _loadRecords(String key) async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(key);
    if (stored == null) return [];

    final decoded = jsonDecode(stored);
    if (decoded is! List) {
      throw FormatException('Invalid local account data for $key.');
    }
    return decoded.map((record) {
      if (record is! Map<String, dynamic>) {
        throw FormatException('Invalid local account record for $key.');
      }
      return record;
    }).toList();
  }

  Future<void> _saveRecords(
    String key,
    List<Map<String, dynamic>> records,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(key, jsonEncode(records));
    if (!saved) {
      throw StateError('Unable to save local account data for $key.');
    }
  }
}
