import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:gearguard/models/component_model.dart';
import 'package:gearguard/view_models/view_bike_viewmodel.dart';
import 'package:gearguard/views/widgets/detail_tile.dart';
import 'package:gearguard/views/widgets/text_divider.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ViewBikeView extends StatelessWidget {
  final String bikeId;

  ViewBikeView({required this.bikeId});

  @override
  Widget build(BuildContext context) {
    // Test data
    final List<ComponentModel> components = [
      ComponentModel(
        componentId: 123,
        bikeId: '12345',
        userId: '54321',
        brand: "Shimano",
        model: "Deore XT",
        category: "derailleur",
        mileage: 120,
        createdAt: DateTime.now(),
        lastUpdate: DateTime.now(),
      ),
      ComponentModel(
        componentId: 1234,
        bikeId: '12345',
        userId: '54321',
        brand: "Rockshox",
        model: "Judy silver",
        category: "fork",
        mileage: 80,
        createdAt: DateTime.now(),
        lastUpdate: DateTime.now(),
      ),
      ComponentModel(
        componentId: 12345,
        bikeId: '12345',
        userId: '54321',
        brand: "Shimano",
        model: "XT 1x12 speed",
        category: "chain",
        mileage: 20,
        createdAt: DateTime.now(),
        lastUpdate: DateTime.now(),
      ),
      ComponentModel(
        componentId: 123456,
        bikeId: '12345',
        userId: '54321',
        brand: "Crankbrothers",
        model: "Stamp 2",
        category: "pedals",
        mileage: 50,
        createdAt: DateTime.now(),
        lastUpdate: DateTime.now(),
      ),
      ComponentModel(
        componentId: 1234567,
        bikeId: '12345',
        userId: '54321',
        brand: "Maxxis",
        model: "Rekon+",
        category: "tire",
        mileage: 70,
        createdAt: DateTime.now(),
        lastUpdate: DateTime.now(),
      ),
      ComponentModel(
        componentId: 12345678,
        bikeId: '12345',
        userId: '54321',
        brand: "Shimano",
        model: "BR-mt400",
        category: "brake-pad",
        mileage: 120,
        createdAt: DateTime.now(),
        lastUpdate: DateTime.now(),
      ),
      ComponentModel(
        componentId: 123456789,
        bikeId: '12345',
        userId: '54321',
        brand: "Shimano",
        model: "BL-mt400",
        category: "brake-lever",
        mileage: 130,
        createdAt: DateTime.now(),
        lastUpdate: DateTime.now(),
      ),
    ];

    return Consumer<ViewBikeViewmodel>(
      builder: (context, viewBikeViewmodel, child) {
        final currentBike = viewBikeViewmodel.getCurrentBike(bikeId);

        if (currentBike == null) {
          // TODO: Implement universal error message
          return Text("ERROR");
        }
        return Scaffold(
          appBar: _buildAppBar(
            context,
            "${currentBike.brand} ${currentBike.model}",
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: _buildViewBikeContent(currentBike, components),
            ),
          ),
        );
      },
    );
  }

  Column _buildViewBikeContent(
      BikeModel currentBike, List<ComponentModel> components) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildBikeImage(currentBike),
              SizedBox(
                height: 16,
              ),
              _buildComponentsSection(components),
              SizedBox(
                height: 16,
              ),
              _buildDetailsSection(currentBike),
            ],
          ),
        ),
      ],
    );
  }

  Column _buildDetailsSection(BikeModel currentBike) {
    return Column(
      children: [
        TextDivider(
          text: "Details",
          leftDiv: false,
        ),
        DetailTile(type: 'Brand', detail: currentBike.brand),
        DetailTile(type: 'Model', detail: currentBike.model),
        DetailTile(type: 'Year model', detail: currentBike.year.toString()),
        DetailTile(type: 'Type', detail: currentBike.type),
        DetailTile(type: 'Mileage', detail: currentBike.mileage.toString()),
      ],
    );
  }

  Column _buildComponentsSection(List<ComponentModel> components) {
    return Column(
      children: [
        TextDivider(
          text: "Components",
          leftDiv: false,
        ),
        _buildComponentGrid(components),
      ],
    );
  }

  GridView _buildComponentGrid(components) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        // childAspectRatio: 5 / 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: components.length + 1,
      itemBuilder: (context, index) {
        if (index != components.length) {
          return _buildSmallBikeCard(context, components[index]);
        } else {
          return _buildSmallAddBikeCard(context);
        }
      },
    );
  }

  GestureDetector _buildSmallAddBikeCard(BuildContext context){
    return GestureDetector(
            onTap: () => context.go('/add-bike'),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.0),
              ),
              elevation: 3,
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: Icon(
                Icons.add_circle_outline,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
          );
  }

  Card _buildSmallBikeCard(BuildContext context,ComponentModel component){
    return Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: SvgPicture.asset(
                      'assets/icons/${component.category}.svg',
                      height: 32,
                      colorFilter: ColorFilter.mode(
                        Theme.of(context).colorScheme.onSurface,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        overflow: TextOverflow.ellipsis,
                        '${component.brand} ${component.model}',
                      ),
                      Text(
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.secondary),
                        overflow: TextOverflow.ellipsis,
                        '${component.mileage}km left',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
  }

  ClipRRect _buildBikeImage(BikeModel currentBike) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: CachedNetworkImage(imageUrl: currentBike.imageUrl!),
    );
  }

  AppBar _buildAppBar(BuildContext context, String title) {
    return AppBar(
      title: Text(title),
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
        Consumer<ViewBikeViewmodel>(
          builder: (context, viewBikeViewmodel, child) {
            return IconButton(
              icon: Icon(Icons.delete),
              onPressed: () {
                viewBikeViewmodel.deleteBike();
                context.go('/profile');
              },
            );
          },
        ),
      ],
    );
  }
}
