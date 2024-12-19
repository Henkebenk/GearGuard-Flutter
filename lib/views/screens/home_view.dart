import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:gearguard/view_models/home_viewmodel.dart';
import 'package:gearguard/views/widgets/bike_card_carousel.dart';
import 'package:provider/provider.dart';

/// A view for displaying the users bike in a carousel,
/// Also displays a welcome message
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Consumer<HomeViewmodel>(
            builder: (context, viewmodel, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHomeContent(context),
                  viewmodel.bikes.isNotEmpty
                      ? BikeCardCarousel()
                      : _buildNoBikeMessage(context)
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// Message indicating that the user has no bikes added to their profile
  Widget _buildNoBikeMessage(BuildContext context) {
    return Center(
      child: Column(
        children: [
          SizedBox(
            height: 64,
          ),
          SvgPicture.asset(
            height: 56,
            'assets/icons/empty.svg',
            colorFilter: ColorFilter.mode(
              Theme.of(context).colorScheme.secondary,
              BlendMode.srcIn,
            ),
          ),
          SizedBox(
            height: 32,
          ),
          Text(
            AppLocalizations.of(context)!.bikes_not_found,
            style: TextStyle(
              fontSize: 24,
            ),
          ),
          SizedBox(
            height: 16,
          ),
          Directionality(
            textDirection: TextDirection.rtl,
            child: ElevatedButton.icon(
              onPressed: () => context.go('/profile'),
              label: Text(AppLocalizations.of(context)!.go_to_profile),
              icon: Icon(Icons.arrow_back),
            ),
          )
        ],
      ),
    );
  }

  /// Builds the main content of the Home view
  Widget _buildHomeContent(BuildContext context) {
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

  /// Builds the GearGuard logo
  Widget _buildLogo(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 8),
      child: SvgPicture.asset(
        height: 56,
        'assets/icons/gearguard_chain.svg',
        colorFilter: ColorFilter.mode(
          Theme.of(context).colorScheme.secondary,
          BlendMode.srcIn,
        ),
      ),
    );
  }

  /// Builds the greeting message
  Widget _buildGreeting(BuildContext context) {
    return Consumer<HomeViewmodel>(
      builder: (context, homeViewModel, child) {
        final user = homeViewModel.user;
        if (user == null) return Text("•••");

        String? userFirstName = user.displayName?.split(" ")[0];
        return Text(
          "${_greeting(context)},\n$userFirstName!",
          style: TextStyle(
            fontSize: 24,
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        );
      },
    );
  }

  /// Returns the appropriate Localized greeting prefix based on time of day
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
