import 'package:flutter/widgets.dart';
import 'package:identixia_facesdk/identixia_facesdk.dart';

import 'demo_license.dart';
import 'people_store.dart';
import 'settings_store.dart';

/// Normalised engine lifecycle state derived from the SDK status string.
enum EngineStatus { notInitialized, initializing, ready, error, closed }

extension EngineStatusInfo on EngineStatus {
  String get label => switch (this) {
        EngineStatus.notInitialized => 'Not initialized',
        EngineStatus.initializing => 'Starting the engine…',
        EngineStatus.ready => 'Engine ready',
        EngineStatus.error => 'Engine error',
        EngineStatus.closed => 'Engine closed',
      };

  bool get isReady => this == EngineStatus.ready;
  bool get isStarting => this == EngineStatus.initializing;

  static EngineStatus parse(String raw) {
    switch (raw.toUpperCase()) {
      case 'READY':
        return EngineStatus.ready;
      case 'INITIALIZING':
      case 'STARTING':
        return EngineStatus.initializing;
      case 'ERROR':
      case 'FAILED':
        return EngineStatus.error;
      case 'CLOSED':
        return EngineStatus.closed;
      default:
        return EngineStatus.notInitialized;
    }
  }
}

/// App-wide state: engine health, license, capabilities, version, the tunable
/// settings and the enrolled roster. Screens listen through [AppScope].
class AppState extends ChangeNotifier {
  AppState();

  final _peopleStore = PeopleStore();
  final _settingsStore = SettingsStore();

  EngineStatus status = EngineStatus.notInitialized;
  String lastError = '';
  LicenseInfo? license;
  SdkCapabilities? capabilities;
  SdkVersionInfo? version;
  String machineCode = '';

  AppSettings settings = const AppSettings();
  List<PersonRecord> people = const [];

  bool _loaded = false;
  bool get loaded => _loaded;

  int get enrolledCount => people.length;

  /// Load settings, start the engine with the saved license, then refresh.
  Future<void> bootstrap({required String fallbackLicense}) async {
    settings = await _settingsStore.load();
    people = await _peopleStore.load();
    final preferred = resolveBootstrapLicense(settings.licenseKey);
    if (preferred != settings.licenseKey) {
      settings = settings.copyWith(licenseKey: preferred);
      await _settingsStore.save(settings);
    }
    _loaded = true;
    notifyListeners();
    await _startEngine(preferred);
    final ok = status.isReady && (license?.licensed ?? false);
    // Stale custom / wrong-platform keys leave every SDK tap dead — fall back to demo key.
    if (!ok && preferred != fallbackLicense) {
      settings = settings.copyWith(licenseKey: fallbackLicense);
      await _settingsStore.save(settings);
      try {
        await IdentixiaFaceSdk.close();
      } catch (_) {}
      await _startEngine(fallbackLicense);
    }
  }

  Future<void> _startEngine(String key) async {
    status = EngineStatus.initializing;
    notifyListeners();
    try {
      await IdentixiaFaceSdk.initialize(licenseKey: key);
    } catch (_) {}
    await refreshEngine();
  }

  Future<void> refreshEngine() async {
    try {
      final s = await IdentixiaFaceSdk.getStatus();
      status = EngineStatusInfo.parse(s.status);
      lastError = s.lastError;
    } catch (e) {
      status = EngineStatus.error;
      lastError = '$e';
    }
    try {
      license = await IdentixiaFaceSdk.getLicense();
    } catch (_) {}
    try {
      capabilities = await IdentixiaFaceSdk.getCapabilities();
    } catch (_) {}
    try {
      version = await IdentixiaFaceSdk.getVersionInfo();
    } catch (_) {}
    try {
      machineCode = await IdentixiaFaceSdk.getMachineCode();
    } catch (_) {}
    notifyListeners();
  }

  Future<void> applyLicense(String key) async {
    settings = settings.copyWith(licenseKey: key);
    await _settingsStore.save(settings);
    try {
      await IdentixiaFaceSdk.close();
    } catch (_) {}
    await _startEngine(key);
  }

  Future<void> setMatchThreshold(double v) async {
    settings = settings.copyWith(matchThreshold: v);
    await _settingsStore.save(settings);
    notifyListeners();
  }

  Future<void> setLivenessThreshold(double v) async {
    settings = settings.copyWith(livenessThreshold: v);
    await _settingsStore.save(settings);
    notifyListeners();
  }

  // ---- Roster -----------------------------------------------------------

  Future<void> addPerson(PersonRecord person) async {
    people = [person, ...people];
    await _peopleStore.save(people);
    notifyListeners();
  }

  Future<void> removePerson(String id) async {
    people = people.where((p) => p.id != id).toList();
    await _peopleStore.save(people);
    notifyListeners();
  }

  Future<void> renamePerson(String id, String name) async {
    people = people.map((p) => p.id == id ? p.copyWith(name: name) : p).toList();
    await _peopleStore.save(people);
    notifyListeners();
  }

  PersonRecord? personById(String id) {
    for (final p in people) {
      if (p.id == id) return p;
    }
    return null;
  }
}

/// Inherited access to the shared [AppState].
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.notifier!;
  }

  /// Read without subscribing to rebuilds.
  static AppState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.notifier!;
  }
}
