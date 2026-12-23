# Daily Expenses

A focused, offline daily expense tracker with an Arabic right-to-left interface.
It ships with a monthly budget pace bar, quick expense entry with categories,
a searchable and filterable history grouped by day (swipe to delete with undo),
and monthly insights with category breakdowns, comparisons, and a 7-day chart.

All state lives in memory for the session, so the app needs no network or
permissions. Light and dark themes follow the system, motion respects the
reduced-motion setting, and touch targets stay thumb friendly.

Run it with `flutter pub get` then `flutter run`; test with `flutter test`.
Launcher icons are generated with `dart run tool/icon_gen.dart "Daily Expenses" signature`.
