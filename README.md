# Islamic App (Quran Reader)

A Flutter mobile app for reading the Holy Quran in Mushaf page layout, with Arabic search, bookmarking, and resume-where-you-left-off.

> Status: in active development. The Quran reader is the implemented feature. Other sections of the home screen (such as prayer times and the verse of the day) currently show static placeholder content.

## Features

- **Mushaf reader** — page-by-page reading using `PageView.builder`, with the Quran text and page mapping loaded from local assets.
- **Surah browsing** — navigate the Quran by surah and jump to its starting page.
- **Arabic search** — search surah names and verse text. Queries and text are normalized (diacritics, tatweel, and letter variants such as أ/إ/آ/ا, ى/ي, ة/ه) so searches match regardless of spelling variants.
- **Bookmark** — save a page and return to it later.
- **Resume reading** — the last read page, surah, and ayah are stored with `shared_preferences`.
- **Splash screen** — native splash via `flutter_native_splash`.

## Tech stack

- Flutter / Dart
- `shared_preferences` — local persistence
- `iconsax_flutter` — icons
- Local assets: `assets/data/quran-simple` (verse text), `assets/data/pages.json` (page mapping), `assets/images/`

## Project structure

```
lib/
├── main.dart
├── app.dart
├── constants/
├── core/
│   ├── search/      # search service, models, screen
│   └── theme/       # colors
└── features/
    ├── home/
    ├── quran/       # Quran list and Mushaf reader screens
    └── splash_screen/
```

## Getting started

Requirements: Flutter SDK (Dart `^3.13.5`, as set in `pubspec.yaml`).

```bash
git clone https://github.com/sherifhamadaa/islamic_app.git
cd islamic_app
flutter pub get
flutter run
```

## Roadmap

- Replace the static home screen content with real prayer times and a daily verse
- Add screenshots and a demo video to this README
- Replace the default widget test with tests for the search service

## Author

Sherif Hamada — Junior Flutter Developer
GitHub: [sherifhamadaa](https://github.com/sherifhamadaa)
