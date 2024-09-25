import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:cached_network_image/cached_network_image.dart';

class BikeCardLarge extends StatelessWidget {
  final BikeModel bike;
  BikeCardLarge({required this.bike});

  @override
  Widget build(BuildContext context) {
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
                padding: const EdgeInsets.all(8.0),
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
                              color: const Color.fromARGB(255, 209, 209, 209)),
                        ),
                      ],
                    ),
                  ],
                ),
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
                        SizedBox(width: 16),
                        MaintenanceIconButton(
                            iconName: 'chain', maintenanceProg: 95),
                        SizedBox(width: 16),
                        MaintenanceIconButton(
                            iconName: 'fork', maintenanceProg: 72),
                        SizedBox(width: 16),
                        MaintenanceIconButton(
                            iconName: 'derailleur', maintenanceProg: 60),
                        SizedBox(width: 16),
                        MaintenanceIconButton(
                            iconName: 'pedals', maintenanceProg: 55),
                        SizedBox(width: 16),
                        MaintenanceIconButton(
                            iconName: 'tire', maintenanceProg: 30),
                        SizedBox(width: 16),
                        MaintenanceIconButton(
                            iconName: 'brake-pad', maintenanceProg: 25),
                        SizedBox(width: 16),
                        MaintenanceIconButton(
                            iconName: 'brake-lever', maintenanceProg: 25),
                        SizedBox(width: 16),
                      ],
                    ),
                  ),
                ),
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
  const MaintenanceIconButton({
    super.key,
    required this.iconName,
    required this.maintenanceProg,
  });

  final dynamic iconName;
  final int maintenanceProg;

  @override
  Widget build(BuildContext context) {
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
              value: maintenanceProg / 100,
              semanticsLabel: 'Circular progress indicator',
              color: (maintenanceProg > 80)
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
                'assets/icons/$iconName.svg',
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
          // if (maintenanceProg > 90)
          //   Positioned(
          //     top: 0,
          //     right: 0,
          //     child: Container(
          //       decoration: BoxDecoration(
          //         borderRadius: BorderRadius.circular(24),
          //         color: const Color.fromARGB(255, 209, 103, 95),
          //       ),
          //       width: 20,
          //       height: 20,
          //       child: Center(
          //         child: Text(
          //           "!",
          //           style: TextStyle(
          //             fontSize: 16,
          //               height: 1.2,
          //               color: Colors.white,
          //               fontWeight: FontWeight.w800),
          //         ),
          //       ),
          //     ),
          //   )
        ],
      ),
    );
  }
}
