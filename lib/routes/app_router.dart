import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gearguard/features/authentication/views/profile_edit_page.dart';
import 'package:gearguard/features/authentication/views/profile_settings_page.dart';
import 'package:gearguard/features/bike_management/views/home_page.dart';
import 'package:gearguard/features/forum/views/forum_page.dart';
import 'package:gearguard/features/guide/views/guide_page.dart';
import 'package:go_router/go_router.dart';
import '../features/authentication/views/login_page.dart';
import '../features/authentication/views/register_page.dart';
import '../features/authentication/views/profile_page.dart';
import '../features/authentication/views/change_password_page.dart';
import '../core/widgets/bottom_navigation_bar.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _homeTabNavigatorKey = GlobalKey<NavigatorState>();
final _forumTabNavigatorKey = GlobalKey<NavigatorState>();
final _guideTabNavigatorKey = GlobalKey<NavigatorState>();
final _profileTabNavigatorKey = GlobalKey<NavigatorState>();

const homePath = '/home';
const forumPath = '/forum';
const guidePath = '/guide';
const profilePath = '/profile';
const profileChangePasswordPath = '/change-password';
const profileSettingsPath = '/settings';
const profileEditPath = '/edit';
const loginPath = '/';
const registerPath = '/register';

class AppRouter {
  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: loginPath,
    routes: [
      GoRoute(
        path: loginPath,
        pageBuilder: (context, state) => NoTransitionPage(
          child: const LoginPage(),
        ),
      ),
      GoRoute(
        path: registerPath,
        pageBuilder: (context, state) => NoTransitionPage(
          child: const RegisterPage(),
        ),
      ),
      // StatefulShellRoute for tabs (home and profile)
      StatefulShellRoute.indexedStack(
        parentNavigatorKey: _rootNavigatorKey,
        branches: [
          StatefulShellBranch(
            navigatorKey: _homeTabNavigatorKey,
            routes: [
              GoRoute(
                path: homePath,
                pageBuilder: (context, state) {
                  return getPage(
                    child: const HomePage(),
                    state: state,
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _forumTabNavigatorKey,
            routes: [
              GoRoute(
                path: forumPath,
                pageBuilder: (context, state) {
                  return getPage(
                    child: const ForumPage(),
                    state: state,
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _guideTabNavigatorKey,
            routes: [
              GoRoute(
                path: guidePath,
                pageBuilder: (context, state) {
                  return getPage(
                    child: const GuidePage(),
                    state: state,
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _profileTabNavigatorKey,
            routes: [
              GoRoute(
                path: profilePath,
                pageBuilder: (context, state) {
                  return getPage(
                    child: ProfilePage(),
                    state: state,
                  );
                },
              ),
              GoRoute(
                path: profileChangePasswordPath,
                pageBuilder: (context, state) {
                  return getPage(
                    child: const ChangePasswordPage(),
                    state: state,
                  );
                },
              ),
              GoRoute(
                path: profileSettingsPath,
                pageBuilder: (context, state) {
                  return getPage(
                    child: const ProfileSettingsPage(),
                    state: state,
                  );
                },
              ),
              GoRoute(
                path: profileEditPath,
                pageBuilder: (context, state) {
                  return getPage(
                    child: const ProfileEditPage(),
                    state: state,
                  );
                },
              ),
            ],
          ),
        ],
        pageBuilder: (
          BuildContext context,
          GoRouterState state,
          StatefulNavigationShell navigationShell,
        ) {
          return getPage(
            child: BottomNavigationBarScaffold(child: navigationShell),
            state: state,
          );
        },
      ),
    ],
    redirect: (BuildContext context, GoRouterState state) async {
      final bool loggedIn = FirebaseAuth.instance.currentUser != null;
      final bool loggingIn = state.matchedLocation == loginPath;
      final bool registering = state.matchedLocation == registerPath;
      if (!loggedIn && registering) return registerPath;
      if (!loggedIn) return loginPath;
      if (loggingIn) return homePath;

      return null;
    },
  );
}

Page getPage({
  required Widget child,
  required GoRouterState state,
}) {
  return MaterialPage(
    key: state.pageKey,
    child: child,
  );
}


