import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gearguard/models/bike_model.dart';

class BikeCardSmall extends StatelessWidget {
  final BikeModel bike;

  const BikeCardSmall({
    required this.bike,
  });

  @override
  Widget build(BuildContext context) {
    if (bike.imageUrl != null) {
      return Card(
        elevation: 4,
        semanticContainer: true,
        clipBehavior: Clip.antiAliasWithSaveLayer,
        child: AspectRatio(
          aspectRatio: 3 / 2,
          child: CachedNetworkImage(
            imageUrl: bike.imageUrl!,
            fit: BoxFit.cover,
            progressIndicatorBuilder: (context, url, downloadProgress) =>
                Center(
              child:
                  CircularProgressIndicator(value: downloadProgress.progress),
            ),
            errorWidget: (context, url, error) => Center(
              child: Icon(Icons.error),
            ),
          ),
        ),
      );
    } else {
      return Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0),
        ),
        elevation: 4,
        semanticContainer: true,
        clipBehavior: Clip.antiAliasWithSaveLayer,
        child: Center(child: Text("No bike image!!!")),
      );
    }
  }
}
