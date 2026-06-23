import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keeply/features/search/domain/entities/recent_search_entry.dart';
import 'package:keeply/features/search/presentation/widgets/search_recent_section.dart';

import '../search_test_helpers.dart';

void main() {
  testWidgets('tap and delete recent searches', (tester) async {
    String? tapped;
    String? deleted;

    await pumpSearchWidget(
      tester,
      SearchRecentSection(
        entries: [
          RecentSearchEntry(
            query: 'office',
            searchedAt: DateTime(2026, 6, 5),
          ),
        ],
        onTapped: (q) => tapped = q,
        onDeleted: (q) => deleted = q,
      ),
    );

    await tester.tap(find.text('office'));
    await tester.pump();
    expect(tapped, 'office');

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(deleted, 'office');
  });
}
