# Brewly Flutter starter

This starter contains the base dark-theme brew-library screen, a Riverpod app root, and the dependencies for routing and offline-first data.

## 1. Install the tooling

On Windows, install the Flutter SDK and Android Studio with the Android SDK, Platform Tools, and an emulator image. Then run:

```powershell
flutter doctor
```

Resolve every Android item reported by the command before continuing.

## 2. Generate the native project hosts

Create a fresh Flutter project, then replace its `pubspec.yaml`, `lib/`, and `test/` folders with the ones in this starter directory:

```powershell
flutter create --org com.yourname brewly
cd brewly
```

```powershell
flutter pub get
flutter test
flutter run
```

## 3. Test on an Android phone from Windows

1. Turn on Developer options on the phone and enable USB debugging.
2. Connect it by a data-capable USB cable and accept its RSA debugging prompt.
3. Run `flutter devices` to confirm it appears.
4. Run `flutter run` from the project folder. Press `r` for hot reload.

Android 11+ can also use Wireless debugging once paired in Android Studio.

## iPhone note

You can edit the shared Flutter/Dart code on Windows, but building and deploying an iOS app requires macOS with Xcode. On that Mac, connect the iPhone, trust the computer, enable Developer Mode, sign with an Apple ID, then run `flutter run`.

## Included packages

- `flutter_riverpod`: app and feature state.
- `go_router`: declarative navigation when the second screen lands.
- `drift` + `sqlite3_flutter_libs`: offline brew, bean, and tasting-note storage.
- `path_provider`: reliable database location.
- `intl`: dates, times, and units.
- `uuid`: IDs that can later sync cleanly with a cloud backend.

Add cloud auth/sync only after the offline brew loop works. Supabase is a good phase-two fit.
