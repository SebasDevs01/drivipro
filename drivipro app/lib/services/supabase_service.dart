import 'package:supabase_flutter/supabase_flutter.dart';

/// Servicio central de conexión con Supabase.
/// Firebase permanece activo durante la migración.
class SupabaseService {
  SupabaseService._();

  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  static SupabaseClient get client {
    if (!_initialized) {
      throw StateError('Supabase todavía no ha sido inicializado.');
    }
    return Supabase.instance.client;
  }

  static Future<void> initialize() async {
    if (_initialized) return;

    const url = String.fromEnvironment('SUPABASE_URL');
    const publishableKey =
        String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

    if (url.isEmpty || publishableKey.isEmpty) {
      print('[DriviPro] Supabase no configurado. Se mantiene Firebase.');
      return;
    }

    try {
      await Supabase.initialize(
        url: url,
        publishableKey: publishableKey,
      );

      _initialized = true;
      print('[DriviPro] Supabase inicializado correctamente.');
    } catch (error) {
      print('[DriviPro] No se pudo inicializar Supabase: $error');
    }
  }
}
