import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../widgets/bottom_navigation_bar.dart';
import '../screens/home/home_view.dart';
import '../screens/profile/profile_view.dart';
import '../screens/forum/forum_view.dart';
import '../screens/guide/guide_view.dart';
import '../screens/settings/settings_view.dart';
import '../screens/terms_of_service/terms_of_service_view.dart';
import '../screens/bike/bike_add_view.dart';
import '../screens/register/register_view.dart';
import '../screens/login/login_view.dart';
import '../view_model/auth_view_model.dart';
import '../screens/welcome/welcome.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

class RoutingService {
  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) =>
            BottomNavigationBarScaffold(child: child),
        routes: [
          GoRoute(
            path: '/',
            parentNavigatorKey: _shellNavigatorKey,
            pageBuilder: (context, state) =>
                NoTransitionPage(child: const HomeScreen()),
          ),
          GoRoute(
            path: '/forum',
            parentNavigatorKey: _shellNavigatorKey,
            pageBuilder: (context, state) =>
                NoTransitionPage(child: const ForumView()),
          ),
          GoRoute(
            path: '/guide',
            parentNavigatorKey: _shellNavigatorKey,
            pageBuilder: (context, state) =>
                NoTransitionPage(child: const GuideView()),
          ),
          GoRoute(
            path: '/profile',
            parentNavigatorKey: _shellNavigatorKey,
            pageBuilder: (context, state) =>
                NoTransitionPage(child: const ProfileScreen()),
            routes: [
              GoRoute(
                path: 'settings',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'terms-of-service',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const TermsOfServicesScreen(),
                  ),
                ],
              ),
              GoRoute(
                path: 'add_bike',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const BikeAddView(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/welcome',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            NoTransitionPage(child: const WelcomeView()),
        routes: [
          GoRoute(
            path: 'login',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => const LogInView(),
          ),
          GoRoute(
            path: 'register',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => const RegisterView(),
          ),
        ],
      ),
    ],
    redirect: (BuildContext context, GoRouterState state) {
      final authViewModel = Provider.of<AuthViewModel>(context, listen: false);

      if (authViewModel.isInitializing) {
        // Return null to show a loading indicator or splash screen
        return null;
      }

      final isLoggedIn = authViewModel.isLoggedIn();
      final isOnWelcome = state.matchedLocation == '/welcome';
      final isLoggingIn = state.matchedLocation == '/welcome/login';
      final isRegistering = state.matchedLocation == '/welcome/register';

      if (!isLoggedIn && !isLoggingIn && !isRegistering) {
        return '/welcome';
      } else if(isLoggedIn && isOnWelcome){
        return '/';
      }
      else {
        return null;
      }
    },
  );
}
