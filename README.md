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

1. **What is a widget tree and how do parent and child relate?**

   Everything on screen is a widget and widgets nest, so a screen is just one tree. In
   `menu.dart` the `Scaffold` is the root. It holds an `AppBar`, a `LeftDrawer` and a
   body. The body is a `SingleChildScrollView` with a `Column` inside. That column has a
   `Row` of three `InfoCard` widgets and a `GridView.count` of `ItemCard` widgets. Each
   `ItemCard` is a `Material` with an `InkWell` wrapped around a `Column` of an `Icon` and
   a `Text`.

   The parent decides where a child goes and how much space it gets. The child decides
   what to draw in that space. That's why each `InfoCard` sits inside an `Expanded`. The
   card has no width of its own and the `Row` hands out equal thirds. I had it the other
   way round first, with a fixed width on the card. Three of those plus their margins came
   out wider than the screen.

2. **Which widgets are used in this project and what is each one for?**

   On the home screen that Assignment 7 builds:

   - `Scaffold` gives the page frame with its app bar, drawer and body
   - `AppBar` is the title bar
   - `SingleChildScrollView` lets the content scroll on a short screen
   - `Column` and `Row` stack children vertically and horizontally
   - `Expanded` makes the three info cards share the width
   - `SizedBox` adds fixed gaps
   - `Center` and `Padding` position and inset whatever is inside them
   - `GridView.count` lays the action cards out in three columns
   - `Text` draws the labels
   - `Theme.of(context)` supplies the app bar colour

   Two of the widgets are mine. `InfoCard` is a `Card` with a `Padding` and a `Column` of
   two `Text` widgets, one for the label and one for the value. `ItemCard` is a `Material`
   carrying the card colour with an `InkWell` for the tap and the ripple. Inside that sit
   a `Container`, a `Center`, a `Column`, an `Icon` and a `Text`. The tap goes through
   `ScaffoldMessenger.of(context)` and shows a `SnackBar`.

   `LeftDrawer` is a `Drawer` with a `DrawerHeader` and a `ListView` of `ListTile`
   entries. Above all of it sits `MaterialApp` in `main.dart`, wrapped in a
   `MultiProvider` with a `Provider` and a `ChangeNotifierProvider`. That's where the
   later screens get the API client and the session from.

3. **What is `MaterialApp` for and why is it usually the root?**

   It sets up the stuff everything below assumes is already there. The `Navigator` that
   `Navigator.push` pushes onto, the `ThemeData` that `Theme.of(context)` reads, the text
   direction, the default text styles and the localisations that Material widgets like
   `showDatePicker` need. `home` names the first screen.

   Putting it at the root means any widget underneath can look those things up through its
   own context. In `main.dart` it carries a `ColorScheme.fromSeed(seedColor:
   Colors.indigo)`, so one colour choice reaches every screen. Without it `Navigator.push`
   and `Theme.of` have nothing to find and throw.

4. **What is the difference between `StatelessWidget` and `StatefulWidget` and when do you
   need which?**

   A `StatelessWidget` gets built from the values handed to it and never changes them.
   `MyHomePage`, `InfoCard` and `ItemCard` are all stateless. The NPM, the name, the class
   and the list of action cards don't change. A tap only shows a snack bar, which is the
   messenger's job and not the card's.

   A `StatefulWidget` keeps a `State` object that survives rebuilds and can call
   `setState` to trigger a new one. I need that as soon as the widget itself remembers
   something. `EducationFormPage` holds the typed values, the dates picked from the
   calendar and the flag that disables Save while a request runs. The list screens hold
   the `Future` of the current request. My rule of thumb is simple: if nothing inside has
   to be remembered between builds, stateless is fine and cheaper.

5. **What is `BuildContext` and why does it matter inside `build`?**

   It's the handle to where a widget sits in the tree. That's how a widget looks upward
   for things an ancestor provides, which is what `Theme.of(context)`,
   `ScaffoldMessenger.of(context)`, `Navigator.push(context, ...)` and `context.read` all
   do. The lookup walks up from that spot, so the same call somewhere else can find a
   different answer. A context taken from the wrong widget finds the wrong ancestor or
   nothing at all.

   The part that actually caught me out is that a context is only valid while its widget
   is mounted. In `item_card.dart` the tap handler grabs `ScaffoldMessenger.of(context)`
   into a local variable before the first `await` and checks `context.mounted` afterwards.
   The login guard pushes a screen of its own, so by the time it comes back the original
   widget might be gone. Using the context after that throws.

6. **What is hot reload, how does hot restart differ and when is a restart unavoidable?**

   Hot reload pushes the changed code into the running app and rebuilds the tree while
   keeping the state. Change a colour or a string and it's there almost instantly, with a
   half filled form still half filled. Hot restart drops the state, runs `main` again and
   builds from scratch. Slower, but clean.

   Reload isn't enough when the change sits somewhere that only runs once. Code in
   `initState`, a field initialiser or anything static has already executed, so the old
   value sticks around until a restart. The same goes for switching a widget between
   stateless and stateful or for changing `main` itself. In this app a changed `AuthState`
   also needs a restart to lose its token, because the token lives in memory on a provider
   that a reload doesn't recreate.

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

1. **What is the difference between `Navigator.push()`, `Navigator.pushReplacement()` and
   `Navigator.pop()`, which one opens the form from the action card and how does the
   drawer get back Home?**

   `push` puts a new screen on top and keeps the one below, so the system back button or a
   `pop` gets you back. `pushReplacement` puts the new screen on and throws the current
   one away, so the stack doesn't grow. `pop` takes the top screen off and hands control
   back to whatever is underneath, with a result if you want one.

   The Add Education card uses `push`, so back returns to the menu. That's what a card
   opened from the home screen should do.

   The drawer uses `pushReplacement` everywhere, Home included. It's reachable from every
   screen, so pushing would stack Home on Home on Home until the back button needed a
   dozen taps. Home with `pushReplacement` doesn't walk back through the stack, it swaps
   the current screen for a fresh `MyHomePage`. From the user's side that looks the same.

2. **How do `Scaffold`, `AppBar` and `Drawer` keep the pages consistent and where does a
   theme colour appear on more than one page?**

   Every screen is a `Scaffold` with an `AppBar` and the same `LeftDrawer`, so the frame
   is identical and only the body changes. The drawer is one widget shared by all of them
   rather than a copy per screen, which means a new destination gets added in one file and
   shows up everywhere. `Scaffold` also owns the things that need to know about the frame,
   like snack bars and the space the keyboard takes.

   `Colors.indigo` is the colour running through all of it. It's the seed in
   `ColorScheme.fromSeed` in `main.dart` and the app bar background on the education form,
   the experience form, both list screens and both detail screens. It's also the
   background of the `DrawerHeader`. The home screen uses
   `Theme.of(context).colorScheme.primary` instead, which comes from that same seed.

3. **Why this layout for the form and what do the spacing and scrolling widgets do when
   space runs out?**

   It's a `Form` around a `SingleChildScrollView` with a `Column`. Each field sits in a
   `Padding` of 8 and the Save button is in an `Align` at the bottom. The column keeps the
   fields in the order of the model. The padding stops them touching each other and the
   edges. The alignment puts Save somewhere predictable.

   The scroll view is the part that earns its place. Six fields plus an open keyboard are
   taller than a phone screen. A plain `Column` would overflow, which Flutter paints as a
   yellow and black stripe while Save sits off screen and can't be tapped at all. With the
   scroll view the content moves instead and everything stays reachable. My widget test
   shows it from the other side: it has to call `tester.ensureVisible` before tapping
   Save, because in the 800 by 600 test viewport the button starts below the fold.

4. **What do `GlobalKey<FormState>`, `validator` and `validate()` do when Save is pressed,
   and why is picking the right input widget not enough?**

   The `GlobalKey<FormState>` gives `_submit` a handle on the form from outside the build
   method, so it can reach the state without the form passing anything down. Each field
   has its own `validator`, a function that gets the current value and returns an error
   message or null. `_formKey.currentState!.validate()` runs all of them, writes each
   message under its field and returns one bool. That's why `_submit` can start with `if
   (!validate()) return;`.

   The form rejects an end date that comes before the start date. Both date fields are
   `readOnly` and can only be filled from `showDatePicker`, so neither can ever contain
   junk text. Two perfectly valid dates can still be in the wrong order though. That's the
   whole point. An input widget or a keyboard type only decides which keys you get
   offered. It doesn't survive a paste and it knows nothing about a rule spanning two
   fields. Same with the degree: a keyboard can't tell a real degree from three spaces, so
   the validator trims first and then checks.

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

1. **Why `@JsonSerializable(fieldRename: FieldRename.snake)` and `@JsonKey(includeToJson:
   false)` instead of passing raw maps around and which bug did that prevent?**

   A generated model keeps the conversion in one place and makes it part of the type
   system. `fieldRename: FieldRename.snake` maps Dart's `startedAt` onto the API's
   `started_at` on its own, so the two naming styles can't drift apart and a misspelled
   key can't quietly drop a field. `@JsonKey(includeToJson: false)` sits on `id` and on
   the computed fields like `starCount`, `isStarred` and `levelDisplay`, so a new entry
   never sends values the server assigns itself. With a hand written map the compiler
   takes any key at all and the mistake only turns up as a 400 at runtime.

   The actual bug was the dates. On the Django side `started_at` and `ended_at` are a
   `DateField`, not a `DateTimeField`. `DateTime.toIso8601String()` gives you a full
   timestamp, which DRF refuses. Because the conversion lives in the model, the fix was
   two small functions, `_dateToJson` and `_endDateToJson`, that cut the string at the
   `T`, with a comment saying why. If I'd built the map inside the form widget I'd have
   had to repeat that fix at every call site and I'd have missed one.

2. **Why initialise the `Future` in `initState()` rather than in `build()` and why should
   `ApiClient` throw instead of returning null?**

   `build` runs again on every rebuild. Rebuilds happen for all sorts of reasons that have
   nothing to do with the data. A keyboard opening. A parent rebuilding. A `setState`
   somewhere else. Calling `getEducation()` in `build` would fire a new request each time
   and `FutureBuilder` would see a new future every pass and drop back to its loading
   state, so the list would flicker and never settle. In `_EducationListPageState` the
   future gets created once in `initState` and stored in `_educationFuture`. The only
   thing that replaces it is `_reload`, which does it on purpose inside `setState`.

   Returning null throws away everything the failure said. The caller knows something went
   wrong but not what, so a missing endpoint, a rejected token and an empty list all look
   identical. The null then keeps flowing until something else crashes far away from the
   cause. `ApiException` carries the status code. `_errorText` uses it to tell 401 and 403
   apart from a 404 that really means the base URL is wrong. The form uses it to clear the
   session on a 401 instead of just showing an error. It also makes `FutureBuilder`
   behave, because a thrown error lands in `snapshot.hasError` and the retry path.

3. **How do Django's `SessionAuthentication` and DRF's `TokenAuthentication` compare and
   why does the app use the token while the backend keeps both?**

   A session identifies a browser. The server stores it and the browser carries a cookie
   that it attaches to every request on its own, which is handy on a website and is
   exactly why that path needs CSRF protection. A token identifies a client. It's handed
   out once at `/api/v1/auth/token/`, lives only in the client and goes out only when the
   code puts it into an `Authorization: Token <key>` header. Nothing happens
   automatically, so there's no CSRF problem to solve.

   The Flutter app has no cookie jar and no HTML forms, so a token fits better. It also
   means the app can talk to the same endpoints from a different device entirely. The
   backend keeps `SessionAuthentication` because the Django site still runs on sessions
   and its own pages call the same API from the browser.

   One detail from the day I added the token login is worth remembering. Putting
   `TokenAuthentication` in front of `SessionAuthentication` in the global settings
   changed the answer to an anonymous write from 403 to 401, because DRF returns 401 as
   soon as an authenticator advertises a `WWW-Authenticate` scheme. I had to update the
   tests for that. It isn't a bug.

4. **What do the `build` and `build_apk` jobs do and why is `*.g.dart` gitignored if CI
   needs it?**

   `build` hands the work to the reusable `very_good_workflows` workflow. It installs the
   dependencies, runs the `setup` step, which is `dart run build_runner build`, checks the
   formatting, runs `flutter analyze` and runs the tests against a coverage threshold. The
   Flutter version is pinned to 3.50.1 there. `flutter analyze` exits non-zero on
   information level diagnostics, so a newer stable could turn a green run red without
   anyone changing a line.

   `build_apk` runs after it and does what a local machine would. Pin Java 17, install the
   same Flutter, fetch the packages, generate the code again, run `flutter build apk
   --release` with the API base URL passed in as a `--dart-define`, then upload
   `app-release-apk` as an artifact.

   `*.g.dart` is generated output, so committing it would mean two sources of truth for
   the same information. The moment the model changes and I forget to run the generator,
   the checked in file is wrong while still compiling and I only find out at runtime. It
   also causes merge conflicts in a file nobody edits by hand. Regenerating it in CI costs
   a few seconds and proves something a committed file never could, which is that the
   generator still turns the current model into code that formats, analyses and builds.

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
