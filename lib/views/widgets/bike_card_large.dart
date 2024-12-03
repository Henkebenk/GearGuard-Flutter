import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:gearguard/models/component_model.dart';
import 'package:go_router/go_router.dart';

class BikeCardLarge extends StatelessWidget {
  final BikeModel bike;
  BikeCardLarge({required this.bike});

  @override
  Widget build(BuildContext context) {
    bike.components.sort((b, a) =>
        ((bike.mileage - a.lastService) / a.serviceInterval)
            .compareTo((bike.mileage - b.lastService) / b.serviceInterval));

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 4,
                offset: Offset(0, 5),
              ),
            ],
          ),
          width: double.maxFinite,
          height: double.maxFinite,
          child: ClipRRect(
            clipBehavior: Clip.antiAliasWithSaveLayer,
            borderRadius: BorderRadius.circular(24),
            child: (bike.imageUrl != null)
                ? CachedNetworkImage(
                    imageUrl: bike.imageUrl!,
                    fit: BoxFit.cover,
                    progressIndicatorBuilder:
                        (context, url, downloadProgress) => Center(
                      child: CircularProgressIndicator(
                          value: downloadProgress.progress),
                    ),
                    errorWidget: (context, url, error) => Center(
                      child: Icon(Icons.error),
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(Icons.error),
                      Text("Image not found"),
                    ],
                  ),
          ),
        ),
        Container(
          clipBehavior: Clip.antiAliasWithSaveLayer,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(23),
            gradient: LinearGradient(
              colors: [const Color.fromARGB(212, 0, 0, 0), Colors.transparent],
              stops: [0.1, 0.4],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 8, right: 8),
                child: Row(
                  // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${bike.brand} ${bike.model}",
                            style: TextStyle(
                              fontSize: 24.0,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          Row(
                            children: [
                              SvgPicture.asset(
                                height: 20,
                                'assets/icons/distance.svg',
                                colorFilter: ColorFilter.mode(
                                    const Color.fromARGB(255, 209, 209, 209),
                                    BlendMode.srcIn),
                              ),
                              SizedBox(
                                width: 4,
                              ),
                              Text(
                                "${bike.mileage}km",
                                style: TextStyle(
                                    fontSize: 20.0,
                                    fontWeight: FontWeight.w500,
                                    color: const Color.fromARGB(
                                        255, 209, 209, 209)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Spacer(),
                    TextButton(
                      onPressed: () => context.go('/profile/bike/${bike.id}'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(125, 0, 0, 0),
                      ),
                      child: Icon(
                        Icons.chevron_right,
                        color: Colors.white,
                      ),
                    )
                  ],
                ),
              ),
              if (bike.components.isNotEmpty)
                Column(
                  children: [
                    SizedBox(
                      height: 8,
                    ),
                    ShaderMask(
                      shaderCallback: (Rect bounds) {
                        return LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            const Color.fromARGB(100, 0, 0, 0),
                            Colors.white,
                            Colors.white,
                            const Color.fromARGB(100, 0, 0, 0),
                          ],
                          stops: [0.0, 0.05, 0.95, 1.0],
                        ).createShader(bounds);
                      },
                      blendMode: BlendMode.dstIn,
                      child: SizedBox(
                        height: 64,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              SizedBox(
                                width: 8,
                              ),
                              Row(
                                children: bike.components
                                    .map((component) => Row(
                                          children: [
                                            SizedBox(
                                              width: 8,
                                            ),
                                            MaintenanceIconButton(
                                              component: component,
                                              bikeMileage: bike.mileage,
                                            ),
                                            SizedBox(
                                              width: 8,
                                            ),
                                          ],
                                        ))
                                    .toList(),
                              ),
                              SizedBox(
                                width: 8,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }
}

class MaintenanceIconButton extends StatelessWidget {
  const MaintenanceIconButton(
      {super.key, required this.component, required this.bikeMileage});
  final ComponentModel component;
  final int bikeMileage;

  @override
  Widget build(BuildContext context) {
    final double wear =
        (bikeMileage - component.lastService) / component.serviceInterval;

    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.transparent, width: 1.5),
        shape: BoxShape.circle,
      ),
      child: Stack(
        children: [
          SizedBox(
            height: 64,
            width: 64,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              value: wear,
              semanticsLabel: 'Circular progress indicator',
              color: (wear > 0.8)
                  ? const Color.fromARGB(255, 233, 113, 104)
                  : Color(0xffe0e4db),
              backgroundColor:
                  const Color.fromARGB(255, 155, 155, 155).withOpacity(0.5),
            ),
          ),
          Center(
            child: IconButton.filled(
              onPressed: null,
              icon: SvgPicture.asset(
                'assets/icons/component_categories/${component.category.name}.svg',
                width: 32,
                height: 32,
                colorFilter: ColorFilter.mode(
                  Color(0xffe0e4db),
                  BlendMode.srcIn,
                ),
              ),
              iconSize: 42,
              style: IconButton.styleFrom(
                // backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
                padding: const EdgeInsets.all(8),
                // disabledBackgroundColor: Theme.of(context).colorScheme.surfaceContainer,
                disabledBackgroundColor: Colors.transparent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
