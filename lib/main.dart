import 'package:material_ui/material_ui.dart';
import 'screens/map_screen.dart';
import 'screens/packs_screen.dart';
import 'screens/settings_screen.dart';
import 'services/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const OjratElMowasalatApp());
}

class OjratElMowasalatApp extends StatefulWidget {
  const OjratElMowasalatApp({super.key});

  @override
  State<OjratElMowasalatApp> createState() => _OjratElMowasalatAppState();
}

class _OjratElMowasalatAppState extends State<OjratElMowasalatApp> {
  final AppState _appState = AppState();
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _appState.load().then((_) {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appState,
      builder: (context, _) {
        final lightTheme = ThemeData(
          brightness: Brightness.light,
          colorScheme: .fromSeed(
            seedColor: const Color(0xFFE06D1F),
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: const Color(0xFFFFF8EE),
          useMaterial3: true,
        );
        final darkTheme = ThemeData(
          brightness: Brightness.dark,
          colorScheme: .fromSeed(
            seedColor: const Color(0xFFE06D1F),
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: const Color(0xFF181411),
          useMaterial3: true,
        );

        return MaterialApp(
          title: 'أجرة المواصلات',
          debugShowCheckedModeBanner: false,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: _appState.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: _ready
                ? _HomeShell(appState: _appState)
                : const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  ),
          ),
        );
      },
    );
  }
}

class _HomeShell extends StatefulWidget {
  final AppState appState;
  const _HomeShell({required this.appState});

  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final isDark = s.darkMode;
    final surface = isDark ? const Color(0xFF241E19) : Colors.white;
    final border = isDark ? const Color(0xFF4B3B2E) : const Color(0xFFE6CCA5);

    final pages = [
      MapScreen(appState: s),
      PacksScreen(appState: s),
      SettingsScreen(appState: s),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: border),
        ),
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/images/app_icon.jpg',
                width: 40,
                height: 40,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'أجرة المواصلات',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                  Text(
                    '${s.simulateOnline ? "متصل (محاكاة)" : "بلا إنترنت"} • ${s.currency.flag} ${s.currency.unit}',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? const Color(0xFFBFA994)
                          : const Color(0xFF755E4A),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'تبديل الوضع الليلي',
            onPressed: s.toggleDarkMode,
            icon: Icon(s.darkMode ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (idx) => setState(() => _tab = idx),
        backgroundColor: surface,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'الخريطة',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'أماكن إضافية',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'الإعدادات',
          ),
        ],
      ),
    );
  }
}
