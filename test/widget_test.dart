import 'package:flutter_test/flutter_test.dart';

import 'package:walis_waffles/main.dart';

void main() {
  testWidgets('Home screen shows the restaurant name', (tester) async {
    await tester.pumpWidget(const WalisWafflesApp());

    expect(find.text("Wali's Waffles & Pancakes"), findsWidgets);
  });
}
