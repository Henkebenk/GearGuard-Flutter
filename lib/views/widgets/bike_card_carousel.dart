import 'package:flutter/material.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:gearguard/view_models/home_viewmodel.dart';
import 'package:gearguard/views/widgets/bike_card_large.dart';
import 'package:provider/provider.dart';

/// A widget for displaying bike cards in a carousel
class BikeCardCarousel extends StatefulWidget {
  const BikeCardCarousel({super.key});

  @override
  State<BikeCardCarousel> createState() => _BikeCardCarouselState();
}

class _BikeCardCarouselState extends State<BikeCardCarousel> {
  int position = 0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: Consumer<HomeViewmodel>(builder: (context, homeViewModel, child) {
        List<BikeModel> bikes = homeViewModel.bikes;
        return Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AspectRatio(
              aspectRatio: 4 / 5,
              child: PageView.builder(
                onPageChanged: (pageposition) {
                  setState(() {
                    position = pageposition;
                  });
                },
                itemCount: bikes.length,
                itemBuilder: (context, pagePosition) {
                  return Padding(
                    padding: EdgeInsets.all(16),
                    child: BikeCardLarge(
                      bike: bikes[pagePosition],
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              height: 8,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < bikes.length; i++) ...[
                  indicatorCircle(i),
                  if (i < bikes.length - 1) const SizedBox(width: 8),
                ]
              ],
            )
          ],
        );
      }),
    );
  }

  /// bottom card indicators
  Widget indicatorCircle(int p) {
    return Container(
      height: 8,
      width: 8,
      decoration: BoxDecoration(
          color: position == p
              ? Theme.of(context).colorScheme.secondary
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: const BorderRadius.all(Radius.circular(24))),
    );
  }
}
