import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// A widget for navigating between the pages,
/// Is built only once and is persistent thanks to shellroutes
class BottomNavigationBarScaffold extends StatefulWidget {
  final StatefulNavigationShell child;

  const BottomNavigationBarScaffold({
    super.key,
    required this.child,
  });

  @override
  State<BottomNavigationBarScaffold> createState() =>
      _BottomNavigationBarScaffoldState();
}

class _BottomNavigationBarScaffoldState
    extends State<BottomNavigationBarScaffold> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: widget.child),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle: WidgetStateProperty.resolveWith((state) {
            if (state.contains(WidgetState.selected)) {
              return TextStyle(
                // color: Theme.of(context).colorScheme.onSurface,
                color: const Color.fromARGB(255, 108, 119, 107),
                fontWeight: FontWeight.bold,
              );
            }
            return TextStyle(
              // color: Theme.of(context).colorScheme.onSurface,
              color: const Color.fromARGB(255, 108, 119, 107),
              fontWeight: FontWeight.bold,
            );
          }),
        ),
        child: NavigationBar(
          // labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
          height: 64,
          selectedIndex: widget.child.currentIndex,
          onDestinationSelected: (index) {
            widget.child.goBranch(
              index,
              initialLocation: index == widget.child.currentIndex,
            );
            setState(() {});
          },
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.home),
              label: AppLocalizations.of(context)!.home,
            ),
            NavigationDestination(
              icon: Icon(Icons.forum),
              label: AppLocalizations.of(context)!.forum,
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book),
              label: AppLocalizations.of(context)!.guide,
            ),
            NavigationDestination(
              icon: SvgPicture.asset(
                'assets/icons/helmet.svg',
                height: 24,
                colorFilter: ColorFilter.mode(
                  Theme.of(context).colorScheme.onSurfaceVariant,
                  BlendMode.srcIn,
                ),
              ),
              selectedIcon: SvgPicture.asset(
                'assets/icons/helmet.svg',
                height: 24,
                colorFilter: ColorFilter.mode(
                  Theme.of(context).colorScheme.onSecondaryContainer,
                  BlendMode.srcIn,
                ),
              ),
              label: AppLocalizations.of(context)!.profile,
            ),
          ],
        ),
      ),
    );
  }
}
