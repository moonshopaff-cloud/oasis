# Mobile Build (Android/iOS)

Flutter 3.24.5 recommended.

## Android (APK)

```
cd frontend_flutter
flutter pub get
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

## iOS (IPA / App)

```
cd frontend_flutter
flutter pub get
flutter build ios --release --no-codesign
# Output: build/ios/iphoneos/Runner.app (archive/sign with Xcode)
```

## Launcher Icons and Splash
- Configure in pubspec.yaml under `flutter_icons` and `flutter_native_splash`
- Generate locally:
```
flutter pub run flutter_launcher_icons
flutter pub run flutter_native_splash:create
```

## Tips
- Run `flutter clean` if builds fail after dependency updates
- Use `--dart-define` values for API endpoints in builds
