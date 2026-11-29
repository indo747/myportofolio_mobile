Name : Tahir Ahmad
NPM : 2606816466
Class : PBP

# MyPortfolio Mobile

Flutter mobile client for my personal portfolio in Platform-Based Programming
(CSGE602022) at Universitas Indonesia, odd semester 2026/2027. It is the companion
to the Django web portfolio at
[indo747/myportofolio](https://github.com/indo747/myportofolio) and will read from
that project's `/api/v1/` endpoints in a later tutorial.

The home screen shows three info cards with my student details and a grid of action
cards for the portfolio sections the Django backend serves, namely Experience and
Education. Each action card currently answers with a snack bar.

## Setup

```
flutter pub get
flutter run -d chrome
```

Chrome is the lightest target and needs no Android SDK or Xcode. To run on an Android
emulator or a connected device instead, use `flutter run`.

Checks:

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

Three changes against the tutorial code, all of them caught by the widget tests.

The body of the home screen is wrapped in a `SingleChildScrollView` and the `GridView`
no longer scrolls on its own, otherwise the info row and the grid overflow the screen on
short viewports.

The drawer header gives its title one line and lets the subtitle take whatever is left,
otherwise the fixed header height overflows. This shows up in `flutter test` first,
because the test renderer uses a fallback font whose glyphs are square, so text is far
wider there than in a browser.

The end date in the form comes from a date picker and the field is read only. Free text
would reach the Django API as an invalid datetime in the next tutorial.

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

## Use of AI

Google Gemini Flash 3.6 was used to explain individual assignment requirements and to
review/check the written code.
