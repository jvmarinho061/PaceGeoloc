# Pace

A dark-themed running tracker built with Flutter — weekly progress, pace and
distance goals in a single dashboard.

![Dart](https://img.shields.io/badge/Dart-3.13%2B-0175C2?logo=dart&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-Material-02569B?logo=flutter&logoColor=white)
![Riverpod](https://img.shields.io/badge/Riverpod-3-2E7D6B)
![go_router](https://img.shields.io/badge/go__router-17-4A6FA5)

## Overview

Pace is a Flutter app for runners who want a clear view of their training. It
brings a weekly progress dashboard, a daily distance chart, average pace and
time stats, and a monthly distance goal into one dark, mobile-first interface.

The app follows a feature-first architecture, uses Riverpod 3 for state
management and go_router for navigation. The UI is currently in Brazilian
Portuguese.

> **Status:** early-stage project. Sign-in runs on Firebase Authentication; the
> dashboard still uses an in-memory repository. GPS tracking, data persistence
> and the remaining tabs are on the roadmap.

## Screenshots

<!-- lembrar de por tanto no ios quanto no android. -->

| Login | Home |
| --- | --- |
| _coming soon_ | _coming soon_ |

## Features

### Authentication

- Email/password sign-in with inline validation (Firebase Authentication)
- Sign-up with name, email and password
- Google sign-in
- Password reset email
- Session-based redirect between the login/sign-up screens and home

### Dashboard

- Personalized greeting with the current date
- Weekly distance vs. target with a daily bar chart
- Weekly summary with run count and percentage of the goal
- Average pace and total running time
- Monthly distance goal with progress bar
- Last run card with distance, duration and date

### Design & quality

- Custom dark theme with a green accent palette
- Inter typeface and a cropped SVG icon set
- Layout tested down to 320×568 at 1.35× text scale
- Unit and widget tests run with the real font loaded

## Tech stack

| Layer | Choice |
| --- | --- |
| Framework | Flutter (Material) |
| Language | Dart 3.13+ |
| State management | Riverpod 3 |
| Navigation | go_router 17 |
| Authentication | Firebase Auth + google_sign_in |
| Local storage | SQLite (sqflite) |
| Sync | Cloud Firestore |
| Maps | google_maps_flutter |
| Location | geolocator |
| Icons | flutter_svg |
| Typography | Inter |

## Getting started

### Requirements

- Flutter SDK with Dart 3.13+
- An Android or iOS device or emulator (Firebase is configured for these two
  platforms only)

### Run locally

```sh
git clone https://github.com/jvmarinho061/Corrida-com-Geolocaliza-o.git
cd Corrida-com-Geolocaliza-o
flutter pub get
flutter run
```

The app talks to the Firebase project `pacerun-c3b81`; its config files
(`lib/firebase_options.dart`, `android/app/google-services.json` and
`ios/Runner/GoogleService-Info.plist`) are committed.

- **Email/password:** create an account on the sign-up screen ("Criar conta"
  on the login screen). The Email/Password provider must be enabled in the
  Firebase console, under Authentication → Sign-in method.
- **Google on Android:** Google only accepts builds signed by a registered key.
  Add the SHA-1 and SHA-256 of your debug keystore to the Android app in the
  Firebase project, then run `flutterfire configure` again:

  ```sh
  keytool -J-Duser.language=en -list -v -alias androiddebugkey \
    -storepass android -keystore ~/.android/debug.keystore | grep SHA
  ```

- **Firestore:** runs are stored on the device and synced to Cloud Firestore.
  The access rules are in `firestore.rules`; publish them after changing them:

  ```sh
  firebase deploy --only firestore:rules
  ```

- **Google Maps:** the run screen needs a Maps API key, which is never
  committed. In Google Cloud, enable billing, **Maps SDK for Android** and
  **Maps SDK for iOS**, then put the key in two local files:

  | Platform | File | Line |
  | --- | --- | --- |
  | Android | `android/local.properties` | `MAPS_API_KEY=your_key` |
  | iOS | `ios/Flutter/Secrets.xcconfig` (copy `Secrets.example.xcconfig`) | `MAPS_API_KEY=your_key` |

  Rebuild the app afterwards; hot reload does not pick up the key. Restrict a
  shared test key by API. For production, use one key per platform, restricted
  by package name and SHA-1 (Android) or bundle ID (iOS).

### Checks

```sh
flutter analyze
flutter test
```

## Project structure

```text
lib/
├── app.dart
├── app_router.dart
├── app_routes.dart
├── main.dart
├── core/
│   ├── formatters/      # date and run formatting
│   ├── theme/           # colors, text styles and theme
│   └── widgets/         # shared widgets
└── features/
    ├── auth/
    │   ├── data/
    │   ├── domain/
    │   ├── presentation/
    │   └── auth_providers.dart
    └── home/
        ├── data/
        ├── domain/
        ├── presentation/
        └── home_providers.dart
```

## Architecture

- **Feature-first:** each feature owns its `domain`, `data` and `presentation`
  layers; shared code lives in `lib/core`.
- **Domain computes:** totals, pace and goal progress are derived in the domain
  layer (see `WeeklyProgress`), never in widgets.
- **Providers pick implementations:** only `<feature>_providers.dart` decides
  which repository to use, so tests can override them.
- **Auth routing:** `redirectForSession` is the single place that decides
  between the login/sign-up screens and home, based on `authSessionProvider`.

## Roadmap

- [x] Design system and dark theme
- [x] Login screen with validation
- [x] Sign-up screen
- [x] Home dashboard with weekly progress, stats and goals
- [x] Riverpod state management and auth redirect
- [x] Unit and widget tests
- [x] Firebase Authentication (email/password and Google)
- [ ] Sign-out
- [ ] GPS run tracking
- [ ] Activity, Goals and Profile tabs
- [ ] Data persistence and backend
- [ ] English localization
