// main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:gearguard/routes/app_router.dart';
import 'firebase_options.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'features/bike_management/view_models/bike_view_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gearguard/services/firebase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseAuth.instance.authStateChanges().listen((User? user) {
    AppRouter.router.refresh();
  });

  runApp(
    MultiProvider(
       providers: [
        ChangeNotifierProvider(create: (context) => AuthService()),
        Provider<FirebaseService>(create: (context) => FirebaseService()),
        ChangeNotifierProxyProvider<AuthService, BikeViewModel>(
          create: (context) => BikeViewModel(null),
          update: (context, auth, previous) => BikeViewModel(auth.currentUser?.uid),
        ),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: AppRouter.router,
      title: 'GearGuard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
        ),
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
    );
  }
}

























//Old main------------------------------------------------------------

// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:gearguard/view_model/bike_view_model.dart';
// import 'package:gearguard/view_model/auth_view_model.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';
// import 'package:go_router/go_router.dart';
// import 'package:gearguard/service/app_router.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );

//   // Listen for Auth changes and .refresh the GoRouter [router]
//   GoRouter router = RoutingService().router;
//   FirebaseAuth.instance.authStateChanges().listen((User? user) {
//     router.refresh();
//   });

//   runApp(
//     MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (context) => AuthViewModel()),
//         ChangeNotifierProvider(create: (context) => BikeViewModel()),
//       ],
//       child: MyApp(router: router),
//     ),
//   );
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key, required this.router});
//   final GoRouter router;

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp.router(
//       routerConfig: router,
//       debugShowCheckedModeBanner: false,
//       // theme: ThemeData(
//       //   colorScheme: const ColorScheme.dark(),
//       // ),
//     );
//   }
// }
