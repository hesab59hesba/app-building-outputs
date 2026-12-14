# Bound b200_056

A simple Material 3 notes app. It keeps an in-memory list of notes and lets you
add new notes (title plus optional body), view one by tapping it, and delete
notes by swiping or tapping the close icon.

Notes are held in memory via a `ChangeNotifier`, so they reset when the app
restarts. Light and dark themes follow the system setting.

## Run

```
flutter pub get
flutter run
```

Run the smoke test with `flutter test`.
