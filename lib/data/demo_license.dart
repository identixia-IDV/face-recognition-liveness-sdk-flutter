import 'dart:io' show Platform;

/// Same evaluation keys as the native Android / iOS New_APPs demos.
///
/// Android application id: `com.identixia.facefullsdk`
/// iOS bundle id: `com.identixia.facefullsdk.app`
const kDemoLicenseAndroid =
    'pyyR2AEC1ukKXHPvFEJc7n3XQTxu7i15UMa0Gg65MyMORIwAAAAxVI/cg+5mpfT3l2VNs2wtpMKEmIu+'
    '+Rly0Bym00AyS2NZCQnPaRLaCpgOy1ziXXohzz3JsNBJIXSl4kpdOiOo9v/Uxby6dr5WIeH9rVNBLnwo'
    'UPpT0Xms40X1PvqGC5SUdrGE74IbBdL/z+ZXfE4SZBLjcwD0IxRhYn0inmQTyg3PhN+D5vXgeIZ78GcA'
    'MGUCMBP9GZMSPInn9VidjWcnHcadmzJFoBaDExwLZzgRTbFShIN0Tz+IaI9tDhcLRzVDVgIxAKHjXdR2'
    'cVMPvq/loBKsXP/IrzS2PhaT7S4R7hCIDhcencff0Cj/fWUsgp7pbg2Tjg==';

const kDemoLicenseIos =
    'pyyR2AEC8FEeNzFBB98WBhqRqvWToDd3HHD2PoSetIJm1GIAAAAI7o/3Ewucd4XKy67lRTA91mRVI3cp'
    'ix4BUUq/YrYoZQ22YiGAsS0yKHzb4MECyreKYYMoXILO5rIUuLgZUMbXEgXcz1JJVhZGr7QCwx6xYPQ9'
    'anomyEWBa+rDmm/uUYdblGYAMGQCMHGW+tFv3f7YoOvCwjJTClDImYQeH7g2RGe8JSl3mn7ZctySxoQL'
    '6l8wRwI0kQZ5MgIwclpcMP4qe6VeDr/3AiGiSgb9Jn0X9kXf+S52H7if5cR5zHnN0cQ7P98JOgIFBZhe';

const _kPlaceholder = 'PASTE_YOUR_IDENTIXIA_FACE_SDK_LICENSE_HERE';

String get kDemoLicensePlaceholder =>
    Platform.isIOS ? kDemoLicenseIos : kDemoLicenseAndroid;

/// Prefer a stored custom key, but never keep a placeholder or the other
/// platform's demo key (those leave the engine unlicensed and UI actions dead).
String resolveBootstrapLicense(String saved) {
  final s = saved.trim();
  final demo = kDemoLicensePlaceholder;
  if (s.isEmpty || s == _kPlaceholder) return demo;
  if (s == kDemoLicenseAndroid || s == kDemoLicenseIos) return demo;
  return s;
}
