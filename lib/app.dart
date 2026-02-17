import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taste_log/pages/home_page.dart';
import 'package:taste_log/pages/mine_page.dart';
import 'package:taste_log/pages/timer_page.dart';
import 'package:taste_log/providers/theme_provider.dart';
import 'package:taste_log/providers/timer_provider.dart';
import 'package:taste_log/widgets/timer_floating_widget.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [HomePage(), MinePage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(index: _currentIndex, children: _pages),
          Consumer2<TimerProvider, ThemeProvider>(
            builder: (context, timerProvider, themeProvider, child) {
              if (!timerProvider.isActive || !themeProvider.showTimerFloat) {
                return const SizedBox.shrink();
              }
              return TimerFloatingWidget(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const TimerPage(),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu),
            label: '味记',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: '我的',
          ),
        ],
      ),
    );
  }
}
