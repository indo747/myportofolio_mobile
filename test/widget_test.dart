import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:myportofolio_mobile/main.dart';

void main() {
  testWidgets('the home page shows the three info cards', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('NPM'), findsOneWidget);
    expect(find.text('2606816466'), findsOneWidget);
    expect(find.text('Tahir Ahmad'), findsOneWidget);
    expect(find.text('PBP'), findsOneWidget);
    expect(find.text('Welcome to MyPortfolio Mobile!'), findsOneWidget);
  });

  testWidgets('every action card is rendered', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    for (final label in [
      'View Experience',
      'View Education',
      'Add Experience',
      'Logout',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byIcon(Icons.work), findsOneWidget);
    expect(find.byIcon(Icons.school), findsOneWidget);
  });

  testWidgets('tapping a card shows its snack bar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('View Experience'));
    // the snack bar animates in, so the frame has to be pumped before looking
    await tester.pumpAndSettle();

    expect(
      find.text('You pressed the View Experience button!'),
      findsOneWidget,
    );
  });
}
