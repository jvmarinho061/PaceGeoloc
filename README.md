# Pace

A dark-themed, offline-first running tracker built with Flutter — track runs
with GPS, follow weekly progress, manage distance goals and keep your history
synced across devices.

![Dart](https://img.shields.io/badge/Dart-3.13%2B-0175C2?logo=dart&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-Material-02569B?logo=flutter&logoColor=white)
![Riverpod](https://img.shields.io/badge/Riverpod-3-2E7D6B)
![go_router](https://img.shields.io/badge/go__router-17-4A6FA5)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%26%20Firestore-FFCA28?logo=firebase&logoColor=black)
![SQLite](https://img.shields.io/badge/SQLite-sqflite-003B57?logo=sqlite&logoColor=white)

## Overview

Pace is a mobile running app with authentication, a personalized dashboard,
live GPS run tracking on a native map, distance goals and offline-first sync.
It is built with a feature-first architecture using Riverpod 3 for state
management, go_router for navigation, SQLite as the local source of truth and
Cloud Firestore as the remote backend. The UI is currently in Brazilian
Portuguese.

> **Status:** working MVP under active development. Authentication, dashboard,
> GPS run tracking, goals, profile and activity sync are implemented. The
> Activity history tab and English localization are on the roadmap.

## Screenshots

| Login | Home | Live run |
| --- | --- | --- |
| _coming soon_ | _coming soon_ | _coming soon_ |

## Features

### Authentication & account

- Email/password sign-in with inline validation (Firebase Authentication)
- Sign-up with name, email and password
- Google Sign-In
- Password reset email
- Personalized Home greeting using the signed-in user's name, with fallbacks
  to the email prefix and a generic runner label
- Sign-out with confirmation dialog

### Dashboard

- Personalized greeting with the current date
- Weekly distance vs. target with a daily bar chart
- Weekly run count, percentage of the goal, average pace and total time
- Monthly distance goal with progress bar
- Most recent saved run card with distance, duration and date

### Live run tracking

- Three-second countdown before starting
- GPS status indicator and location fixes
- Native Google Map with current position and route segments
- Real-time distance, average pace and elapsed time
- Pause/resume and finish with confirmation
- Finished runs saved locally and queued for Cloud Firestore sync

### Goals

- Daily, weekly and monthly distance goals
- Progress cards and a bottom sheet to add or edit targets
- Local persistence per account

### Offline-first sync

- SQLite is the source of truth; the UI reads only local data
- Explicit pull-then-push sync against Cloud Firestore (Firestore cache disabled)
- Per-user access rules in `firestore.rules`
- Route points uploaded in batches of up to 500 operations
- Logical deletion with tombstones until the server confirms
- Conflict resolution based on `updatedAt` and the server-driven pull cursor
- Sync scheduler triggered on session start, app resume and retry backoff

### Design & quality

- Custom dark theme with a green accent palette
- Inter typeface and a cropped SVG icon set
- Layout tested down to 320×568 at 1.35× text scale
- Unit, widget, database, sync and map tests using the real font
- Test doubles such as fake repositories, `sqflite_common_ffi` and
  `fake_cloud_firestore`

## Tech stack

| Layer | Choice |
| --- | --- |
| Framework | Flutter (Material) |
| Language | Dart 3.13+ |
| State management | Riverpod 3 |
| Navigation | go_router 17 |
| Authentication | Firebase Auth + google_sign_in |
| Local storage | SQLite (sqflite) |
| Remote sync | Cloud Firestore |
| Maps | google_maps_flutter |
| Location | geolocator |
| Icons | flutter_svg |
| Typography | Inter |
| Testing | flutter_test, sqflite_common_ffi, fake_cloud_firestore |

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

## Architecture

- **Feature-first:** each feature owns its `domain`, `data` and `presentation`
  layers; shared code lives in `lib/core`.
- **Domain computes:** totals, pace and goal progress are derived in the domain
  layer (see `WeeklyProgress` and `GoalsOverview`), never in widgets.
- **Providers pick implementations:** only `<feature>_providers.dart` decides
  which repository or data source to use, so tests can override them.
- **Session-driven routing:** `redirectForSession` is the single place that
  decides between the login/sign-up screens and Home, based on
  `authSessionProvider`.
- **Offline-first:** SQLite is the source of truth; `ActivitySyncService` pulls
  remote changes and then pushes local pending activities.
- **Targeted rebuilds:** `RunPage` lets each section `select` only the state it
  renders, so the one-second timer never rebuilds the native map.

```mermaid
flowchart LR
  UI[Presentation / widgets] --> Providers[Riverpod providers]
  Providers --> Repositories[Repositories & services]
  Repositories --> SQLite[(SQLite)]
  Repositories --> Firestore[(Cloud Firestore)]
  Repositories --> FirebaseAuth[Firebase Auth]
```

## Project structure

```text
lib/
├── app.dart
├── app_router.dart
├── app_routes.dart
├── app_shell.dart
├── main.dart
├── core/
│   ├── database/        # SQLite schema and provider
│   ├── formatters/      # date and run formatting
│   ├── theme/           # colors, text styles and theme
│   └── widgets/         # shared widgets
└── features/
    ├── activity/
    │   ├── data/
    │   │   ├── local/   # activities, points, sync cursor
    │   │   └── remote/  # Firestore data source
    │   └── presentation/
    ├── auth/
    │   ├── data/        # Firebase Auth and Google Sign-In
    │   ├── domain/
    │   ├── presentation/ # login, sign-up and stores
    │   └── auth_providers.dart
    ├── goals/
    │   ├── data/
    │   ├── domain/
    │   ├── presentation/
    │   └── goals_providers.dart
    ├── home/
    │   ├── data/
    │   ├── domain/
    │   ├── presentation/
    │   └── home_providers.dart
    ├── profile/
    │   └── presentation/
    └── run/
        ├── data/        # geolocator location repository
        ├── domain/      # session, summary and GPS signal
        └── presentation/ # live run, countdown and Google Map
assets/
test/
firestore.rules
```

## Roadmap

- [x] Design system and dark theme
- [x] Login, sign-up and password reset
- [x] Firebase Authentication (email/password and Google)
- [x] Session-based routing and sign-out
- [x] Home dashboard with weekly progress, stats and goals
- [x] Personalized greeting from the signed-in user
- [x] GPS run tracking with a native map, pause/resume and finish flow
- [x] SQLite local persistence
- [x] Activity sync with Cloud Firestore
- [x] Goals tab with daily, weekly and monthly targets
- [x] Profile tab
- [x] Unit, widget, database, sync and map tests
- [ ] Activity history tab
- [ ] Goals sync with Cloud Firestore
- [ ] English localization
- [ ] CI pipeline

## Author

Developed by [jvmarinho061](https://github.com/jvmarinho061).
