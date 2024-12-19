// main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:strava_client/strava_client.dart';
import 'firebase_options.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import 'package:gearguard/secret.dart';
import 'package:gearguard/repositories/bike_repository.dart';
import 'package:gearguard/repositories/forum_repository.dart';
import 'package:gearguard/repositories/guide_repository.dart';
import 'package:gearguard/repositories/maintenance_repository.dart';
import 'package:gearguard/repositories/user_repository.dart';
import 'package:gearguard/routing/app_router.dart';
import 'package:gearguard/services/startup_service.dart';
import 'package:gearguard/services/strava_service.dart';
import 'package:gearguard/services/theme_provider.dart';
import 'package:gearguard/view_models/add_bike_viewmodel.dart';
import 'package:gearguard/view_models/add_component_viewmodel.dart';
import 'package:gearguard/view_models/add_maintenance_viewmodel.dart';
import 'package:gearguard/view_models/change_password_viewmodel.dart';
import 'package:gearguard/view_models/create_post_viewmodel.dart';
import 'package:gearguard/view_models/forgot_password_viewmodel.dart';
import 'package:gearguard/view_models/forum_viewmodel.dart';
import 'package:gearguard/view_models/guide_viewmodel.dart';
import 'package:gearguard/view_models/guides_viewmodel.dart';
import 'package:gearguard/view_models/home_viewmodel.dart';
import 'package:gearguard/view_models/post_detail_viewmodel.dart';
import 'package:gearguard/view_models/sign_in_viewmodel.dart';
import 'package:gearguard/view_models/profile_edit_viewmodel.dart';
import 'package:gearguard/view_models/profile_viewmodel.dart';
import 'package:gearguard/view_models/sign_up_viewmodel.dart';
import 'package:gearguard/view_models/settings_viewmodel.dart';
import 'package:gearguard/view_models/view_bike_viewmodel.dart';

/// Main app method
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize repositories
  final userRepository = UserRepository();
  final bikeRepository = BikeRepository();
  final maintenanceRepository = MaintenanceRepository();
  final forumRepository = ForumRepository();
  final guideRepository = GuideRepository();

  // Initialize services
  final stravaClient = StravaClient(clientId: clientId, secret: secret);
  final stravaService = StravaService(stravaClient);
  final startupService = StartupService(
      stravaService: stravaService,
      userRepository: userRepository,
      bikeRepository: bikeRepository);
  final authService = AuthService(
      userRepository: userRepository,
      stravaService: stravaService,
      startupService: startupService);

  // Initialize viewmodels
  final homeViewmodel =
      HomeViewmodel(authService: authService, bikeRepository: bikeRepository);
  final profileViewmodel = ProfileViewmodel(
      authService: authService,
      bikeRepository: bikeRepository,
      maintenanceRepository: maintenanceRepository);
  final addBikeViewmodel = AddBikeViewmodel(
      authService: authService,
      bikeRepository: bikeRepository,
      stravaService: stravaService);
  final viewBikeViewmodel = ViewBikeViewmodel(
      authService: authService,
      bikeRepository: bikeRepository,
      stravaService: stravaService);
  final addComponentViewmodel = AddComponentViewmodel(
      authService: authService, bikeRepository: bikeRepository);
  final addMaintenanceViewmodel = AddMaintenanceViewmodel(
      authService: authService, bikeRepository: bikeRepository);
  final settingsViewmodel = SettingsViewmodel(
      supportedLocales: [const Locale('en'), const Locale('sv')],
      authService: authService,
      stravaService: stravaService);
  final forumViewmodel = ForumViewmodel(
      forumRepository: forumRepository,
      userRepository: userRepository,
      authService: authService);
  final postDetailViewmodel = PostDetailViewmodel(
      forumRepository: forumRepository,
      userRepository: userRepository,
      authService: authService);
  final createPostViewmodel = CreatePostViewmodel(
      forumRepository: forumRepository, authService: authService);
  final guidesViewmodel = GuidesViewmodel(guideRepository: guideRepository);
  final guideViewmodel = GuideViewmodel(guideRepository: guideRepository);
  final signUpViewmodel = SignUpViewmodel(authService: authService);
  final signInViewmodel = SignInViewmodel(authService: authService);
  final forgotPasswordViewmodel =
      ForgotPasswordViewmodel(authService: authService);
  final changePasswordViewmodel =
      ChangePasswordViewmodel(authService: authService);
  final profileEditViewmodel = ProfileEditViewmodel(authService: authService);

  FirebaseAuth.instance.authStateChanges().listen((User? user) {
    AppRouter.router.refresh();
  });

  // Start the application with Provider for dependency injection
  runApp(
    MultiProvider(
      providers: [
        Provider<StartupService>.value(value: startupService),
        ChangeNotifierProvider.value(value: authService),
        ChangeNotifierProvider.value(value: signUpViewmodel),
        ChangeNotifierProvider.value(value: profileEditViewmodel),
        ChangeNotifierProvider.value(value: signInViewmodel),
        ChangeNotifierProvider.value(value: homeViewmodel),
        ChangeNotifierProvider.value(value: forumViewmodel),
        ChangeNotifierProvider.value(value: createPostViewmodel),
        ChangeNotifierProvider.value(value: postDetailViewmodel),
        ChangeNotifierProvider.value(value: guidesViewmodel),
        ChangeNotifierProvider.value(value: guideViewmodel),
        ChangeNotifierProvider.value(value: profileViewmodel),
        ChangeNotifierProvider.value(value: addBikeViewmodel),
        ChangeNotifierProvider.value(value: viewBikeViewmodel),
        ChangeNotifierProvider.value(value: addComponentViewmodel),
        ChangeNotifierProvider.value(value: addMaintenanceViewmodel),
        ChangeNotifierProvider.value(value: settingsViewmodel),
        ChangeNotifierProvider.value(value: forgotPasswordViewmodel),
        ChangeNotifierProvider.value(value: changePasswordViewmodel),
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
      ],
      child: MyApp(),
    ),
  );
}

/// Root widget of the application
/// Handles theme configuration and localization setup
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, SettingsViewmodel>(
      builder: (context, themeProvider, settingsViewmodel, child) {
        return MaterialApp.router(
          routerConfig: AppRouter.router,
          title: 'GearGuard',
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: settingsViewmodel.supportedLocales,
          locale: settingsViewmodel.currentLocale,
          debugShowCheckedModeBanner: false,
          theme: themeProvider.lightTheme,
          darkTheme: themeProvider.darkTheme,
          themeMode: themeProvider.themeMode,
        );
      },
    );
  }
}
