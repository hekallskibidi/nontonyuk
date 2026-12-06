# NontonYuk

Flutter TV-series discovery and personal watchlist app. Uses TVMaze for public catalog, search, show details and episodes; Firebase Authentication and Cloud Firestore for private user watchlists.

## Current implementation

- Public Home catalog from TVMaze, search with debounce/cancellation, and client-side genre filter.
- Detail screen with sanitized synopsis and episode list.
- Firebase email/password authentication.
- User-scoped Firestore watchlist: add, read in real time, update status/note, and delete.
- Two-tab shell (Home and Watchlist), with Account information embedded in Watchlist.
- Neon Rush Full Dark visual system.

Dark/Light preference persistence and Hive CE offline caching are not implemented in this source package; they remain optional follow-up work and are intentionally not included as unused dependencies.

## Requirements

Install Flutter SDK, Android SDK/Android Studio command-line tools, Git, Python 3, and Firebase CLI. Verify `flutter doctor` before continuing.

## 1. Prepare Android platform scaffold

This source archive includes a safe `firebase_options.dart` placeholder so Dart imports resolve during analysis. It intentionally excludes generated Android Gradle files and real Firebase project configuration. The placeholder throws on startup; replace it with your own Firebase configuration before running or building. Run this from PowerShell in the extracted project folder:

```powershell
.\bootstrap.ps1
```

The script creates an Android platform scaffold in a temporary directory and copies only the `android/` platform folder into this source project. It sets the application label to `NontonYuk` and adds the INTERNET permission. It does not overwrite `lib/` or `pubspec.yaml`. If `android/` already exists, it leaves it unchanged.

## 2. Configure Firebase

1. Create or select a Firebase project in the Firebase Console.
2. Enable **Authentication → Sign-in method → Email/Password**.
3. Create a Cloud Firestore database.
4. Install and authenticate Firebase CLI (`firebase login`).
5. Install FlutterFire CLI and configure the Android app:

```powershell
dart pub global activate flutterfire_cli
flutterfire configure --platforms=android
```

Select the Firebase project and Android app `com.hekall.nontonyuk_app`. This generates `lib/firebase_options.dart` and platform config. Do not hand-write that generated file.

## 3. Install dependencies and run

```powershell
flutter pub get
dart run flutter_launcher_icons
python tools\verify_app.py
flutter analyze
flutter run
```

`tools/verify_app.py` intentionally fails while `lib/firebase_options.dart` is still the placeholder. `assets/icon/app_icon.png` is the project icon source; `dart run flutter_launcher_icons` generates the Android launcher icon.

## 4. Deploy Firestore security rules

The rules restrict access to each user's own `users/{uid}/watchlist/{showDocId}` documents and validate the 11-field schema. Link the Firebase project once, then deploy:

```powershell
firebase use --add
firebase deploy --only firestore:rules
```

Do not test watchlist writes before deploying the rules; writes will be rejected. Never commit Firebase service-account private keys, signing keys, or passwords. `firebase_options.dart` contains client configuration, not a service-account private key; follow your team's repository policy when deciding whether to commit it.

## 5. Run checks

```powershell
python tools\verify_app.py
flutter analyze
flutter test
flutter run
```

Use the test plan in `docs/testing/test-plan.md` and the acceptance checklist in `docs/planning/acceptance-checklist.md`. This archive has not been run with the Flutter SDK in the packaging environment, so build/test success is not claimed. It includes four unit-test files; these must be executed on a machine with Flutter installed.

## 6. One-command verification and release (Windows PowerShell)

After selecting a Firebase project and enabling Email/Password + Firestore, run:

```powershell
.\release.ps1 -ConfigureFirebase -DeployFirestoreRules -InstallOnDevice
```

Omit `-InstallOnDevice` when no Android phone is connected. Omit `-DeployFirestoreRules` if the rules are deployed separately. The script stops at the first failed step. It cannot create your Firebase project or authorize your personal account automatically.

## 7. Build Android APKs

After configuring Firebase and verifying the app on a physical Android device:

```powershell
flutter build apk --release --split-per-abi
```

Output is under `build/app/outputs/flutter-apk/`. Keep signing keys private; a classroom sideload build does not require publishing a private keystore in the repository.

## Source layout

- `lib/app/core/`: bindings, errors, networking, theme, utilities and reusable widgets.
- `lib/app/data/`: TVMaze and Firestore models, remote data sources, repositories and auth service.
- `lib/app/modules/`: shell, auth, Home, Detail and Watchlist screens/controllers.
- `lib/app/routes/`: GetX routes and authentication middleware.
- `docs/`: wireframes, architecture, planning and test references.
- `tools/`: completeness verifier. The application source files are already written in `lib/`. The only intentionally unconfigured file is `lib/firebase_options.dart`; it is a compile-safe placeholder that must be replaced by FlutterFire before app startup or release.

## TVMaze attribution

TV series metadata and images are sourced from [TVmaze](https://www.tvmaze.com/). The app displays an attribution link on Home and in the Watchlist/Account screen. Review TVmaze's current API terms and CC BY-SA obligations before distribution.
