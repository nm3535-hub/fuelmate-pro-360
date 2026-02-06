// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.


import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fuelmate_pro_360/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: FuelmateApp()));

    // Verify that Login Page is shown
    expect(find.text('Fuelmate Pro 360'), findsWidgets); // Used findsWidgets because it might appear multiple times
    expect(find.text('LOGIN'), findsOneWidget);
  });
}
