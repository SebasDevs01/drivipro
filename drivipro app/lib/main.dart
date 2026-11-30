import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/drivipro_providers.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/rules_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/floating_nav_bar.dart';

/// Punto de entrada principal de DriviPro.
/// Inicializa Firebase antes de lanzar la app.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase (requiere google-services.json en android/app/)
  await Firebase.initializeApp();

  runApp(const ProviderScope(child: DriviProApp()));
}

class DriviProApp extends StatelessWidget {
  const DriviProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DriviPro',
      debugShowCheckedModeBanner: false,
      theme: DriviProTheme.darkTheme,
      home: const SplashScreen(nextScreen: DriviProShell()),
    );
  }
}

/// Contenedor principal con barra inferior flotante de 4 pestañas.
class DriviProShell extends ConsumerStatefulWidget {
  const DriviProShell({super.key});

  @override
  ConsumerState<DriviProShell> createState() => _DriviProShellState();
}

class _DriviProShellState extends ConsumerState<DriviProShell>
    with WidgetsBindingObserver {
  static const _screens = [
    HomeScreen(),
    RulesScreen(),
    HistoryScreen(),
    SettingsScreen(),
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

    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: currentIndex,
          children: _screens,
        ),
      ),
      bottomNavigationBar: FloatingNavBar(
        currentIndex: currentIndex,
        onTap: (index) => ref.read(navIndexProvider.notifier).state = index,
      ),
    );
  }
}
