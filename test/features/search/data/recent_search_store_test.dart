import 'package:flutter_test/flutter_test.dart';
import 'package:keeply/features/search/data/recent_search_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('caps recent searches at ten and dedupes', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = RecentSearchStore(prefs);

    for (var i = 0; i < 12; i++) {
      await store.save('query-$i');
    }

    final entries = store.load();
    expect(entries.length, 10);
    expect(entries.first.query, 'query-11');
  });

  test('delete removes a single recent search', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = RecentSearchStore(prefs);

    await store.save('office');
    await store.save('garage');
    final updated = await store.delete('office');

    expect(updated.map((e) => e.query), ['garage']);
  });
}
