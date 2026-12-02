# Face LX Flutter demo

Sample app for **identixia_facesdk** **1.3.0-beta.3** (online binder). Tabs: **Overview / People / Identify / Lab / Settings**. Brand colors `#2456EE` / `#FAFAF7`.

## Run

```bash
cd face-recognition-liveness-sdk-flutter
flutter pub get
flutter run
```

Depends on the published binder (no local `New_SDKs` path):

```yaml
identixia_facesdk:
  git:
    url: https://github.com/identixia-IDV/facesdk-flutter.git
    ref: v1.3.0-beta.3
```

Natives resolve online:

- Android: `com.identixia:facesdk-bom:1.3.0` (set `gpr.user` / `gpr.key`)
- iOS: SPM `facesdk-ios` **1.3.0** (`IdentixiaFaceEngine`)

Replace the placeholder license in **Settings** (or `lib/data/demo_license.dart`).
