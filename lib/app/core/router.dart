import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/models/user_model.dart';
import '../data/services/auth_service.dart';
import '../features/auth/login_page.dart';
import '../features/auth/register_page.dart';
import '../features/user/user_dashboard.dart';
import '../features/ambulance/ambulance_dashboard.dart';
import '../features/police/police_dashboard.dart';
import '../features/splash/splash_screen.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter buildRouter(BuildContext context) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: context.read<AuthService>(),
    redirect: (context, state) {
      final authService = context.read<AuthService>();
      final user = authService.currentUser;
      final loggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/register';
      final isSplash = state.matchedLocation == '/splash';

      if (isSplash) return null; // do not redirect while on splash screen

      if (user == null) {
        return loggingIn ? null : '/login';
      }

      if (loggingIn) {
        switch (user.role) {
          case UserRole.user:
            return '/user-dashboard';
          case UserRole.ambulance:
            return '/ambulance-dashboard';
          case UserRole.police:
            return '/police-dashboard';
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/user-dashboard',
        builder: (context, state) => const UserDashboard(),
      ),
      GoRoute(
        path: '/ambulance-dashboard',
        builder: (context, state) => const AmbulanceDashboard(),
      ),
      GoRoute(
        path: '/police-dashboard',
        builder: (context, state) => const PoliceDashboard(),
      ),
    ],
  );
}
