# DriviPro App (MVP Híbrido: Flutter + Kotlin Nativo)

Copiloto inteligente para conductores en Android que lee ofertas de viaje en tiempo real (`Uber Driver`, `DiDi Conductor`, `inDrive`, `Yango Pro`), calcula rentabilidad por kilómetro y minuto, y muestra una tarjeta flotante tipo semáforo en `<100ms`.

## Estructura de Carpetas

```text
drivipro app/
├── pubspec.yaml
├── lib/
│   ├── main.dart
│   ├── theme/
│   │   └── app_theme.dart
│   ├── models/
│   │   ├── trip_rule.dart
│   │   └── analyzed_trip.dart          # Incluye TripCalculator (espejo Dart)
│   ├── providers/
│   │   └── drivipro_providers.dart     # Estado Riverpod + SharedPreferences
│   ├── services/
│   │   ├── native_bridge_service.dart  # MethodChannel & EventChannel
│   │   └── firebase_sync_service.dart  # Capa lista para Auth + Firestore
│   ├── screens/
│   │   ├── home_screen.dart
│   │   ├── rules_screen.dart
│   │   ├── history_screen.dart
│   │   └── settings_screen.dart
│   └── widgets/
│       └── floating_nav_bar.dart
└── android/app/
    ├── build.gradle
    └── src/main/
        ├── AndroidManifest.xml
        ├── kotlin/com/drivipro/app/
        │   ├── MainActivity.kt
        │   ├── TripCalculator.kt
        │   ├── OverlayManager.kt
        │   ├── OverlayFloatingService.kt
        │   └── DriviProAccessibilityService.kt
        └── res/
            ├── drawable/
            │   ├── bg_floating_card.xml
            │   └── bg_verdict_badge.xml
            ├── layout/
            │   └── layout_floating_card.xml
            ├── values/
            │   └── strings.xml
            └── xml/
                └── accessibility_service_config.xml
```

## Cómo compilar

1. Instala dependencias de Flutter:
   ```bash
   flutter pub get
   ```
2. Ejecuta en un dispositivo Android físico (API 26+):
   ```bash
   flutter run
   ```
3. Concede los dos permisos desde la pantalla de **Inicio** o **Ajustes**:
   - **Accesibilidad** (`DriviPro Copiloto`)
   - **Mostrar sobre otras apps** (`SYSTEM_ALERT_WINDOW`)
