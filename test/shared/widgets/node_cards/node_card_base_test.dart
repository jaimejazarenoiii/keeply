import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keeply/shared/widgets/node_cards/node_card_base.dart';

import '../../../features/search/search_test_helpers.dart';

void main() {
  testWidgets('renders vertical node card with title and subtitle', (tester) async {
    await pumpSearchWidget(
      tester,
      NodeCardBase(
        layout: NodeCardLayout.vertical,
        title: 'Garage',
        subtitle: '2 containers',
        onTap: () {},
        semanticsLabel: 'Open Garage',
      ),
    );

    expect(find.text('Garage'), findsOneWidget);
    expect(find.text('2 containers'), findsOneWidget);
  });

  testWidgets('renders horizontal node card with trailing arrow', (tester) async {
    await pumpSearchWidget(
      tester,
      NodeCardBase(
        layout: NodeCardLayout.horizontal,
        title: 'Extension Cord',
        subtitle: 'Cable Bin',
        onTap: () {},
        semanticsLabel: 'Open item',
        showTrailingArrow: true,
      ),
    );

    expect(find.text('Extension Cord'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
  });
}
