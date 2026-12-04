import 'package:shared_preferences/shared_preferences.dart';

/// User-tunable thresholds and the active license key, persisted locally.
class AppSettings {
  const AppSettings({
    this.matchThreshold = 0.80,
    this.livenessThreshold = 0.50,
    this.licenseKey = '',
  });

  final double matchThreshold;
  final double livenessThreshold;
  final String licenseKey;

  AppSettings copyWith({
    double? matchThreshold,
    double? livenessThreshold,
    String? licenseKey,
  }) =>
      AppSettings(
        matchThreshold: matchThreshold ?? this.matchThreshold,
        livenessThreshold: livenessThreshold ?? this.livenessThreshold,
        licenseKey: licenseKey ?? this.licenseKey,
      );
}

class SettingsStore {
  static const _match = 'facesdk_match_threshold';
  static const _live = 'facesdk_liveness_threshold';
  static const _license = 'facesdk_license';

  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      matchThreshold: prefs.getDouble(_match) ?? 0.80,
      livenessThreshold: prefs.getDouble(_live) ?? 0.50,
      licenseKey: prefs.getString(_license) ?? '',
    );
  }

  Future<void> save(AppSettings s) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_match, s.matchThreshold);
    await prefs.setDouble(_live, s.livenessThreshold);
    await prefs.setString(_license, s.licenseKey);
  }
}
