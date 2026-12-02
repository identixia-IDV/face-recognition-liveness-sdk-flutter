# Face SDK Flutter demo (Android + iOS only)

Sample app for **identixia_facesdk** **1.3.0-beta.4**. Tabs: **Overview / People / Identify / Lab / Settings**.

This project targets **mobile only** — `android/` and `ios/`. There is no web, Windows, macOS, or Linux host.

## Prerequisites

| Platform | Requirements |
| --- | --- |
| Both | Flutter 3.22+, a physical device preferred (Face SDK is on-device) |
| Android | JDK 17, Android SDK, `minSdk 24+`. GitHub Packages creds for the engine |
| iOS | macOS + Xcode 15+, **physical arm64** iPhone/iPad, iOS 15+ |

### GitHub Packages (Android)

In `~/.gradle/gradle.properties` (or user `gradle.properties`):

```properties
gpr.user=YOUR_GITHUB_USER
gpr.key=ghp_…   # PAT with read:packages
```

### License

Replace the placeholder in **Settings** or `lib/data/demo_license.dart` with a key issued for this app’s bundle / application id. Email the machine code from Settings to [contact@identixia.com](mailto:contact@identixia.com).

## Install binder

```yaml
identixia_facesdk:
  git:
    url: https://github.com/identixia-IDV/facesdk-flutter.git
    ref: v1.3.0-beta.4
```

Natives resolve online:

- Android: `com.identixia:facesdk-bom:1.3.0` + `facesdk-engine`
- iOS: SPM `facesdk-ios` **1.3.0** (`IdentixiaFaceEngine`) via the plugin

## Run — Android

```bash
cd face-recognition-liveness-sdk-flutter
flutter pub get
flutter devices          # pick an Android device / emulator (API 24+)
flutter run -d android
# or:
flutter run -d <deviceId>
```

Build an APK:

```bash
flutter build apk --debug
```

## Run — iOS

On a Mac with Xcode:

```bash
cd face-recognition-liveness-sdk-flutter
flutter pub get
cd ios && pod install && cd ..
flutter devices          # must show a physical iOS device for Face SDK
flutter run -d ios
# or open the workspace:
open ios/Runner.xcworkspace
```

Then select your **arm64** device and Run. Simulator is not supported for the Face SDK engine.

## Notes

- Camera and photo-library usage strings / permissions are already set for `image_picker`.
- Brand colors: `#2456EE` / `#FAFAF7`.
