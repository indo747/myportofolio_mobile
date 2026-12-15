[![CI](https://github.com/indo747/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/indo747/myportofolio_mobile/actions/workflows/main.yaml)

Name : Tahir Ahmad
NPM : 2606816466
Class : PBP

# MyPortfolio Mobile

Flutter mobile client for my personal portfolio in Platform-Based Programming
(CSGE602022) at Universitas Indonesia, odd semester 2026/2027. It is the companion
to the Django web portfolio at
[indo747/myportofolio](https://github.com/indo747/myportofolio) and reads from that
project's `/api/v1/` endpoints.

The home screen shows three info cards with my student details and a grid of action
cards. View Experience and View Education each open a list that is loaded from the
backend and lead to a detail screen. Add Experience and Add Education ask for a login
and then post a new entry through the API. Logout revokes the token. Experience is the
section the tutorials build on, Education the one the individual assignments build on.

## Setup

The backend has to run first. Clone
[indo747/myportofolio](https://github.com/indo747/myportofolio), follow its own README,
then start it:

```
./env/bin/python manage.py runserver
```

Then, in this repository:

```
flutter pub get
dart run build_runner build
```

`build_runner` is not optional. `lib/models/experience.g.dart` is generated and
gitignored, so a fresh clone does not compile until it has been written once.

The backend address is a compile time constant, so it is passed per run target:

```
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
flutter run                                   # Android emulator, uses 10.0.2.2:8000
adb reverse tcp:8000 tcp:8000 && flutter run --dart-define=API_BASE_URL=http://localhost:8000
```

`10.0.2.2` is the alias the Android emulator uses for the host machine, which is why it
is the default and the emulator needs no flag. A browser has no such alias, so Chrome
needs the explicit value. A physical device needs `adb reverse` first, because
`localhost` there means the phone itself. Running from an IDE instead of the terminal
means the define has to go into the run configuration, otherwise the build silently
falls back to the emulator default.

Checks, the same three the pipeline runs:

```
flutter analyze
dart format --output=none --set-exit-if-changed lib test
flutter test
```

## Notes on the Flutter version

This project was built with Flutter 3.50.1 and Dart 3.14.0. From Flutter 3.47 onwards
`package:flutter/material.dart` is deprecated in favour of
`package:material_ui/material_ui.dart`, and `flutter create` already adds `material_ui`
to `pubspec.yaml` and uses it in the generated widget test. Tutorial 08 still shows the
old import, Tutorial 09 uses the new one. Everything here uses the new one, so
`flutter analyze` reports nothing. That matters because it exits with code 1 even on
information level diagnostics.

## Deviations from the tutorial code

The body of the home screen is wrapped in a `SingleChildScrollView` and the `GridView`
no longer scrolls on its own, otherwise the info row and the grid overflow the screen on
short viewports.

The drawer header gives its title one line and lets the subtitle take whatever is left,
otherwise the fixed header height overflows. This shows up in `flutter test` first,
because the test renderer uses a fallback font whose glyphs are square, so text is far
wider there than in a browser.

The end date in the form comes from a date picker and the field is read only. Free text
would reach the Django API as an invalid datetime.

The info cards no longer set their own width. The tutorial gives each one a third of the
screen, which together with the card margins is wider than the screen, so a phone showed
a 24 pixel overflow stripe. The row hands out equal thirds with `Expanded` instead.

`MyApp` takes its `ApiClient` as a constructor argument instead of building one inside
`Provider.create`. That is the only seam a widget test can use to inject a fake HTTP
client, and without it every test would fire real requests at the backend.

The tutorial's step 4.4 asks for the form inputs to be matched against the serializer by
adding a Project URL field. That step is skipped on purpose. The five fields already map
one to one onto the writable fields of `ExperienceSerializer`, so following it literally
would mean adding a column to the Django model that nothing asks for.

The API client decodes with `utf8.decode(response.bodyBytes)` rather than
`response.body`. DRF answers without a charset, and `package:http` then falls back to
latin-1, which mangles every non-ASCII character in a title or a description.

`--delete-conflicting-outputs` is dropped from the `build_runner` calls. The option was
removed in build_runner 2.17, which only warns and carries on, but the warning would
appear in every local run and every CI log.

The CI pins `flutter_version: 3.50.1`. The reusable workflow otherwise builds on
whatever stable ships that day, and since `flutter analyze` exits 1 even on information
level diagnostics, a newer stable could turn a green run red without a code change.

## Weekly progress

### Tutorial 08

Created the project, split the home screen out of `main.dart` into `lib/menu.dart`,
turned it into a `StatelessWidget`, built the reusable `InfoCard` and `ItemCard` widgets
and the `ItemHomepage` model, gave every action card its own colour and wired the taps to
a snack bar. Replaced the generated counter test with three widget tests covering the
info cards, the action cards and the snack bar.

### Tutorial 09

Added a `LeftDrawer` with entries for the home screen and the add form, and an
`ExperienceFormPage` with a `Form`, a `GlobalKey<FormState>`, validation and a dialog
that shows what was entered. The form fields mirror the `Experience` model of the Django
backend, so the same data can be posted to `/api/v1/experience/` later: role,
description, type of work as a dropdown of the model's own choices, an optional image
URL and an optional end date.

The drawer uses `pushReplacement` so the destinations do not pile up on the navigation
stack, while the action card uses `push` so the back button returns to the menu.

Refactored the files afterwards. Screens live in `lib/screens/`, reusable widgets in
`lib/widgets/`:

```
lib/
├── main.dart
├── screens/
│   ├── menu.dart
│   └── experience_form.dart
└── widgets/
    ├── info_card.dart
    ├── item_card.dart
    └── left_drawer.dart
```

Grew the widget tests to eight, covering the info cards, the action cards, the snack
bar, the drawer, the navigation to the form, the two validation rules and the dialog
contents.

### Tutorial 10

The app stopped being a mock and now talks to the Django backend.

On the Django side, `rest_framework.authtoken` and `django-cors-headers` were installed,
`TokenAuthentication` was put in front of `SessionAuthentication` in the global
`REST_FRAMEWORK` settings, and `/api/v1/auth/token/` and `/api/v1/auth/logout/` were
added. The five API views lost their `@authentication_classes([SessionAuthentication])`
decorators, because a per view decorator overrides the global setting and an
`Authorization` header would simply never have been looked at. One side effect of that
reorder is visible in the tests: an anonymous write now answers 401 instead of 403,
since DRF returns 401 when an authenticator advertises a `WWW-Authenticate` scheme.

On the Flutter side:

```
lib/
├── config.dart                     API_BASE_URL as a compile time constant
├── main.dart                       MultiProvider over ApiClient and AuthState
├── models/
│   └── experience.dart             @JsonSerializable, mirrors ExperienceSerializer
├── screens/
│   ├── menu.dart
│   ├── experience_list.dart        FutureBuilder, search, pull to refresh, retry
│   ├── experience_detail.dart
│   ├── experience_form.dart        validated form, now an authenticated POST
│   └── login_screen.dart
├── services/
│   ├── api_client.dart             every HTTP call, throws ApiException on non 2xx
│   └── auth_state.dart             ChangeNotifier holding the token
└── widgets/
    ├── info_card.dart
    ├── item_card.dart
    ├── left_drawer.dart
    └── auth_guard.dart             ensureLoggedIn
```

Reading is public and sends no token. Writing sends `Authorization: Token <key>`, with
the literal word `Token`, which is the only scheme DRF's `TokenAuthentication` accepts.
The token lives in memory on `AuthState` and is deliberately not persisted, so closing
the app signs the session out. `ensureLoggedIn` is called in three places: the drawer
tile, the action card and `_submit` itself. The third is not redundant, it catches a
token that was revoked while the form sat open, and a 401 from the server clears the
session and asks for a login again.

Finally `.github/workflows/main.yaml`, with a `build` job delegating to
`very_good_workflows` (pub get, build_runner, format, analyze, test) and a `build_apk`
job that uploads the release APK as the `app-release-apk` artifact. `min_coverage` is 0
because the reusable workflow otherwise demands 100. The APK is signed with the debug
keystore, which is what `flutter create` sets up, so it is not a distributable build.

The widget tests grew from eight to sixteen. Every test runs against a `MockClient`, so
no test can reach a real backend. They cover the list, the detail screen, the login
guard, a successful login, both logout cases and a token the server rejects.

The whole chain was checked by hand against a running backend as well: the list loads
real rows, Add Experience while signed out lands on the login screen, logging in
continues to the form, saving answers 201 and the row appears in Django, and deleting
the token server side then saving again shows "Session expired, please log in again."

Two things do not work and are not code faults. The deployed backend on PWS cannot be
reached, because logging in at pws.cs.ui.ac.id fails with an SSO error that also blocked
Tutorial 01, so only the local targets were testable. And the `API_BASE_URL` repository
variable the pipeline reads has to be created in the GitHub settings by hand; until then
the APK falls back to the emulator address.

### Assignment 7

**AI Disclosure**

Google Gemini was used as a learning assistant while familiarizing myself with Flutter and
Dart. Since Flutter introduces a different development approach compared to Django, I mainly
used AI to clarify unfamiliar concepts and terminology.

**Prompt strategy**

- I asked for explanations of widget trees and parent-child relationships between widgets.
- I discussed the differences between `StatelessWidget` and `StatefulWidget` and when each
  should be used.
- I asked Gemini to explain the purpose of `BuildContext` and how it relates to the `build()`
  method.
- I also requested feedback on the organization of existing widgets and suggestions for making
  reusable components easier to understand.
- Where necessary, I used AI to explain Dart syntax and analyzer messages.
- I asked for explanations of how widget properties can be used to customize individual
  components without duplicating their implementation.

**Limitations and manual verification**

- Some Flutter concepts can be explained theoretically but are easier to understand by
  observing their actual behaviour in the application.
- General Flutter examples may introduce unnecessary complexity for a basic assignment.
- Suggestions need to remain consistent with the widget structure introduced in Tutorial 08.
- The final application behaviour and analyzer results need to be checked in the local Flutter
  environment.
- Additional abstractions are not necessarily beneficial when the existing widget structure is
  already sufficiently clear.

### Assignment 8

**AI Disclosure**

**Tools and purpose**

- Google Gemini was used to clarify Flutter navigation, form handling and layout concepts.
- I also used AI for feedback on existing code, readability improvements and explanations of
  potential UI problems.

**Prompt strategy**

- I asked questions about `Navigator.push()`, `Navigator.pushReplacement()` and
  `Navigator.pop()` to better understand how Flutter manages its navigation stack.
- For the form implementation, I discussed the relationship between `GlobalKey<FormState>`,
  `validator` and `validate()`.
- I asked why selecting a specific keyboard type is not sufficient to guarantee valid user
  input.
- I used Gemini to understand how scrolling and layout widgets behave when the available
  screen space becomes limited.
- I also requested small refactoring suggestions for existing form and navigation code without
  changing the intended functionality.
- Where appropriate, AI was used to suggest clearer comments for parts of the implementation
  that were less straightforward.

**Limitations and manual verification**

- Layout suggestions need to be tested on different screen sizes because AI cannot directly
  confirm how the interface behaves when the keyboard is open.
- Navigation suggestions need to account for both the action cards and the shared drawer.
- Input validation must follow the requirements of the actual portfolio model rather than
  generic form examples.
- Readability improvements should not introduce unnecessary widgets or additional complexity.
- Navigation and form validation need to be verified through actual interaction with the
  application.

### Assignment 9

**AI Disclosure**

**Tools and purpose**

- Google Gemini was used as a supporting tool for understanding the integration between
  Flutter and Django REST Framework.
- AI assistance mainly focused on API communication, JSON serialization, token-based
  authentication, error analysis and CI/CD concepts.
- I also used it to review selected code snippets and discuss possible improvements to the
  existing implementation.

**Prompt strategy**

- I divided my questions into smaller topics instead of requesting a complete backend
  integration.
- I asked Gemini to explain how `JsonSerializable` converts JSON responses into Dart objects
  and why server-generated fields should be excluded from outgoing requests.
- I discussed the differences between Django's `SessionAuthentication` and DRF's
  `TokenAuthentication`.
- For asynchronous data loading, I asked why a `Future` should be initialized in `initState()`
  instead of directly inside `build()`.
- I used AI to understand possible causes of unsuccessful HTTP requests and how different
  response codes should be handled.
- For CI/CD, I asked for explanations of GitHub Actions, automated analysis, code generation
  and APK artifacts.
- I also requested feedback on code readability, error handling and possible refactoring of
  existing API-related functions.
- AI was additionally used to clarify the relationship between generated Dart files,
  dependency configuration and the automated build process.

**Limitations and manual verification**

- API suggestions depend on the actual Django endpoints, serializer fields and authentication
  configuration.
- Generic authentication examples may not match the token handling implemented in Tutorial 10.
- AI cannot confirm successful backend integration without the application communicating with
  the actual Django server.
- CI/CD explanations do not replace checking the workflow results directly on GitHub.
- Generated files, environment configuration and API URLs need to be checked against the actual
  project setup.
- Sensitive information such as authentication tokens must not be included in publicly
  accessible documentation.

## Use of AI

Google Gemini Flash 3.6 was used to explain individual assignment requirements and to
review/check the written code.
