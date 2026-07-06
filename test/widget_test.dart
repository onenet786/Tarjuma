// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:tarjuma/app.dart';
import 'package:tarjuma/providers/app_state.dart';

void main() {
  testWidgets('App launches and shows splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const BoloSeekhoApp(),
      ),
    );

    expect(find.text('BoloSeekho'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('BoloSeekho'), findsOneWidget);
  });
}
