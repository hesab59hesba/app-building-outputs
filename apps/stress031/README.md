# Stress stress031

A minimal Flutter notes app (Material 3): the home screen lists saved notes with
tap-to-delete, and a floating "+" button opens the Add note screen with title
and body fields. Notes live in memory inside a `ChangeNotifier` store, so they
reset when the app closes; nothing is persisted or sent over the network.

## Run

```sh
flutter pub get
flutter run
```
