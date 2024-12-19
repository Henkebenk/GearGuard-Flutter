import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gearguard/views/screens/add_bike_view.dart';
import 'package:gearguard/views/screens/add_component_view.dart';
import 'package:gearguard/views/screens/add_maintenance_view.dart';
import 'package:gearguard/views/screens/create_post_view.dart';
import 'package:gearguard/views/screens/forgot_password_view.dart';
import 'package:gearguard/views/screens/guide_view.dart';
import 'package:gearguard/views/screens/post_detail_view.dart';
import 'package:gearguard/views/screens/profile_edit_view.dart';
import 'package:gearguard/views/screens/settings_view.dart';
import 'package:gearguard/views/screens/home_view.dart';
import 'package:gearguard/views/screens/forum_view.dart';
import 'package:gearguard/views/screens/guides_view.dart';
import 'package:gearguard/views/screens/view_bike_view.dart';
import 'package:go_router/go_router.dart';
import '../views/screens/sign_in_view.dart';
import '../views/screens/sign_up_view.dart';
import '../views/screens/profile_view.dart';
import '../views/screens/change_password_view.dart';
import '../views/widgets/bottom_navigation_bar.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _homeTabNavigatorKey = GlobalKey<NavigatorState>();
final _forumTabNavigatorKey = GlobalKey<NavigatorState>();
final _guideTabNavigatorKey = GlobalKey<NavigatorState>();
final _profileTabNavigatorKey = GlobalKey<NavigatorState>();

const homePath = '/home';
const forumPath = '/forum';
const createPostPath = "/create";
const postDetailPath = "/post/:postId";
const guidePath = '/guides';
const guideDetailPath = ':guideId';
const profilePath = '/profile';
const profileChangePasswordPath = '/change-password';
const profileSettingsPath = '/settings';
const linkStravaPath = '/link-strava';
const profileEditPath = '/edit';
const addBikePath = '/add-bike';
const bikePath = '/bike';
const addComponentPath = '/add-component';
const addMaintenancePath = '/add-maintenance';
const signInPath = '/';
const signUpPath = '/sign-up';
const forgotPasswordPath = '/forgot-password';

/// The main app router, supporting URL-based navigation with the GoRouter package
class AppRouter {
  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: signInPath,
    routes: [
      GoRoute(
        path: signInPath,
        pageBuilder: (context, state) => NoTransitionPage(
          child: const SignInView(),
        ),
        routes: [
          GoRoute(
            path: signUpPath,
            pageBuilder: (context, state) => NoTransitionPage(
              child: const SignUpView(),
            ),
          ),
          GoRoute(
            path: forgotPasswordPath,
            pageBuilder: (context, state) => NoTransitionPage(
              child: const ForgotPasswordView(),
            ),
          ),
        ],
      ),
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
                    child: const HomeView(),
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
                    child: const ForumView(),
                    state: state,
                  );
                },
                routes: [
                  GoRoute(
                    path: createPostPath,
                    builder: (context, state) => const CreatePostView(),
                  ),
                  GoRoute(
                    path: postDetailPath,
                    pageBuilder: (context, state) {
                      final postId = state.pathParameters['postId'];
                      return getPage(
                        child: PostDetailView(postId: postId!),
                        state: state,
                      );
                    },
                  ),
                ],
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
                    child: const GuidesView(),
                    state: state,
                  );
                },
                routes: [
                  GoRoute(
                    path: ':guideId',
                    pageBuilder: (context, state) {
                      final guideId = state.pathParameters['guideId'];
                      return getPage(
                        child: GuideView(guideId: guideId!),
                        state: state,
                      );
                    },
                  ),
                ],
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
                    child: ProfileView(),
                    state: state,
                  );
                },
                routes: [
                  GoRoute(
                    path: profileSettingsPath,
                    pageBuilder: (context, state) {
                      return getPage(
                        child: const SettingsView(),
                        state: state,
                      );
                    },
                    routes: [
                      GoRoute(
                        path: profileChangePasswordPath,
                        pageBuilder: (context, state) {
                          return getPage(
                            child: const ChangePasswordView(),
                            state: state,
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: profileEditPath,
                    pageBuilder: (context, state) {
                      return getPage(
                        child: const ProfileEditView(),
                        state: state,
                      );
                    },
                  ),
                  GoRoute(
                    path: addBikePath,
                    pageBuilder: (context, state) {
                      return getPage(
                        child: const AddBikeView(),
                        state: state,
                      );
                    },
                  ),
                  GoRoute(
                    path: '$bikePath/:bikeId',
                    pageBuilder: (context, state) {
                      final bikeId = state.pathParameters['bikeId'];
                      return getPage(
                        child: ViewBikeView(
                          bikeId: bikeId!,
                        ),
                        state: state,
                      );
                    },
                    routes: [
                      GoRoute(
                        path: addComponentPath,
                        pageBuilder: (context, state) {
                          final bikeId = state.pathParameters['bikeId'];
                          return getPage(
                            child: AddComponentView(bikeId: bikeId!),
                            state: state,
                          );
                        },
                      ),
                      GoRoute(
                        path: addMaintenancePath,
                        pageBuilder: (context, state) {
                          final bikeId = state.pathParameters['bikeId'];
                          return getPage(
                            child: AddMaintenanceView(bikeId: bikeId!),
                            state: state,
                          );
                        },
                      ),
                    ],
                  ),
                ],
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
      // Checks if the user is authenticated between each route,
      // If not, send the user to the Sign In page
      final bool loggedIn = FirebaseAuth.instance.currentUser != null;
      final bool loggingIn = state.matchedLocation == signInPath;
      final bool isSigningUp = state.matchedLocation == signUpPath;
      final bool forgotPassword = state.matchedLocation == forgotPasswordPath;
      if (!loggedIn && isSigningUp) return signUpPath;
      if (!loggedIn && forgotPassword) return forgotPasswordPath;
      if (!loggedIn) return signInPath;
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
