# Face SDK Flutter demo (Android + iOS only)

Sample for **identixia_facesdk** `v1.3.0-beta.9` from GitHub (no local binder path).

Tabs: Overview / People / Identify / Lab / Settings.

## Prerequisites

| Platform | Requirements |
| --- | --- |
| Both | Flutter **3.44+** (tested 3.47), Dart 3.12+ |
| Android | JDK 17, Android SDK, device/emulator API **24+**, `gpr.user` / `gpr.key` |
| iOS | **macOS** + Xcode 15+, CocoaPods, **physical arm64**, iOS 15+ |

### GitHub Packages (Android engine)

```properties
# ~/.gradle/gradle.properties
gpr.user=YOUR_GITHUB_USER
gpr.key=ghp_…   # PAT with read:packages
```

### License

Uses the same ids and evaluation keys as the native demos:

- Android application id: `com.identixia.facefullsdk`
- iOS bundle id: `com.identixia.facefullsdk.app`

Keys are in `lib/data/demo_license.dart` (override in **Settings** if needed).

## Install (published binder only)

```bash
cd face-recognition-liveness-sdk-flutter
flutter pub get
```

```yaml
identixia_facesdk:
  git:
    url: https://github.com/identixia-IDV/facesdk-flutter.git
    ref: v1.3.0-beta.9
```

## Run — Android

```bash
flutter devices
flutter run -d <android-device-id>
# or:
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

## Run — iOS (Mac only)

```bash
cd ios && pod install && cd ..
flutter run -d <physical-ios-device-id>
# or: open ios/Runner.xcworkspace
```

Simulator is not supported for Face SDK.

## Notes

- `android/gradle.properties` keeps `android.newDsl=false` / `android.builtInKotlin=false` for Flutter 3.47 + AGP 9.
- Android application id: `com.identixia.facefullsdk` · iOS bundle id: `com.identixia.facefullsdk.app`
