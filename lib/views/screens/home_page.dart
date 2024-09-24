import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:gearguard/views/widgets/bike_card_carousel.dart';


class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.home),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: BikeCardCarousel(),
        ),
      ),
    );
  }
}
