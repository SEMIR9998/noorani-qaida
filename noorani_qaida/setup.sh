#!/usr/bin/env bash
# One-time setup: generates the android/ ios/ windows/ platform folders,
# keeps this project's own lib/ + pubspec.yaml, builds icons and the release APK.
set -e
cd "$(dirname "$0")"
command -v flutter >/dev/null || { echo "Flutter SDK not found. Install from https://docs.flutter.dev/get-started/install"; exit 1; }

cp pubspec.yaml /tmp/_qaida_pubspec.yaml
cp -r lib /tmp/_qaida_lib
flutter create --project-name noorani_qaida --org et.daru.qaida --platforms=android,ios,windows .
cp /tmp/_qaida_pubspec.yaml pubspec.yaml
rm -rf lib && cp -r /tmp/_qaida_lib lib
rm -f test/widget_test.dart

# App name shown under the icon (Android)
sed -i 's/android:label="[^"]*"/android:label="ቃይዳ ኖራኒያ"/' android/app/src/main/AndroidManifest.xml || true

flutter pub get
dart run flutter_launcher_icons
flutter analyze || true
flutter test || true
flutter build apk --release
echo "APK: build/app/outputs/flutter-apk/app-release.apk"
