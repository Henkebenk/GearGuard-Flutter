// main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:gearguard/routing/app_router.dart';
import 'package:gearguard/services/theme_provider.dart';
import 'package:gearguard/view_models/settings_viewmodel.dart';
import 'firebase_options.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'view_models/bike_view_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Makes sends in authService to BikeViewModel to listen for user updates
  final authService = AuthService();
  final bikeViewModel = BikeViewModel(authService);

  FirebaseAuth.instance.authStateChanges().listen((User? user) {
    AppRouter.router.refresh();
  });

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authService),
        ChangeNotifierProvider.value(value: bikeViewModel),
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => SettingsViewModel([const Locale('en'), const Locale('sv')])),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
   return Consumer2<ThemeProvider, SettingsViewModel>(
      builder: (context, themeProvider, settingsViewModel, child) {
        return MaterialApp.router(
          routerConfig: AppRouter.router,
          title: 'GearGuard',
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: settingsViewModel.supportedLocales,
          locale: settingsViewModel.currentLocale,
          debugShowCheckedModeBanner: false,
          theme: themeProvider.lightTheme,
          darkTheme: themeProvider.darkTheme,
          themeMode: themeProvider.themeMode,
        );
      },
    );
  }
}
