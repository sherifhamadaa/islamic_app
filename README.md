# Islami (إسلامي)

An Arabic-first Islamic app for Android, built with Flutter and Dart. Full right-to-left interface, no ads. The Quran text, Tafsir al-Muyassar, hadith and adhkar are bundled with the app.

**Status:** completed (December 2026). Android only.

Portfolio and screenshots: https://sherifhamadaa.github.io/sherif-portfolio/

## Features

**Read**
- Mushaf reader in the KFGQPC Hafs script. Pinch to zoom (font size 14 to 40), and the size is remembered.
- Tap an ayah to highlight it and open its tafsir in a bottom sheet.
- Search by surah name, ayah text or a reference such as `2:255`. Queries and text are normalised (diacritics, tatweel, and letter variants such as أ/إ/آ/ا, ى/ي, ة/ه).
- Riyad as-Salihin, the Forty Hadith of an-Nawawi and Hisn al-Muslim.

**Daily practice**
- Prayer times calculated on the device with the `adhan` package (Egyptian method, Shafi asr). Checked against the official Egyptian table for Beni Suef.
- Qibla compass using `geolocator` and `flutter_compass`.
- Hijri calendar with a month view and occasions (`hijri` package, Umm al-Qura).
- Separate morning and evening adhkar that resume where you stopped that day.
- Tasbeeh counter drawn with `CustomPainter`; the number of beads follows each dhikr's repeat count.

**Android and Firebase**
- Home-screen widget showing the next prayer with a countdown and the Hijri date. Colours, opacity and one of seven fonts are set in the app.
- Adhan scheduled with Android `AlarmManager` through a platform channel (`islami/adhan`), with a notification and sound.
- Halqa: a group khatma built on Firebase Authentication and Cloud Firestore. Only the owner can delete a halqa, and each member's juz is limited to 1 to 30 in the UI, in the repository and in `firestore.rules`.
- Light, dark or automatic theme.

**Performance**
- Tabs are built lazily, and the large JSON files (tafsir, hadith, adhkar) are decoded in an isolate.

## Tech stack

Flutter, Dart, Firebase Auth, Cloud Firestore, `adhan`, `geolocator`, `flutter_compass`, `hijri`, `audioplayers`, `share_plus`, `shared_preferences`.

## Project structure

```
lib/
├── main.dart
└── islami/
    ├── islami_app.dart
    ├── theme.dart
    ├── data/       Quran, tafsir, hadith and adhkar loading, search, Hijri helpers
    ├── halqa/      group khatma models, Firestore repository and screens
    ├── screens/    home, Mushaf, index and search, prayer, Qibla, adhkar, tasbeeh, Hijri calendar
    ├── services/   prayer times, Qibla, adhan and widget channels
    └── widgets/    tasbeeh bead counter
assets/islami/      quran.json, tafsir_muyassar.json, riyad_assalihin.json, nawawi40.json, hisn_almuslim.json
firestore.rules     security rules for Halqa
```

## Run it

Requirements: Flutter SDK with Dart `^3.13.5`, and an Android device or emulator.

The Firebase configuration files are not committed. Create your own Firebase project, then:

```bash
git clone https://github.com/sherifhamadaa/islamic_app.git
cd islamic_app
flutterfire configure        # creates lib/firebase_options.dart and android/app/google-services.json
flutter pub get
flutter run
```

Deploy `firestore.rules` to your Firebase project so the Halqa checks are enforced on the server.

## Author

Sherif Hamada, Junior Flutter Developer
[Portfolio](https://sherifhamadaa.github.io/sherif-portfolio/) · [LinkedIn](https://www.linkedin.com/in/sherif-hamada-281718390/) · [GitHub](https://github.com/sherifhamadaa)
