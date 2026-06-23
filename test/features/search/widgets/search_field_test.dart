import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keeply/features/search/presentation/widgets/search_field.dart';

import '../search_test_helpers.dart';

void main() {
  testWidgets('autofocuses with placeholder and search action', (tester) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);

    var submitted = false;

    await pumpSearchWidget(
      tester,
      SearchField(
        controller: controller,
        focusNode: focusNode,
        onChanged: (_) {},
        onSubmitted: () => submitted = true,
      ),
    );

    expect(find.text(SearchField.placeholder), findsOneWidget);
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);

    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    expect(submitted, isTrue);
  });
}
