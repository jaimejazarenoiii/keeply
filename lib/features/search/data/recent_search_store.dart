import 'dart:convert';

import 'package:keeply/features/search/domain/entities/recent_search_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecentSearchStore {
  RecentSearchStore(this._prefs);

  static const _storageKey = 'recent_searches_v1';
  static const maxEntries = 10;

  final SharedPreferences _prefs;

  List<RecentSearchEntry> load() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final list = jsonDecode(raw) as List;
      return list
          .whereType<Map<String, dynamic>>()
          .map(RecentSearchEntry.fromJson)
          .where((e) => e.query.trim().isNotEmpty)
          .toList();
    } on Object {
      return const [];
    }
  }

  Future<List<RecentSearchEntry>> save(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return load();

    final current = load()
        .where((e) => e.query.toLowerCase() != trimmed.toLowerCase())
        .toList();

    final updated = [
      RecentSearchEntry(query: trimmed, searchedAt: DateTime.now()),
      ...current,
    ].take(maxEntries).toList();

    await _prefs.setString(
      _storageKey,
      jsonEncode(updated.map((e) => e.toJson()).toList()),
    );
    return updated;
  }

  Future<List<RecentSearchEntry>> delete(String query) async {
    final trimmed = query.trim();
    final updated = load()
        .where((e) => e.query.toLowerCase() != trimmed.toLowerCase())
        .toList();

    await _prefs.setString(
      _storageKey,
      jsonEncode(updated.map((e) => e.toJson()).toList()),
    );
    return updated;
  }
}
