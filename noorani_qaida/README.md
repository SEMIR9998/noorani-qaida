# ቃይዳ ኖራኒያ – የቁርአን ማስተማሪያ (Noorani Qaida)

Fully offline Flutter app (Android · iOS · Windows). Local SQLite only: no account, no server.

## Status — please read
This source was written without a Flutter SDK or internet in the authoring environment, so it has **not been compiled or run yet**.
Expect to fix a few small compile errors on first build (run `flutter analyze`). No APK / iOS / Windows build is included.

## Build
1. Install Flutter (stable) — https://docs.flutter.dev/get-started/install
2. In this folder run `./setup.sh` (macOS/Linux) or `setup.bat` (Windows). It generates `android/ ios/ windows/`,
   creates icons from your logo, runs analyze + tests, and builds the release APK
   → `build/app/outputs/flutter-apk/app-release.apk`
3. Manual alternative: `flutter create --platforms=android,ios,windows .` (keep this `lib/` and `pubspec.yaml`),
   `flutter pub get`, `dart run flutter_launcher_icons`, then:
   - Android: `flutter build apk --release`
   - Windows (on Windows): `flutter build windows --release`
   - iOS (on a Mac): `cd ios && pod install`, open `ios/Runner.xcworkspace` in Xcode, set your signing team, Archive.

## Content
- `assets/data/lessons.json` – the 17 lessons (16 + final review), seeded into SQLite on first launch.
- `assets/pages/` – the lesson pages of the Markaz Al-Furqan PDF rendered as images (shown in each lesson).
  **The book's copyright page forbids copying/publishing without the publisher's permission.** Use the images for
  personal testing; before publishing the app to a store get written permission from Furqan Group, or delete
  `assets/pages/*` (the app still works; the page viewer just shows a placeholder) and import your own material.
- Edit a lesson in-app (pencil icon) or import lessons from Settings → paste JSON (same format as `lessons.json`).
- Arabic font: system Naskh fonts are used. For identical rendering everywhere add Amiri TTFs to `assets/fonts/`
  and uncomment the `fonts:` block in `pubspec.yaml`.
- Audio is not included; the lesson model can get an `audio` field later.

## Structure
`lib/` core (theme, strings, Arabic data) · models · services (SQLite, quiz generator) · state (AppState) · widgets · screens.
Tables: lessons, progress, quiz_results, settings, reading.

## Build the APK online (no Flutter on your computer)
1. Create a free GitHub account and a new repository; upload all files of this folder (including the hidden `.github` folder).
2. Open the repository's **Actions** tab → **Build APK** → **Run workflow**.
3. When it finishes, download `noorani-qaida-apk` from the run page; unzip it to get `app-release.apk`.
If the build fails, send the error log and the code can be fixed.
