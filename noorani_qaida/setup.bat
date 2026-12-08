@echo off
REM One-time setup for Windows (generates platform folders, icons, release builds).
cd /d %~dp0
where flutter >nul 2>nul || (echo Flutter SDK not found & exit /b 1)
copy /y pubspec.yaml "%TEMP%\_qaida_pubspec.yaml"
xcopy /e /i /y lib "%TEMP%\_qaida_lib"
call flutter create --project-name noorani_qaida --org et.daru.qaida --platforms=android,ios,windows .
copy /y "%TEMP%\_qaida_pubspec.yaml" pubspec.yaml
rmdir /s /q lib
xcopy /e /i /y "%TEMP%\_qaida_lib" lib
del /q test\widget_test.dart 2>nul
call flutter pub get
call dart run flutter_launcher_icons
call flutter build apk --release
call flutter build windows --release
echo APK: build\app\outputs\flutter-apk\app-release.apk
echo EXE: build\windows\x64\runner\Release\
