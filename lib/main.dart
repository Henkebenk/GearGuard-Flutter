import 'package:english_words/english_words.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/services.dart';
import './pages/home.dart';
import './pages/user.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
    ));
    return ChangeNotifierProvider(
      create: (context) => MyAppState(),
      child: MaterialApp(
        title: 'GearGuard',
        theme: ThemeData(
          scaffoldBackgroundColor: const Color(0xFF323232),
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFa2e4b2)),
          useMaterial3: true,
          fontFamily: 'Montserrat',
          splashFactory: NoSplash.splashFactory,
          cardTheme: const CardTheme(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(24),
              ),
            ),
          ),
        ),
        home: MyHomePage(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class MyAppState extends ChangeNotifier {
  var current = WordPair.random();

  void getNext() {
    current = WordPair.random();
    notifyListeners();
  }

  var favorites = <WordPair>[];

  void toggleFavorite() {
    if (favorites.contains(current)) {
      favorites.remove(current);
    } else {
      favorites.add(current);
    }
    notifyListeners();
  }
}

class MyHomePage extends StatefulWidget {
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  var selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    Widget page;
    switch (selectedIndex) {
      case 0:
        page = HomePage();
      case 1:
        page = Placeholder();
      case 2:
        page = Placeholder();
      case 3:
        page = UserPage();
      default:
        throw UnimplementedError('no widget for $selectedIndex');
    }

    return LayoutBuilder(builder: (context, constraints) {
      return Scaffold(
        body: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: page,
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
                topRight: Radius.circular(24), topLeft: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                  color: Color(0xFF323232), spreadRadius: 6, blurRadius: 10),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24.0),
              topRight: Radius.circular(24.0),
            ),
            child: NavigationBar(
              backgroundColor: const Color(0xFF4b4b4b),
              labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
              destinations: <Widget>[
                NavigationDestination(
                  selectedIcon: navigationBarIconButton('home', 0xFFFFFFFF),
                  icon: navigationBarIconButton('home', 0xff9a9a9a),
                  label: 'Home',
                ),
                NavigationDestination(
                  selectedIcon: navigationBarIconButton('guide', 0xFFFFFFFF),
                  icon: navigationBarIconButton('guide', 0xff9a9a9a),
                  label: 'Guide',
                ),
                NavigationDestination(
                  selectedIcon: navigationBarIconButton('forum', 0xFFFFFFFF),
                  icon: navigationBarIconButton('forum', 0xff9a9a9a),
                  label: 'Forum',
                ),
                NavigationDestination(
                  selectedIcon: navigationBarIconButton('user', 0xFFFFFFFF),
                  icon: navigationBarIconButton('user', 0xff9a9a9a),
                  label: 'User',
                ),
              ],
              selectedIndex: selectedIndex,
              indicatorShape: CircleBorder(),
              indicatorColor: Colors.transparent,
              onDestinationSelected: (value) {
                setState(() {
                  selectedIndex = value;
                });
              },
            ),
          ),
        ),
      );
    });
  }

  SvgPicture navigationBarIconButton(iconName, iconColor) {
    return SvgPicture.asset(
      'assets/icons/$iconName.svg',
      width: 32,
      height: 32,
      colorFilter: ColorFilter.mode(
        Color(iconColor),
        BlendMode.srcIn,
      ),
    );
  }
}
