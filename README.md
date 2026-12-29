# Nonton Yuk

A Flutter app for finding TV series and remembering which ones you meant to watch. "Nonton yuk" is Indonesian for "let's watch". It does not stream anything.

![Home, series detail and watchlist](docs/app.png)

*These pictures show the [browser version](https://hekallskibidi.github.io/portfolio/work/nonton-yuk) in my portfolio, rebuilt from this app's code. You can use it there without installing anything.*

## What it does

- Shows a catalogue of TV series from [TVmaze](https://www.tvmaze.com/), with search, genre filter, details and episodes
- Signs you in with email and password
- Keeps a private watchlist with a status and a note, updated in real time

## Worth a look

- **A late answer cannot replace a newer one.** Search waits 400 milliseconds, cancels the request before it, and numbers each request.
- **Your list is protected in the database, not only in the app.** Another account cannot read, change or delete it. See [`firestore.rules`](firestore.rules).

## Tests

| Check | Result on 6 December 2026 |
| --- | --- |
| `flutter analyze` | No issues |
| `flutter test` | 12 of 12 passed |
| Firestore security rules in the emulator | 9 of 9 passed |
| Android release build | Built |

I ran these on my own computer. The full list is in [`docs/testing/RESULTS.md`](docs/testing/RESULTS.md).

## Built with

Flutter, Dart, GetX (MVVM), Dio, Firebase Authentication and Cloud Firestore.

## Run it

```bash
flutter pub get
flutter run
```

Setup, Firebase, the APK build and the folder structure are explained in Indonesian in [`README.id.md`](README.id.md).

## Not built yet

Offline use and a light theme. Both were planned.

---

Final project of a Flutter bootcamp. Series data and images come from TVmaze.
