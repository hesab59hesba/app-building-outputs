# Newsy · نيوزي

A bilingual (Arabic/English) news app built with Flutter and Material 3. It
streams live headlines from the free, key-less GDELT DOC API over https, with
section chips (Top, World, Business, Tech, Sports, Science, Health), debounced
search, pull-to-refresh, loading/empty/error states, one-tap Arabic/English
switching (full RTL), and light/dark/system themes. The Newsy globe mark in
`lib/ui/logo.dart` doubles as the launcher-icon design. Run it with:
`flutter create . --platforms=android,ios`, then `flutter pub get`,
`flutter test`, and `flutter run`.
