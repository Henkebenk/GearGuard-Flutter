import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:gearguard/views/widgets/bike_card_carousel.dart';
import 'package:provider/provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: Text(AppLocalizations.of(context)!.home),
      // ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(
                    left: 2, top: 32, right: 16, bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      height: 56,
                      'assets/icons/gearguard_chain.svg',
                      colorFilter: ColorFilter.mode(
                          Theme.of(context).colorScheme.secondary,
                          BlendMode.srcIn),
                    ),
                    SizedBox(
                      width: 4,
                    ),
                    Consumer<AuthService>(
                        builder: (context, authService, child) {
                      final user = authService.currentUser;
                      String? userFirstName = user!.displayName?.split(" ")[0];
                      return Text(
                          style: TextStyle(
                            fontSize: 24,
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                          (userFirstName != '' || userFirstName != null)
                              ? ("${greeting(context)},\n$userFirstName!")
                              : "Bye");
                    }),
                  ],
                ),
              ),
              BikeCardCarousel(),
            ],
          ),
        ),
      ),
    );
  }

  String greeting(context) {
    var hour = DateTime.now().hour;
    if (hour < 12) {
      return AppLocalizations.of(context)!.greetings_morning;
    }
    if (hour < 17) {
      return AppLocalizations.of(context)!.greetings_afternoon;
    }
    return AppLocalizations.of(context)!.greetings_evening;
  }
}
