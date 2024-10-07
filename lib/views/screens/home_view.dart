import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gearguard/view_models/home_viewmodel.dart';
import 'package:gearguard/views/widgets/bike_card_carousel.dart';
import 'package:provider/provider.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              BikeCardCarousel(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, top: 32, right: 16, bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildLogo(context),
          SizedBox(width: 4),
          _buildGreeting(context),
        ],
      ),
    );
  }

  Widget _buildLogo(BuildContext context) {
    return SvgPicture.asset(
      height: 56,
      'assets/icons/gearguard_chain.svg',
      colorFilter: ColorFilter.mode(
        Theme.of(context).colorScheme.secondary,
        BlendMode.srcIn,
      ),
    );
  }

  Widget _buildGreeting(BuildContext context) {
    return Consumer<HomeViewmodel>(
      builder: (context, homeViewModel, child) {
        final user = homeViewModel.user;
        if (user == null) return Text("ERROR");

        String? userFirstName = user.displayName?.split(" ")[0];
        return Text(
          _getGreetingText(context, userFirstName),
          style: TextStyle(
            fontSize: 24,
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        );
      },
    );
  }

  String _getGreetingText(BuildContext context, String? userFirstName) {
    if (userFirstName == null || userFirstName.isEmpty) return "Hello!";
    return "${_greeting(context)},\n$userFirstName!";
  }

  String _greeting(BuildContext context) {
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