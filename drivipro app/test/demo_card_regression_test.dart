import 'dart:convert';

import 'package:drivipro_app/models/analyzed_trip.dart';
import 'package:drivipro_app/providers/drivipro_providers.dart';
import 'package:drivipro_app/services/firebase_sync_service.dart';
import 'package:drivipro_app/services/native_bridge_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SpyFirebaseSyncService extends FirebaseSyncService {
  final List<AnalyzedTrip> loggedTrips = [];

  @override
  Future<void> logAnalyzedTrip(AnalyzedTrip trip) async {
    loggedTrips.add(trip);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const engineChannel = MethodChannel('com.drivipro.app/engine');
  const tripsStreamName = 'com.drivipro.app/trips_stream';
  const tripsStreamMethod = MethodChannel(tripsStreamName);
  const codec = StandardMethodCodec();

  Future<void> emitNativeTripEvent(Map<String, dynamic> tripMap) async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    await messenger.handlePlatformMessage(
      tripsStreamName,
      codec.encodeSuccessEnvelope(tripMap),
      (_) {},
    );
  }

  Map<String, dynamic> buildTripPayload({
    required String id,
    required String appSource,
    required double fare,
    String verdict = 'ACCEPT',
  }) {
    return {
      'id': id,
      'appSource': appSource,
      'fare': fare,
      'pickupKm': 1.2,
      'tripKm': 5.0,
      'totalKm': 6.2,
      'totalMinutes': 14.0,
      'pricePerKm': fare / 6.2,
      'pricePerMin': fare / 14.0,
      'verdict': verdict,
      'timestampMs': DateTime(2026, 12, 4, 18, 0).millisecondsSinceEpoch,
    };
  }

  tearDown(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(engineChannel, null);
    messenger.setMockMethodCallHandler(tripsStreamMethod, null);
  });

  test('isDemoSource reconoce (Demo) sin importar mayúsculas o minúsculas', () {
    expect(NativeBridgeService.isDemoSource('Uber Driver (Demo)'), isTrue);
    expect(NativeBridgeService.isDemoSource('uber driver (demo)'), isTrue);
    expect(NativeBridgeService.isDemoSource('UBER DRIVER (DEMO)'), isTrue);
    expect(NativeBridgeService.isDemoSource('Uber Driver (dEmO)'), isTrue);

    expect(NativeBridgeService.isDemoSource('Uber Driver'), isFalse);
    expect(NativeBridgeService.isDemoSource('inDrive'), isFalse);
    expect(NativeBridgeService.isDemoSource('DiDi'), isFalse);
    expect(NativeBridgeService.isDemoSource('Yango'), isFalse);
  });

  test(
    'colisión: si llega una oferta real de Uber con misma tarifa antes del eco de showTestOverlay, la oferta real se conserva y el eco demo se descarta',
    () async {
      SharedPreferences.setMockInitialValues({});
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final spyFirebase = _SpyFirebaseSyncService();

      messenger.setMockMethodCallHandler(tripsStreamMethod, (call) async {
        if (call.method == 'listen' || call.method == 'cancel') {
          return null;
        }
        return null;
      });

      String? sentDemoSource;
      double? sentDemoFare;
      messenger.setMockMethodCallHandler(engineChannel, (call) async {
        if (call.method == 'showTestOverlay') {
          final args = Map<String, dynamic>.from(call.arguments as Map);
          sentDemoSource = args['appSource'] as String;
          sentDemoFare = (args['fare'] as num).toDouble();

          // Simula que llega primero la oferta REAL de Uber con idéntico fare (18500)
          // mientras el eco demo aún no se emite o llega después.
          await emitNativeTripEvent(
            buildTripPayload(
              id: 'real-uber-collision',
              appSource: 'Uber Driver',
              fare: 18500,
            ),
          );

          // Luego llega el eco del overlay demo con el appSource etiquetado por showTestOverlay.
          await emitNativeTripEvent(
            buildTripPayload(
              id: 'demo-echo-after-real',
              appSource: sentDemoSource!,
              fare: sentDemoFare!,
            ),
          );
          return true;
        }
        return null;
      });

      final container = ProviderContainer(
        overrides: [
          firebaseSyncProvider.overrideWithValue(spyFirebase),
        ],
      );
      addTearDown(container.dispose);

      container.read(tripHistoryProvider);
      await Future<void>.delayed(Duration.zero);

      // Incluso si el llamador pasa 'Uber Driver' sin "(Demo)", showTestOverlay lo etiqueta
      await container
          .read(nativeBridgeProvider)
          .showTestOverlay(appSource: 'Uber Driver', fare: 18500);
      await Future<void>.delayed(Duration.zero);

      expect(sentDemoSource, 'Uber Driver (Demo)');

      final history = container.read(tripHistoryProvider);
      expect(history.length, 1);
      expect(history.single.id, 'real-uber-collision');
      expect(history.single.appSource, 'Uber Driver');
      expect(history.single.fare, 18500);

      expect(spyFirebase.loggedTrips.length, 1);
      expect(spyFirebase.loggedTrips.single.id, 'real-uber-collision');

      final prefs = await SharedPreferences.getInstance();
      final savedJson = prefs.getStringList('drivipro_trip_history_v1');
      expect(savedJson, isNotNull);
      expect(savedJson!.length, 1);
      final savedMap = jsonDecode(savedJson.single) as Map<String, dynamic>;
      expect(savedMap['id'], 'real-uber-collision');
    },
  );

  test(
    'showTestOverlay no contamina historial, métricas, SharedPreferences ni Firebase, pero una oferta real sí ingresa',
    () async {
      SharedPreferences.setMockInitialValues({});
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final spyFirebase = _SpyFirebaseSyncService();

      messenger.setMockMethodCallHandler(tripsStreamMethod, (call) async {
        if (call.method == 'listen' || call.method == 'cancel') {
          return null;
        }
        return null;
      });

      messenger.setMockMethodCallHandler(engineChannel, (call) async {
        switch (call.method) {
          case 'checkPermissions':
            return {'overlayGranted': true, 'accessibilityGranted': true};
          case 'updateRules':
            return true;
          case 'showTestOverlay':
            final args = Map<String, dynamic>.from(call.arguments as Map);
            await emitNativeTripEvent(
              buildTripPayload(
                id: 'demo-overlay-1',
                appSource: args['appSource'] as String,
                fare: (args['fare'] as num).toDouble(),
              ),
            );
            return true;
          default:
            return null;
        }
      });

      final container = ProviderContainer(
        overrides: [
          firebaseSyncProvider.overrideWithValue(spyFirebase),
        ],
      );
      addTearDown(container.dispose);

      // Inicializar el notifier y esperar a que termine _load()
      container.read(tripHistoryProvider);
      await Future<void>.delayed(Duration.zero);

      // 1. Ejecutar prueba de tarjeta flotante (emite por EventChannel desde Kotlin simulado)
      await container.read(nativeBridgeProvider).showTestOverlay();
      await Future<void>.delayed(Duration.zero);

      // 2. Intentar también agregar directamente un registro marcado como Demo
      await container.read(tripHistoryProvider.notifier).addTrip(
            AnalyzedTrip(
              id: 'demo-direct',
              appSource: 'Uber Driver (Demo)',
              fare: 18500,
              pickupKm: 1.2,
              tripKm: 5.0,
              totalKm: 6.2,
              totalMinutes: 14,
              pricePerKm: 18500 / 6.2,
              pricePerMin: 18500 / 14,
              verdict: TripVerdict.accept,
              analyzedAt: DateTime(2026, 12, 4, 18, 5),
            ),
          );
      await Future<void>.delayed(Duration.zero);

      // Verificaciones de no contaminación
      final tripsAfterDemo = container.read(tripHistoryProvider);
      expect(tripsAfterDemo, isEmpty);
      expect(spyFirebase.loggedTrips, isEmpty);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('drivipro_trip_history_v1'), isNull);

      // Métricas equivalentes a las leídas por StatsScreen desde tripHistoryProvider
      expect(tripsAfterDemo.length, 0);
      expect(
        tripsAfterDemo.where((t) => t.verdict == TripVerdict.accept).length,
        0,
      );

      // 3. Emitir una oferta real desde el EventChannel
      await emitNativeTripEvent(
        buildTripPayload(
          id: 'real-trip-1',
          appSource: 'INDRIVE',
          fare: 25000,
          verdict: 'ACCEPT',
        ),
      );
      await Future<void>.delayed(Duration.zero);

      final historyAfterReal = container.read(tripHistoryProvider);
      expect(historyAfterReal.length, 1);
      expect(historyAfterReal.single.id, 'real-trip-1');
      expect(historyAfterReal.single.appSource, 'INDRIVE');

      expect(spyFirebase.loggedTrips.length, 1);
      expect(spyFirebase.loggedTrips.single.id, 'real-trip-1');

      final savedJson = prefs.getStringList('drivipro_trip_history_v1');
      expect(savedJson, isNotNull);
      expect(savedJson!.length, 1);
      final savedMap = jsonDecode(savedJson.single) as Map<String, dynamic>;
      expect(savedMap['id'], 'real-trip-1');
    },
  );
}
