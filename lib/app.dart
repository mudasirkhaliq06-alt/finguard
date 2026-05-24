import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:finguard/core/localization/app_localizations.dart';
import 'package:finguard/core/theme/app_theme.dart';
import 'package:finguard/providers/auth_provider.dart';
import 'package:finguard/providers/settings_provider.dart';
import 'package:finguard/screens/analytics/analytics_screen.dart';
import 'package:finguard/screens/auth/login_screen.dart';
import 'package:finguard/screens/calendar/calendar_screen.dart';
import 'package:finguard/screens/chat/chat_screen.dart';
import 'package:finguard/screens/dashboard/dashboard_screen.dart';
import 'package:finguard/screens/settings/settings_screen.dart';
import 'package:finguard/screens/transactions/transactions_screen.dart';

final _routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/dashboard', builder: (_, __) => const DashboardScreen()),
      GoRoute(path: '/transactions', builder: (_, __) => const TransactionsScreen()),
      GoRoute(path: '/analytics', builder: (_, __) => const AnalyticsScreen()),
      GoRoute(path: '/chat', builder: (_, __) => const ChatScreen()),
      GoRoute(path: '/calendar', builder: (_, __) => const CalendarScreen()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    ],
    redirect: (context, state) {
      final isAuthed = auth.valueOrNull != null;
      final onAuthPage = state.matchedLocation == '/login';
      if (!isAuthed && !onAuthPage) {
        return '/login';
      }
      if (isAuthed && onAuthPage) {
        return '/dashboard';
      }
      return null;
    },
  );
});

class FinGuardApp extends ConsumerWidget {
  const FinGuardApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(_routerProvider);
    final settings = ref.watch(settingsProvider);

    return MaterialApp.router(
      title: 'FinGuard',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.themeMode,
      routerConfig: router,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
