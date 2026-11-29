import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:myportofolio_mobile/main.dart';

void main() {
  group('home screen', () {
    testWidgets('shows the three info cards', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      expect(find.text('NPM'), findsOneWidget);
      expect(find.text('2606816466'), findsOneWidget);
      expect(find.text('Tahir Ahmad'), findsOneWidget);
      expect(find.text('PBP'), findsOneWidget);
      expect(find.text('Welcome to MyPortfolio Mobile!'), findsOneWidget);
    });

    testWidgets('renders every action card', (WidgetTester tester) async {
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

    testWidgets('shows a snack bar when a card is tapped', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MyApp());

      await tester.tap(find.text('View Education'));
      // the snack bar animates in, so the frame has to be pumped before looking
      await tester.pumpAndSettle();

      expect(
        find.text('You pressed the View Education button!'),
        findsOneWidget,
      );
    });
  });

  group('navigation', () {
    testWidgets('the drawer lists both destinations', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MyApp());

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();

      expect(find.text('My Portfolio'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      // once on the action card, once in the drawer
      expect(find.text('Add Experience'), findsNWidgets(2));
    });

    testWidgets('the Add Experience card opens the form', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MyApp());

      await tester.tap(find.text('Add Experience'));
      await tester.pumpAndSettle();

      expect(find.text('Add Experience Form'), findsOneWidget);
      expect(find.text('Role'), findsOneWidget);
    });
  });

  group('experience form', () {
    Future<void> openForm(WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.tap(find.text('Add Experience'));
      await tester.pumpAndSettle();
    }

    testWidgets('refuses to save while the required fields are empty', (
      WidgetTester tester,
    ) async {
      await openForm(tester);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a role.'), findsOneWidget);
      expect(find.text('Enter a description.'), findsOneWidget);
      expect(find.text('Experience added!'), findsNothing);
    });

    testWidgets('rejects an image address that is not http', (
      WidgetTester tester,
    ) async {
      await openForm(tester);

      await tester.enterText(find.byType(TextFormField).at(0), 'IT Consultant');
      await tester.enterText(find.byType(TextFormField).at(1), 'Built tools.');
      await tester.enterText(
        find.byType(TextFormField).at(2),
        'javascript:alert(1)',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a full http or https address.'), findsOneWidget);
      expect(find.text('Experience added!'), findsNothing);
    });

    testWidgets('shows the entered values in the dialog', (
      WidgetTester tester,
    ) async {
      await openForm(tester);

      await tester.enterText(find.byType(TextFormField).at(0), 'IT Consultant');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Built internal tools.',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Experience added!'), findsOneWidget);
      expect(find.text('Role: IT Consultant'), findsOneWidget);
      expect(find.text('Description: Built internal tools.'), findsOneWidget);
      // the default of the dropdown, shown as its label and not as its stored value
      expect(find.text('Type of work: Full-Time'), findsOneWidget);
      expect(find.text('End date: ongoing'), findsOneWidget);
    });
  });
}
