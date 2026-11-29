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
`package:material_ui/material_ui.dart`, and `flutter create` already adds
`material_ui` to `pubspec.yaml` and uses it in the generated widget test. The course
material still shows the old import. I followed the newer one so that `flutter analyze`
reports no issues, because it exits with code 1 even on information level diagnostics.

One other change against the tutorial code: the body of the home screen is wrapped in a
`SingleChildScrollView` and the `GridView` no longer scrolls on its own. Without that the
info row and the grid overflow the screen on short viewports, which the widget tests
caught right away.

## Weekly progress

### Tutorial 08

Created the project, split the home screen out of `main.dart` into `lib/menu.dart`,
turned it into a `StatelessWidget`, built the reusable `InfoCard` and `ItemCard` widgets
and the `ItemHomepage` model, gave every action card its own colour and wired the taps to
a snack bar. Replaced the generated counter test with three widget tests covering the
info cards, the action cards and the snack bar.

## Use of AI

Google Gemini Flash 3.6 was used to explain individual assignment requirements and to
review/check the written code.
