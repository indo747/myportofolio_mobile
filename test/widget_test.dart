import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/item_card.dart';

// Experience.fromJson needs every non-nullable field, so a shorter stub would
// throw a TypeError instead of being decoded.
const Map<String, dynamic> _savedExperience = {
  'id': '00000000-0000-0000-0000-000000000001',
  'title': 'IT Consultant',
  'description': 'Built internal tools.',
  'category': 'full-time',
  'category_display': 'Full-Time',
  'thumbnail': '',
  'started_at': '2026-11-30T00:00:00Z',
  'ended_at': null,
  'is_ongoing': true,
  'star_count': 0,
  'is_starred': false,
  'starred_by_names': '',
};

// same reason as above, EducationSerializer sends every one of these fields
const Map<String, dynamic> _savedEducation = {
  'id': '00000000-0000-0000-0000-000000000002',
  'degree': 'MSc Computer Science',
  'institution': 'TU Darmstadt',
  'level': 'master',
  'level_display': 'Master',
  'description': 'Currently enrolled.',
  'started_at': '2026-04-01',
  'ended_at': null,
  'is_current': true,
  'star_count': 0,
  'is_starred': false,
  'starred_by_names': '',
};

/// No test may reach the real backend, so every endpoint is answered here.
http.Client _fakeBackend(
  List<Map<String, dynamic>> experiences,
  List<Map<String, dynamic>> education,
  int postStatus,
) {
  return MockClient((request) async {
    switch (request.url.path) {
      case '/api/v1/auth/token/':
        return http.Response(jsonEncode({'token': 'test-token'}), 200);
      case '/api/v1/auth/logout/':
        return http.Response('', 204);
      case '/api/v1/experience/':
        if (request.method != 'POST') {
          return http.Response(jsonEncode(experiences), 200);
        }
        return postStatus == 201
            ? http.Response(jsonEncode(_savedExperience), 201)
            : http.Response('{"detail": "no"}', postStatus);
      case '/api/v1/education/':
        if (request.method != 'POST') {
          return http.Response(jsonEncode(education), 200);
        }
        return postStatus == 201
            ? http.Response(jsonEncode(_savedEducation), 201)
            : http.Response('{"detail": "no"}', postStatus);
      default:
        return http.Response('', 404);
    }
  });
}

Widget buildApp({
  String? initialToken,
  List<Map<String, dynamic>> experiences = const [],
  List<Map<String, dynamic>> education = const [],
  int postStatus = 201,
}) => MyApp(
  apiClient: ApiClient(
    client: _fakeBackend(experiences, education, postStatus),
  ),
  initialToken: initialToken,
);

void main() {
  group('home screen', () {
    testWidgets('shows the three info cards', (WidgetTester tester) async {
      await tester.pumpWidget(buildApp());

      expect(find.text('NPM'), findsOneWidget);
      expect(find.text('2606816466'), findsOneWidget);
      expect(find.text('Tahir Ahmad'), findsOneWidget);
      expect(find.text('PBP'), findsOneWidget);
      expect(find.text('Welcome to MyPortfolio Mobile!'), findsOneWidget);
    });

    testWidgets('renders every action card', (WidgetTester tester) async {
      await tester.pumpWidget(buildApp());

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

    testWidgets('shows a snack bar for a card without a destination', (
      WidgetTester tester,
    ) async {
      // every card on the home grid has a screen of its own by now, so the
      // fallback is pumped on its own instead of through the menu
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ItemCard(
              ItemHomepage('View Skills', Icons.star, Colors.teal),
            ),
          ),
        ),
      );

      await tester.tap(find.text('View Skills'));
      // the snack bar animates in, so the frame has to be pumped before looking
      await tester.pumpAndSettle();

      expect(find.text('You pressed the View Skills button!'), findsOneWidget);
    });
  });

  group('navigation', () {
    testWidgets('the drawer lists every destination', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildApp());

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();

      expect(find.text('My Portfolio'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      // once on the action card, once in the drawer
      expect(find.text('Add Experience'), findsNWidgets(2));
      expect(find.text('View Experience'), findsNWidgets(2));
      expect(find.text('Add Education'), findsNWidgets(2));
      expect(find.text('View Education'), findsNWidgets(2));
      // signed out, so the session tile offers to log in
      expect(find.text('Login'), findsOneWidget);
    });

    testWidgets('the Add Experience card opens the form', (
      WidgetTester tester,
    ) async {
      // with a token in place the guard waves the tap through
      await tester.pumpWidget(buildApp(initialToken: 'test-token'));

      await tester.tap(find.text('Add Experience'));
      await tester.pumpAndSettle();

      expect(find.text('Add Experience Form'), findsOneWidget);
      expect(find.text('Role'), findsOneWidget);
    });
  });

  group('experience form', () {
    Future<void> openForm(WidgetTester tester) async {
      await tester.pumpWidget(buildApp(initialToken: 'test-token'));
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

  group('experience list', () {
    testWidgets('the View Experience card opens the list', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('View Experience'));
      await tester.pumpAndSettle();

      expect(find.text('Search by role'), findsOneWidget);
      // the fake backend answers with an empty array
      expect(find.text('No experience found.'), findsOneWidget);
    });

    testWidgets('a row opens the detail screen', (WidgetTester tester) async {
      await tester.pumpWidget(buildApp(experiences: const [_savedExperience]));

      await tester.tap(find.text('View Experience'));
      await tester.pumpAndSettle();
      expect(find.text('Full-Time, ongoing'), findsOneWidget);

      await tester.tap(find.text('IT Consultant'));
      await tester.pumpAndSettle();

      // only the detail screen shows the description and the star count
      expect(find.text('Built internal tools.'), findsOneWidget);
      expect(find.text('0 star(s)'), findsOneWidget);
    });
  });

  group('education list', () {
    testWidgets('the View Education card opens the list', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('View Education'));
      await tester.pumpAndSettle();

      expect(find.text('Search by degree'), findsOneWidget);
      // the fake backend answers with an empty array
      expect(find.text('No education found.'), findsOneWidget);
    });

    testWidgets('a row opens the detail screen', (WidgetTester tester) async {
      await tester.pumpWidget(buildApp(education: const [_savedEducation]));

      await tester.tap(find.text('View Education'));
      await tester.pumpAndSettle();
      expect(find.text('TU Darmstadt, 2026 to present'), findsOneWidget);

      await tester.tap(find.text('MSc Computer Science'));
      await tester.pumpAndSettle();

      // only the detail screen shows the description and the star count
      expect(find.text('Currently enrolled.'), findsOneWidget);
      expect(find.text('0 star(s)'), findsOneWidget);
    });
  });

  group('education form', () {
    Future<void> openForm(WidgetTester tester) async {
      await tester.pumpWidget(buildApp(initialToken: 'test-token'));
      // the card sits in the second grid row, below the edge of the test viewport
      await tester.ensureVisible(find.text('Add Education'));
      await tester.tap(find.text('Add Education'));
      await tester.pumpAndSettle();
    }

    testWidgets('refuses to save while the required fields are empty', (
      WidgetTester tester,
    ) async {
      await openForm(tester);

      // six fields do not fit the test viewport, so the button is scrolled to
      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a degree.'), findsOneWidget);
      expect(find.text('Enter an institution.'), findsOneWidget);
      expect(find.text('Pick a start date.'), findsOneWidget);
      expect(find.text('Education added!'), findsNothing);
    });

    testWidgets('saves once every required field is filled in', (
      WidgetTester tester,
    ) async {
      await openForm(tester);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'MSc Computer Science',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'TU Darmstadt');

      // the date fields are read only, the picker is the only way to fill them
      await tester.tap(find.byType(TextFormField).at(3));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Education added!'), findsOneWidget);
      expect(find.text('Degree: MSc Computer Science'), findsOneWidget);
    });
  });

  group('session', () {
    testWidgets('Add Experience asks for a login while signed out', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Add Experience'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a username.'), findsNothing);
      expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
      // the guard stopped the tap, so the form is not on the stack
      expect(find.text('Add Experience Form'), findsNothing);
    });

    testWidgets('an empty login form refuses to submit', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Add Experience'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a username.'), findsOneWidget);
      expect(find.text('Enter a password.'), findsOneWidget);
    });

    testWidgets('a successful login continues to the form', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Add Experience'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'tahirahmad');
      await tester.enterText(find.byType(TextFormField).at(1), 'secret');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();

      // the guard got its true back and pushed the form the tap was meant for
      expect(find.text('Add Experience Form'), findsOneWidget);
    });

    testWidgets('the Logout card says so when there is no session', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildApp());

      // the fourth card sits below the 600px test viewport, so the tap would miss
      await tester.ensureVisible(find.text('Logout'));
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(find.text('You are not logged in.'), findsOneWidget);
    });

    testWidgets('the Logout card revokes an existing session', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildApp(initialToken: 'test-token'));

      await tester.ensureVisible(find.text('Logout'));
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(find.text('Logged out.'), findsOneWidget);

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      // the drawer watches the session, so the tile flipped back
      expect(find.text('Login'), findsOneWidget);
    });

    testWidgets('a token the server rejects ends the session', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(initialToken: 'revoked-token', postStatus: 401),
      );

      await tester.tap(find.text('Add Experience'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'IT Consultant');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Built internal tools.',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(
        find.text('Session expired, please log in again.'),
        findsOneWidget,
      );
      expect(find.text('Experience added!'), findsNothing);

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      // the 401 cleared the token, so the drawer offers a login again
      expect(find.text('Login'), findsOneWidget);
    });
  });
}
