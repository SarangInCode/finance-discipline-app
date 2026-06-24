import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'models/app_state.dart';
import 'theme.dart';
import 'screens/dashboard_screen.dart';
import 'screens/import_screen.dart';
import 'screens/review_screen.dart';
import 'screens/vault_screen.dart';
import 'screens/analytics_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.black,
  ));
  runApp(const FinancialDisciplineApp());
}

class FinancialDisciplineApp extends StatelessWidget {
  const FinancialDisciplineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        title: 'Financial Discipline',
        theme: AppTheme.theme,
        debugShowCheckedModeBanner: false,
        home: const MainShell(),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  @override
  void initState() {
    super.initState();
///////////nigga
     
  }
  

  void _goTo(int tab) => setState(() => _tab = tab);

  static const _navItems = [
    BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
    BottomNavigationBarItem(icon: Icon(Icons.upload_file_outlined), activeIcon: Icon(Icons.upload_file), label: 'Import'),
    BottomNavigationBarItem(icon: Icon(Icons.swap_horiz_outlined), activeIcon: Icon(Icons.swap_horiz), label: 'Review'),
    BottomNavigationBarItem(icon: Icon(Icons.lock_outline), activeIcon: Icon(Icons.lock), label: 'Vault'),
    BottomNavigationBarItem(icon: Icon(Icons.bar_chart_outlined), activeIcon: Icon(Icons.bar_chart), label: 'Stats'),
  ];

  @override
  Widget build(BuildContext context) {
    final pendingCount = context.watch<AppState>().reviewQueue.length;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: IndexedStack(
          index: _tab,
          children: [
            DashboardScreen(onNavigate: _goTo),
            ImportScreen(onNavigate: _goTo),
            ReviewScreen(onNavigate: _goTo),
            const VaultScreen(),
            const AnalyticsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xD9000000),
          border: Border(top: BorderSide(color: AppTheme.border, width: 0.5)),
        ),
        child: Theme(
          data: Theme.of(context).copyWith(
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
          ),
          child: BottomNavigationBar(
            currentIndex: _tab,
            onTap: _goTo,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: Colors.white,
            unselectedItemColor: const Color(0xFF6B7280),
            selectedFontSize: 11,
            unselectedFontSize: 11,
            items: [
              _navItems[0],
              _navItems[1],
              // Review with badge
              BottomNavigationBarItem(
                icon: Stack(clipBehavior: Clip.none, children: [
                  const Icon(Icons.swap_horiz_outlined),
                  if (pendingCount > 0)
                    Positioned(right: -6, top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(color: Color(0xFFF97316), shape: BoxShape.circle),
                        child: Text('$pendingCount', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                      ),
                    ),
                ]),
                activeIcon: Stack(clipBehavior: Clip.none, children: [
                  const Icon(Icons.swap_horiz),
                  if (pendingCount > 0)
                    Positioned(right: -6, top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(color: Color(0xFFF97316), shape: BoxShape.circle),
                        child: Text('$pendingCount', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                      ),
                    ),
                ]),
                label: 'Review',
              ),
              _navItems[3],
              _navItems[4],
            ],
          ),
        ),
      ),
    );
  }
}
