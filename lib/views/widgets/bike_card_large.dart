import 'package:flutter/material.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:cached_network_image/cached_network_image.dart';

class BikeCardLarge extends StatelessWidget {
  final BikeModel bike;
  BikeCardLarge({required this.bike});

  @override
  Widget build(BuildContext context) {
    return Card(
        margin: EdgeInsets.all(0),
        elevation: 4,
        semanticContainer: true,
        clipBehavior: Clip.antiAliasWithSaveLayer,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.all(0),
              child: ClipRRect(
                borderRadius: BorderRadius.only(topRight: Radius.circular(24), topLeft: Radius.circular(24)),
                child: CachedNetworkImage(
                  imageUrl: bike.imageUrl!,
                  fit: BoxFit.cover,
                  progressIndicatorBuilder: (context, url, downloadProgress) =>
                      Center(
                    child: CircularProgressIndicator(
                        value: downloadProgress.progress),
                  ),
                  errorWidget: (context, url, error) => Center(
                    child: Icon(Icons.error),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left:16, right:16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${bike.brand} ${bike.model}",
                    style: TextStyle(
                      fontSize: 24.0,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    "${bike.mileage}km",
                    style: TextStyle(
                      fontSize: 20.0,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        )

        // Stack(
        //   children: [
        //     SizedBox.expand(
        //       child: CachedNetworkImage(
        //           imageUrl: bike.imageUrl!,
        //           fit: BoxFit.cover,
        //           progressIndicatorBuilder: (context, url, downloadProgress) =>
        //               Center(
        //                 child: CircularProgressIndicator(
        //                     value: downloadProgress.progress),
        //               ),
        //           errorWidget: (context, url, error) => Center(
        //                 child: Icon(Icons.error),
        //               ),
        //           colorBlendMode: BlendMode.darken,
        //           color: Colors.black.withOpacity(0.3)),
        //     ),
        //     Positioned(
        //       top: 8,
        //       left: 8,
        //       child: Container(
        //         padding: const EdgeInsets.only(left:8),
        //         decoration: BoxDecoration(
        //             // color: Theme.of(context)
        //             //     .colorScheme
        //             //     .surfaceContainer
        //             //     .withOpacity(0.8),
        //             borderRadius: BorderRadius.circular(16)),
        //         child: Column(
        //           crossAxisAlignment: CrossAxisAlignment.start,
        //           children: [
        //             Text(
        //               "${bike.brand} ${bike.model}",
        //               style: TextStyle(
        //                 fontSize: 24.0,
        //                 fontWeight: FontWeight.w500,
        //                 color: Theme.of(context).colorScheme.onSurface,
        //               ),
        //             ),
        //             Text(
        //               "${bike.mileage}km",
        //               style: TextStyle(
        //                 fontSize: 20.0,
        //                 color: Theme.of(context).colorScheme.onSurfaceVariant,
        //               ),
        //             ),
        //           ],
        //         ),
        //       ),
        //     ),
        //   ],
        // ),
        );
  }
}
