import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/drivipro_providers.dart';
import 'screens/home_screen.dart';
import 'screens/map_screen.dart';
import 'screens/rewards_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/stats_screen.dart';
import 'services/supabase_service.dart';
import 'theme/app_theme.dart';
import 'widgets/festive_decorations.dart';
import 'widgets/floating_nav_bar.dart';
import 'widgets/more_menu_sheet.dart';

/// Punto de entrada principal de DriviPro.
/// Inicializa Firebase y Supabase (cuando esté configurado) antes de lanzar la app.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase (requiere google-services.json en android/app/)
  await Firebase.initializeApp();

  // Inicializar Supabase durante la migración.
  await SupabaseService.initialize();

  runApp(const ProviderScope(child: DriviProApp()));
}

class DriviProApp extends StatelessWidget {
  const DriviProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DriviPro',
      debugShowCheckedModeBanner: false,
      theme: DriviProTheme.lightTheme,
      home: const SplashScreen(nextScreen: DriviProShell()),
    );
  }
}

/// Contenedor principal con barra inferior flotante de 4 pestañas
/// (Inicio, Mapa, Estadísticas, Premios), botón "+", menú Más y decoración estacional.
class DriviProShell extends ConsumerStatefulWidget {
  const DriviProShell({super.key});

  @override
  ConsumerState<DriviProShell> createState() => _DriviProShellState();
}

class _DriviProShellState extends ConsumerState<DriviProShell>
    with WidgetsBindingObserver {
  static const _screens = [
    HomeScreen(),
    MapScreen(),
    StatsScreen(),
    RewardsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Al volver de Ajustes de Android, re-verifica los permisos al instante
    if (state == AppLifecycleState.resumed) {
      ref.read(permissionsProvider.notifier).refresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(navIndexProvider);
    final isMoreOpen = ref.watch(moreMenuOpenProvider);
    final festiveEnabled = ref.watch(festiveThemeProvider);

    return PopScope(
      canPop: !isMoreOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isMoreOpen) {
          ref.read(moreMenuOpenProvider.notifier).state = false;
        }
      },
      child: Scaffold(
        extendBody: true,
        backgroundColor: DriviProTheme.lightBg,
        body: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: IndexedStack(
                index: currentIndex,
                children: _screens,
              ),
            ),
            // Decoración navideña configurable (nieve y guirnalda superior)
            SeasonalDecorationOverlay(enabled: festiveEnabled),
            // Menú flotante "+" (Más)
            if (isMoreOpen)
              MoreMenuSheet(
                onClose: () => ref.read(moreMenuOpenProvider.notifier).state = false,
              ),
          ],
        ),
        bottomNavigationBar: FloatingNavBar(
          currentIndex: currentIndex,
          isMoreOpen: isMoreOpen,
          onTap: (index) {
            ref.read(moreMenuOpenProvider.notifier).state = false;
            ref.read(navIndexProvider.notifier).state = index;
          },
          onToggleMore: () {
            ref.read(moreMenuOpenProvider.notifier).state = !isMoreOpen;
          },
        ),
      ),
    );
  }
}
