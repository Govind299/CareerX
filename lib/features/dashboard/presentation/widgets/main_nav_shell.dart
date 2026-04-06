import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainNavShell extends StatelessWidget {
  final Widget child;

  const MainNavShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    int currentIndex = 0;

    if (location.startsWith('/dashboard/home')) currentIndex = 0;
    if (location.startsWith('/dashboard/companies')) currentIndex = 1;
    if (location.startsWith('/dashboard/my-drives')) currentIndex = 2;
    if (location.startsWith('/dashboard/analytics')) currentIndex = 3;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go('/dashboard/home');
              break;
            case 1:
              context.go('/dashboard/companies');
              break;
            case 2:
              context.go('/dashboard/my-drives');
              break;
            case 3:
              context.go('/dashboard/analytics');
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.business_outlined),
            selectedIcon: Icon(Icons.business),
            label: 'Companies',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            selectedIcon: Icon(Icons.bookmark),
            label: 'My Drives',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'Analytics',
          ),
        ],
      ),
    );
  }
}
