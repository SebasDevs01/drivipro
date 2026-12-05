import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/analyzed_trip.dart';
import '../models/trip_rule.dart';
import '../services/firebase_sync_service.dart';
import '../services/native_bridge_service.dart';

final nativeBridgeProvider = Provider<NativeBridgeService>(
  (ref) => NativeBridgeService(),
);

final firebaseSyncProvider = Provider<FirebaseSyncService>(
  (ref) => FirebaseSyncService(),
);

/// Índice de la pestaña activa en FloatingNavBar (0: Inicio, 1: Mapa, 2: Estadísticas, 3: Premios).
final navIndexProvider = StateProvider<int>((ref) => 0);

/// Estado de apertura del menú flotante "+" (Más).
final moreMenuOpenProvider = StateProvider<bool>((ref) => false);

/// Controla la decoración navideña temporal (nieve, guirnaldas y gorro en cohete).
class FestiveThemeNotifier extends StateNotifier<bool> {
  static const _prefsKey = 'drivipro_festive_theme_v1';

  FestiveThemeNotifier() : super(true) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getBool(_prefsKey);
    if (stored != null) {
      state = stored;
    }
  }

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsKey, enabled);
  }

  Future<void> toggle() => setEnabled(!state);
}

final festiveThemeProvider =
    StateNotifierProvider<FestiveThemeNotifier, bool>((ref) {
  return FestiveThemeNotifier();
});

/// Plataformas seleccionadas visualmente en Inicio (inDrive, DiDi, Uber, Yango).
class SelectedPlatformsNotifier extends StateNotifier<Set<String>> {
  static const _prefsKey = 'drivipro_selected_platforms_v1';

  SelectedPlatformsNotifier() : super(const {}) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_prefsKey);
    if (saved != null) {
      state = saved.toSet();
    }
  }

  Future<void> togglePlatform(String id) async {
    final next = Set<String>.from(state);
    if (!next.add(id)) {
      next.remove(id);
    }
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKey, next.toList());
  }
}

final selectedPlatformsProvider =
    StateNotifierProvider<SelectedPlatformsNotifier, Set<String>>((ref) {
  return SelectedPlatformsNotifier();
});

/// Estado de permisos nativos de Android en tiempo real.
class PermissionsNotifier extends StateNotifier<NativePermissionsStatus> {
  final NativeBridgeService _bridge;

  PermissionsNotifier(this._bridge) : super(const NativePermissionsStatus()) {
    refresh();
  }

  Future<void> refresh() async {
    state = await _bridge.checkPermissions();
  }
}

final permissionsProvider =
    StateNotifierProvider<PermissionsNotifier, NativePermissionsStatus>(
  (ref) => PermissionsNotifier(ref.watch(nativeBridgeProvider)),
);

/// Reglas de rentabilidad del conductor persistidas y sincronizadas con Kotlin.
class TripRulesNotifier extends StateNotifier<TripRule> {
  static const _prefsKey = 'drivipro_trip_rules_v1';
  final NativeBridgeService _bridge;
  final FirebaseSyncService _firebase;

  TripRulesNotifier(this._bridge, this._firebase) : super(const TripRule()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        state = TripRule.fromMap(decoded);
      } catch (_) {}
    }
    await _bridge.syncRules(state);
  }

  Future<void> updateRules(TripRule updated) async {
    state = updated;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(updated.toMap()));
    await _bridge.syncRules(updated);
    await _firebase.syncUserRules(updated);
  }

  Future<void> toggleCopilot(bool enabled) async {
    await updateRules(state.copyWith(copilotEnabled: enabled));
  }
}

final tripRulesProvider =
    StateNotifierProvider<TripRulesNotifier, TripRule>((ref) {
  return TripRulesNotifier(
    ref.watch(nativeBridgeProvider),
    ref.watch(firebaseSyncProvider),
  );
});

/// Historial de viajes analizados en tiempo real y almacenados localmente.
class TripHistoryNotifier extends StateNotifier<List<AnalyzedTrip>> {
  static const _prefsKey = 'drivipro_trip_history_v1';
  final NativeBridgeService _bridge;
  final FirebaseSyncService _firebase;
  StreamSubscription<AnalyzedTrip>? _subscription;

  TripHistoryNotifier(this._bridge, this._firebase) : super(const []) {
    _load();
    _listenNativeTrips();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_prefsKey) ?? const [];
    final loaded = rawList
        .map((item) {
          try {
            return AnalyzedTrip.fromMap(
              jsonDecode(item) as Map<String, dynamic>,
            );
          } catch (_) {
            return null;
          }
        })
        .whereType<AnalyzedTrip>()
        .where((trip) => !NativeBridgeService.isDemoSource(trip.appSource))
        .toList();
    state = loaded;
  }

  void _listenNativeTrips() {
    _subscription = _bridge.analyzedTripsStream.listen(
      (trip) => addTrip(trip),
      onError: (_) {},
    );
  }

  Future<void> addTrip(AnalyzedTrip trip) async {
    if (NativeBridgeService.isDemoSource(trip.appSource)) return;
    final updated = [trip, ...state].take(100).toList();
    state = updated;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _prefsKey,
      updated.map((t) => jsonEncode(t.toMap())).toList(),
    );
    await _firebase.logAnalyzedTrip(trip);
  }

  Future<void> clearHistory() async {
    state = const [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final tripHistoryProvider =
    StateNotifierProvider<TripHistoryNotifier, List<AnalyzedTrip>>((ref) {
  return TripHistoryNotifier(
    ref.watch(nativeBridgeProvider),
    ref.watch(firebaseSyncProvider),
  );
});
