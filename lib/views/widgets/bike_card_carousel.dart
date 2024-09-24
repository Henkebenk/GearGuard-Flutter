import 'package:flutter/material.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:gearguard/view_models/bike_view_model.dart';
import 'package:gearguard/views/widgets/bike_card_large.dart';
import 'package:provider/provider.dart';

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
      child: Consumer<BikeViewModel>(builder: (context, bikeViewModel, child) {
        List<BikeModel> bikes = bikeViewModel.bikes;
        return Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: 64,
            ),
            SizedBox(
              height: 400,
              child: PageView.builder(
                onPageChanged: (pageposition) {
                  setState(() {
                    position = pageposition;
                  });
                },
                itemCount: bikes.length,
                itemBuilder: (context, pagePosition) {
                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: BikeCardLarge(bike: bikes[pagePosition]),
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