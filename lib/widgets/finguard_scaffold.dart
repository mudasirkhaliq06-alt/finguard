import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class FinGuardScaffold extends StatelessWidget {
  const FinGuardScaffold({
    required this.title,
    required this.currentIndex,
    required this.body,
    super.key,
    this.floatingActionButton,
  });

  final String title;
  final int currentIndex;
  final Widget body;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), centerTitle: true),
      body: SafeArea(child: body),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Transactions'),
          NavigationDestination(icon: Icon(Icons.analytics_outlined), label: 'Analytics'),
          NavigationDestination(icon: Icon(Icons.smart_toy_outlined), label: 'AI'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
        onDestinationSelected: (index) {
          const routes = ['/dashboard', '/transactions', '/analytics', '/chat', '/settings'];
          context.go(routes[index]);
        },
      ),
    );
  }
}
