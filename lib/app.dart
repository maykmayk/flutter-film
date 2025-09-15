// lib/app.dart
import 'package:flutter/material.dart';
import 'package:ricerca_film/features/search/presentation/pages/search-page.dart';
import 'package:ricerca_film/features/search/presentation/pages/settings-page.dart';
import 'features/search/presentation/pages/home-page.dart';
import 'features/search/presentation/pages/movie-detail-page.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  // PRIMA: 3
  // final _navKeys = List.generate(3, (_) => GlobalKey<NavigatorState>());
  // DOPO: 4 (uno per ciascun tab)
  final _navKeys = List.generate(4, (_) => GlobalKey<NavigatorState>());

  Future<bool> _onWillPop() async {
    final nav = _navKeys[_index].currentState;
    if (nav != null && nav.canPop()) {
      nav.pop();
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            _TabNavigator(
              navKey: _navKeys[0],
              initialRouteBuilder: (_) => const HomePage(),
              onGenerateRoute: (settings) {
                if (settings.name == '/detail') {
                  final args = settings.arguments as MovieDetailArgs;
                  return MaterialPageRoute(
                    builder: (_) =>
                        MovieDetailPage(api: args.api, summary: args.summary),
                  );
                }
                return null;
              },
            ),
            _TabNavigator(
              navKey: _navKeys[1],
              initialRouteBuilder: (_) => const SearchPage(),
              // Se anche da "Search" vuoi aprire il dettaglio, copia la stessa route qui.
            ),
            _TabNavigator(
              navKey: _navKeys[3],
              initialRouteBuilder: (_) => const SettingsPage(),
            ),
          ],
        ),
        bottomNavigationBar: _BottomBar(
          index: _index,
          onTap: (i) => setState(() => _index = i),
        ),
      ),
    );
  }
}

class _TabNavigator extends StatelessWidget {
  const _TabNavigator({
    required this.navKey,
    required this.initialRouteBuilder,
    this.onGenerateRoute,
  });

  final GlobalKey<NavigatorState> navKey;
  final WidgetBuilder initialRouteBuilder;
  final RouteFactory? onGenerateRoute;

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navKey,
      onGenerateRoute: (settings) {
        if (settings.name == Navigator.defaultRouteName) {
          return MaterialPageRoute(builder: initialRouteBuilder);
        }
        return onGenerateRoute?.call(settings);
      },
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      left: true,
      right: true,
      bottom: false,
      child: Container(
        height: 90,
        decoration: BoxDecoration(
          color: Color.fromARGB(255, 10, 10, 10),
          border: Border(
            top: BorderSide(width: 2, color: Color.fromARGB(255, 20, 20, 20)),
          ),
        ),
        padding: EdgeInsets.only(top: 8, bottom: 28),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _Item(
              label: 'Home',
              icon: LucideIcons.house,
              selected: index == 0,
              onTap: () => onTap(0),
            ),
            _Item(
              label: 'Search',
              icon: LucideIcons.search,
              selected: index == 1,
              onTap: () => onTap(1),
            ),
            _Item(
              label: 'Impostazioni',
              icon: LucideIcons.settings,
              selected: index == 3,
              onTap: () => onTap(3),
            ),
          ],
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selColor = Theme.of(context).colorScheme.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: SizedBox(
        width: 100,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? selColor : Colors.white70),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: selected ? selColor : Colors.white70,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}