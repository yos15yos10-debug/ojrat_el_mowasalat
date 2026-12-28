import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/packs_catalog.dart';
import '../models/currency.dart';
import '../models/extra_pack.dart';

class AppState extends ChangeNotifier {
  static const _kUnlocked = 'unlocked_up_to';
  static const _kCompleted60 = 'completed_60';
  static const _kCurrency = 'currency_id';
  static const _kDark = 'dark_mode';
  static const _kSound = 'sound_enabled';
  static const _kRoundsSinceAd = 'rounds_since_ad';
  static const _kInstalledPacks = 'installed_packs';

  SharedPreferences? _prefs;

  int unlockedUpTo = 1;
  bool completed60 = false;
  bool justUnlockedInfinity = false;
  String currencyId = 'egp';
  bool darkMode = false;
  bool soundEnabled = true;
  bool simulateOnline = false;
  int roundsSinceAd = 0;
  int activeZoneId = 1;
  List<ExtraPack> packs = List.of(PacksCatalog.defaults);

  ArabCurrency get currency => ArabCurrency.byId(currencyId);

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    unlockedUpTo = _prefs?.getInt(_kUnlocked) ?? 1;
    completed60 = _prefs?.getBool(_kCompleted60) ?? false;
    currencyId = _prefs?.getString(_kCurrency) ?? 'egp';
    darkMode = _prefs?.getBool(_kDark) ?? false;
    soundEnabled = _prefs?.getBool(_kSound) ?? true;
    roundsSinceAd = _prefs?.getInt(_kRoundsSinceAd) ?? 0;
    final installedIds = _prefs?.getStringList(_kInstalledPacks) ?? [];
    packs = PacksCatalog.defaults
        .map((p) => p.copyWith(installed: installedIds.contains(p.id)))
        .toList();
    notifyListeners();
  }

  Future<void> setCurrency(String id) async {
    currencyId = id;
    await _prefs?.setString(_kCurrency, id);
    notifyListeners();
  }

  Future<void> toggleDarkMode([bool? value]) async {
    darkMode = value ?? !darkMode;
    await _prefs?.setBool(_kDark, darkMode);
    notifyListeners();
  }

  Future<void> toggleSound([bool? value]) async {
    soundEnabled = value ?? !soundEnabled;
    await _prefs?.setBool(_kSound, soundEnabled);
    notifyListeners();
  }

  void setSimulateOnline(bool value) {
    simulateOnline = value;
    notifyListeners();
  }

  void setActiveZone(int zoneId) {
    activeZoneId = zoneId;
    notifyListeners();
  }

  /// Records a completed round and returns true if an interstitial should trigger.
  Future<bool> recordRoundFinished({
    required int stageNumber,
    required bool isPerfect,
    required bool isEndless,
  }) async {
    roundsSinceAd++;
    await _prefs?.setInt(_kRoundsSinceAd, roundsSinceAd);

    if (isPerfect && !isEndless) {
      if (stageNumber == unlockedUpTo) {
        if (unlockedUpTo < 60) {
          unlockedUpTo++;
          await _prefs?.setInt(_kUnlocked, unlockedUpTo);
        } else if (!completed60) {
          completed60 = true;
          justUnlockedInfinity = true;
          await _prefs?.setBool(_kCompleted60, true);
        }
      }
    }
    notifyListeners();
    return roundsSinceAd >= 3;
  }

  Future<void> resetAdCounter() async {
    roundsSinceAd = 0;
    await _prefs?.setInt(_kRoundsSinceAd, 0);
    notifyListeners();
  }

  void consumeInfinityFlag() {
    justUnlockedInfinity = false;
  }

  Future<void> triggerStage60Preview() async {
    unlockedUpTo = 60;
    completed60 = true;
    justUnlockedInfinity = true;
    await _prefs?.setInt(_kUnlocked, 60);
    await _prefs?.setBool(_kCompleted60, true);
    notifyListeners();
  }

  Future<void> resetProgress() async {
    unlockedUpTo = 1;
    completed60 = false;
    justUnlockedInfinity = false;
    activeZoneId = 1;
    roundsSinceAd = 0;
    await _prefs?.setInt(_kUnlocked, 1);
    await _prefs?.setBool(_kCompleted60, false);
    await _prefs?.setInt(_kRoundsSinceAd, 0);
    notifyListeners();
  }

  Future<bool> downloadPack(String id) async {
    if (!simulateOnline) return false;
    packs = packs
        .map((p) => p.id == id ? p.copyWith(downloading: true) : p)
        .toList();
    notifyListeners();

    // Simulated lightweight JSON fetch & local cache save.
    // Replace with `http.get(Uri.parse(pack.downloadUrl))` + local file write in production.
    await Future<void>.delayed(const Duration(milliseconds: 900));

    packs = packs
        .map((p) => p.id == id ? p.copyWith(downloading: false, installed: true) : p)
        .toList();
    final installedIds =
        packs.where((p) => p.installed).map((p) => p.id).toList();
    await _prefs?.setStringList(_kInstalledPacks, installedIds);
    notifyListeners();
    return true;
  }
}
