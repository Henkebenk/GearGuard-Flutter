import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/bottom_navigation_bar.dart';
import '../screens/home/home_view.dart';
import '../screens/profile/profile_view.dart';
import '../screens/forum/forum_view.dart';
import '../screens/guide/guide_view.dart';
import '../screens/settings/settings_view.dart';
import '../screens/terms_of_service/terms_of_service_view.dart';
import '../screens/bike/bike_add_view.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final router = GoRouter(
  navigatorKey: _rootNavigatorKey,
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
              // SlideTransition(position: )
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
    )
  ],
);
