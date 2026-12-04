import 'package:flutter_test/flutter_test.dart';

import 'package:face_recognition_liveness_sdk_flutter/app/theme.dart';

void main() {
  test('Face SDK theme builds a light ThemeData', () {
    final theme = FaceSdkTheme.light();
    expect(theme.useMaterial3, isTrue);
  });
}
