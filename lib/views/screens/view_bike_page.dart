import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:gearguard/models/component_model.dart';
import 'package:gearguard/view_models/bike_view_model.dart';
import 'package:gearguard/views/widgets/detail_tile.dart';
import 'package:gearguard/views/widgets/text_divider.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ViewBikePage extends StatelessWidget {
  final String? bikeId;

  ViewBikePage({required this.bikeId});

  @override
  Widget build(BuildContext context) {
    final bikeViewModel = Provider.of<BikeViewModel>(context, listen: false);
    final currentBike = bikeViewModel.currentBike;

    // Test data
    final List<ComponentModel> components = [
      ComponentModel(
        componentId: 123,
        bikeId: currentBike.bikeId,
        userId: currentBike.userId,
        brand: "Shimano",
        model: "Deore XT",
        category: "derailleur",
        mileage: 120,
        createdAt: DateTime.now(),
        lastUpdate: DateTime.now(),
      ),
      ComponentModel(
        componentId: 1234,
        bikeId: currentBike.bikeId,
        userId: currentBike.userId,
        brand: "Rockshox",
        model: "Judy silver",
        category: "fork",
        mileage: 80,
        createdAt: DateTime.now(),
        lastUpdate: DateTime.now(),
      ),
      ComponentModel(
        componentId: 12345,
        bikeId: currentBike.bikeId,
        userId: currentBike.userId,
        brand: "Shimano",
        model: "XT 1x12 speed",
        category: "chain",
        mileage: 20,
        createdAt: DateTime.now(),
        lastUpdate: DateTime.now(),
      ),
      ComponentModel(
        componentId: 123456,
        bikeId: currentBike.bikeId,
        userId: currentBike.userId,
        brand: "Crankbrothers",
        model: "Stamp 2",
        category: "pedals",
        mileage: 50,
        createdAt: DateTime.now(),
        lastUpdate: DateTime.now(),
      ),
      ComponentModel(
        componentId: 1234567,
        bikeId: currentBike.bikeId,
        userId: currentBike.userId,
        brand: "Maxxis",
        model: "Rekon+",
        category: "tire",
        mileage: 70,
        createdAt: DateTime.now(),
        lastUpdate: DateTime.now(),
      ),
      ComponentModel(
        componentId: 12345678,
        bikeId: currentBike.bikeId,
        userId: currentBike.userId,
        brand: "Shimano",
        model: "BR-mt400",
        category: "brake-pad",
        mileage: 120,
        createdAt: DateTime.now(),
        lastUpdate: DateTime.now(),
      ),
      ComponentModel(
        componentId: 123456789,
        bikeId: currentBike.bikeId,
        userId: currentBike.userId,
        brand: "Shimano",
        model: "BL-mt400",
        category: "brake-lever",
        mileage: 130,
        createdAt: DateTime.now(),
        lastUpdate: DateTime.now(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text("${currentBike.brand} ${currentBike.model}"),
        leading: IconButton(
          onPressed: () {
            context.go('/profile');
          },
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () {
              context.go('/edit');
            },
          ),
          IconButton(
            icon: Icon(Icons.delete),
            onPressed: () {
              context.go('/edit');
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child:
                          CachedNetworkImage(imageUrl: currentBike.imageUrl!),
                    ),
                    SizedBox(
                      height: 16,
                    ),
                    TextDivider(
                      text: "Components",
                      leftDiv: false,
                    ),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 5 / 4,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: components.length + 1,
                      itemBuilder: (context, index) {
                        if (index != components.length) {
                          return Card(
                            elevation: 4,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                children: [
                                  SvgPicture.asset(
                                    'assets/icons/${components[index].category}.svg',
                                    height: 32,
                                    colorFilter: ColorFilter.mode(
                                      Theme.of(context).colorScheme.onSurface,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                  Text(
                                    overflow: TextOverflow.ellipsis,
                                    '${components[index].brand} ${components[index].model}',
                                  ),
                                  Text(
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .secondary),
                                    overflow: TextOverflow.ellipsis,
                                    '${components[index].mileage}km left',
                                  ),
                                ],
                              ),
                            ),
                          );
                        } else {
                          return GestureDetector(
                            onTap: () => context.go('/add-bike'),
                            child: Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24.0),
                              ),
                              elevation: 3,
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainer,
                              child: Icon(
                                Icons.add_circle_outline,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                    SizedBox(
                      height: 16,
                    ),
                    TextDivider(
                      text: "Details",
                      leftDiv: false,
                    ),
                    DetailTile(type: 'Brand', detail: currentBike.brand),
                    DetailTile(type: 'Model', detail: currentBike.model),
                    DetailTile(
                        type: 'Year model',
                        detail: currentBike.year.toString()),
                    DetailTile(type: 'Type', detail: currentBike.type),
                    DetailTile(
                        type: 'Mileage',
                        detail: currentBike.mileage.toString()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
