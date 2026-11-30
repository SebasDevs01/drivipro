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

/// Índice de la pestaña activa en FloatingNavBar (0: Inicio, 1: Filtros, 2: Historial, 3: Ajustes).
final navIndexProvider = StateProvider<int>((ref) => 0);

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
