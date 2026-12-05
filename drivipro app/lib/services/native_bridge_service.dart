import 'package:flutter/services.dart';
import '../models/analyzed_trip.dart';
import '../models/trip_rule.dart';

/// Estado de los permisos nativos requeridos en Android.
class NativePermissionsStatus {
  final bool overlayGranted;
  final bool accessibilityGranted;

  const NativePermissionsStatus({
    this.overlayGranted = false,
    this.accessibilityGranted = false,
  });

  bool get allGranted => overlayGranted && accessibilityGranted;
}

/// Puente bidireccional entre Flutter y Kotlin mediante MethodChannel / EventChannel.
class NativeBridgeService {
  static const MethodChannel _methodChannel =
      MethodChannel('com.drivipro.app/engine');
  static const EventChannel _eventChannel =
      EventChannel('com.drivipro.app/trips_stream');

  /// Identifica ofertas simuladas para que no contaminen historial ni estadísticas.
  static bool isDemoSource(String appSource) =>
      appSource.toUpperCase().contains('(DEMO)');

  bool _isTestOverlayTrip(AnalyzedTrip trip) => isDemoSource(trip.appSource);

  /// Stream continuo con cada viaje real analizado por DriviProAccessibilityService.
  Stream<AnalyzedTrip> get analyzedTripsStream {
    return _eventChannel
        .receiveBroadcastStream()
        .map((dynamic payload) {
          if (payload is Map) {
            return AnalyzedTrip.fromMap(payload);
          }
          throw const FormatException('Formato de viaje inválido desde Kotlin');
        })
        .where((trip) => !_isTestOverlayTrip(trip));
  }

  /// Consulta en tiempo real si Accesibilidad y Superposición están activos.
  Future<NativePermissionsStatus> checkPermissions() async {
    try {
      final result = await _methodChannel.invokeMapMethod<String, dynamic>(
        'checkPermissions',
      );
      return NativePermissionsStatus(
        overlayGranted: result?['overlayGranted'] == true,
        accessibilityGranted: result?['accessibilityGranted'] == true,
      );
    } on MissingPluginException {
      // Permite ejecutar la UI en modo web/desktop sin romper la app
      return const NativePermissionsStatus();
    } on PlatformException {
      return const NativePermissionsStatus();
    }
  }

  /// Sincroniza al instante las reglas y el estado del copiloto con Kotlin.
  Future<bool> syncRules(TripRule rules) async {
    try {
      final ok = await _methodChannel.invokeMethod<bool>(
        'updateRules',
        rules.toMap(),
      );
      return ok ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Abre la pantalla de Ajustes de Android para "Mostrar sobre otras apps".
  Future<void> openOverlaySettings() async {
    try {
      await _methodChannel.invokeMethod('openOverlaySettings');
    } catch (_) {}
  }

  /// Abre la pantalla de Accesibilidad de Android para habilitar DriviPro.
  Future<void> openAccessibilitySettings() async {
    try {
      await _methodChannel.invokeMethod('openAccessibilitySettings');
    } catch (_) {}
  }

  /// Dispara una tarjeta flotante de prueba sobre la pantalla sin registrarla en historial.
  Future<void> showTestOverlay({
    double fare = 18500,
    double pickupKm = 1.2,
    double tripKm = 5.0,
    double totalMinutes = 14,
    String appSource = 'Uber Driver (Demo)',
  }) async {
    final trimmed = appSource.trim();
    final baseSource = trimmed.isEmpty ? 'Uber Driver' : trimmed;
    final demoAppSource =
        isDemoSource(baseSource) ? baseSource : '$baseSource (Demo)';
    try {
      await _methodChannel.invokeMethod('showTestOverlay', {
        'fare': fare,
        'pickupKm': pickupKm,
        'tripKm': tripKm,
        'totalMinutes': totalMinutes,
        'appSource': demoAppSource,
      });
    } on PlatformException catch (e) {
      throw Exception(e.message ?? 'Error al mostrar overlay de prueba');
    } on MissingPluginException {
      // Ignorado fuera de Android
    }
  }
}
