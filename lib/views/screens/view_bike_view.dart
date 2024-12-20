import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:gearguard/models/component_model.dart';
import 'package:gearguard/view_models/view_bike_viewmodel.dart';
import 'package:gearguard/views/widgets/custom_snack_bar.dart';
import 'package:gearguard/views/widgets/detail_tile.dart';
import 'package:gearguard/views/widgets/text_divider.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// A view for displaying information specific to a users bike
class ViewBikeView extends StatelessWidget {
  final String bikeId;

  ViewBikeView({required this.bikeId});

  @override
  Widget build(BuildContext context) {
    // Test data
    return Consumer<ViewBikeViewmodel>(
      builder: (context, viewModel, child) {
        final currentBike = viewModel.getCurrentBike(bikeId);

        if (currentBike == null) {
          return Text("Bike not found");
        }

        return Scaffold(
          appBar: _buildAppBar(
            context,
            "${currentBike.brand} ${currentBike.model}",
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: _buildViewBikeContent(currentBike, context, viewModel),
            ),
          ),
        );
      },
    );
  }

  /// Builds the main content of the Bike view
  Column _buildViewBikeContent(
    BikeModel currentBike,
    BuildContext context,
    ViewBikeViewmodel viewmodel,
  ) {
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
              _buildAddMaintenanceSection(context),
              SizedBox(
                height: 8,
              ),
              (viewmodel.currentBike!.isStravaBike)
                  ? _buildSyncWithStravaSection(context, viewmodel)
                  : _buildRegisterMileageSection(context, viewmodel),
              SizedBox(
                height: 16,
              ),
              _buildComponentsSection(currentBike, context),
              SizedBox(
                height: 16,
              ),
              _buildDetailsSection(currentBike, context),
            ],
          ),
        ),
      ],
    );
  }

  /// Builds section for manually syncing bike distance with strava,
  /// Only visible to bikes imported via strava
  Widget _buildSyncWithStravaSection(
      BuildContext context, ViewBikeViewmodel viewmodel) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
      ),
      onPressed: () => viewmodel.syncDinstanceWithStrava(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                height: 22,
                'assets/icons/strava_clean.svg',
                colorFilter: ColorFilter.mode(
                  Theme.of(context).colorScheme.secondary,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
          SizedBox(width: 8),
          Text(AppLocalizations.of(context)!.sync_distance_with_strava),
        ],
      ),
    );
  }

  /// Builds section for registering the ridden distance manually,
  /// Only visible to bikes who are not imported via strava
  Column _buildRegisterMileageSection(
      BuildContext context, ViewBikeViewmodel viewmodel) {
    return Column(
      children: [
        Row(
          children: [
            SizedBox(
              height: 42,
              child: _buildDecrementMileageButton(viewmodel, context),
            ),
            Flexible(
              child: _buildMileageInputField(context, viewmodel),
            ),
            SizedBox(
              height: 42,
              child: _buildIncrementMileageButton(viewmodel, context),
            ),
            SizedBox(
              width: 16,
            ),
            _buildLogMileageButton(context, viewmodel),
          ],
        )
      ],
    );
  }

  /// Builds the button for logging the distance ridden
  ElevatedButton _buildLogMileageButton(
      BuildContext context, ViewBikeViewmodel viewmodel) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
      ),
      onPressed: () => _handleLogMileage(context, viewmodel),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.pin_outlined,
            color: Theme.of(context).colorScheme.onSecondaryContainer,
          ),
          SizedBox(width: 8),
          Text(AppLocalizations.of(context)!.log_mileage),
        ],
      ),
    );
  }

  /// Handles submission of distance data
  Future<void> _handleLogMileage(
      BuildContext context, ViewBikeViewmodel viewmodel) async {
    try {
      await viewmodel.logMileage();
      if (context.mounted) {
        CustomSnackBar.show(
          context: context,
          message: "Mileage set to ${viewmodel.currentBike!.mileage}km",
          icon: Icons.check_circle,
        );
      }
    } catch (error) {
      if (context.mounted) {
        CustomSnackBar.show(
          context: context,
          message: "Failed to set mileage",
          icon: Icons.error,
        );
      }
    }
  }

  /// Builds a text field for distance input
  Container _buildMileageInputField(
      BuildContext context, ViewBikeViewmodel viewmodel) {
    return Container(
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: 32),
        child: IntrinsicWidth(
          child: TextFormField(
            textAlign: TextAlign.right,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              suffixText: "km",
              hintText: "0",
              floatingLabelBehavior: FloatingLabelBehavior.always,
              suffixStyle: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
              isDense: true,
              border: InputBorder.none,
            ),
            controller: viewmodel.textEditingController,
            onChanged: (value) {
              if (int.tryParse(value) == null && value.isNotEmpty) {
                viewmodel.textEditingController.text = "0";
              }
            },
          ),
        ),
      ),
    );
  }

  /// Builds an increment button for the ridden distance
  /// Part of custom spinner
  ElevatedButton _buildIncrementMileageButton(
      ViewBikeViewmodel viewmodel, BuildContext context) {
    return ElevatedButton(
      onPressed: () => viewmodel.incrementMileage(),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
        minimumSize: Size(0, 0),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
      ),
      child: Icon(Icons.add),
    );
  }

  /// Builds an decrement button for the ridden distance
  /// Part of custom spinner
  ElevatedButton _buildDecrementMileageButton(
      ViewBikeViewmodel viewmodel, BuildContext context) {
    return ElevatedButton(
      onPressed: () => viewmodel.decrementMileage(),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        minimumSize: Size(0, 0),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            bottomLeft: Radius.circular(20),
          ),
        ),
      ),
      child: Icon(Icons.remove),
    );
  }

  /// Builds the section for adding a performed maintanance to the current bike
  Column _buildAddMaintenanceSection(BuildContext context) {
    return Column(
      children: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
            foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
          ),
          onPressed: () => {
            context.go('/profile/bike/$bikeId/add-maintenance'),
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.build_circle_outlined,
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
              SizedBox(width: 8),
              Text(AppLocalizations.of(context)!.register_maintenance),
            ],
          ),
        ),
      ],
    );
  }

  /// Builds the section for displaying bike detials
  Column _buildDetailsSection(BikeModel currentBike, BuildContext context) {
    return Column(
      children: [
        TextDivider(
          text: AppLocalizations.of(context)!.details,
          leftDiv: false,
        ),
        DetailTile(
            type: AppLocalizations.of(context)!.brand,
            detail: currentBike.brand),
        DetailTile(
            type: AppLocalizations.of(context)!.model,
            detail: currentBike.model),
        DetailTile(
            type: AppLocalizations.of(context)!.year_model,
            detail: currentBike.year.toString()),
        DetailTile(
            type: AppLocalizations.of(context)!.type, detail: currentBike.type),
        DetailTile(
            type: AppLocalizations.of(context)!.mileage,
            detail: currentBike.mileage.toString()),
      ],
    );
  }

  /// Builds section for displaying grid of bike components
  Column _buildComponentsSection(BikeModel currentBike, BuildContext context) {
    return Column(
      children: [
        TextDivider(
          text: AppLocalizations.of(context)!.components,
          leftDiv: false,
        ),
        _buildComponentGrid(currentBike),
      ],
    );
  }

  /// Builds the grid of components,
  /// Uses Layout builder to increase crossaxis count on larger screens
  Widget _buildComponentGrid(BikeModel currentBike) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        int crossAxisCount = constraints.maxWidth ~/ 200;
        crossAxisCount = crossAxisCount.clamp(3, 6);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: currentBike.components.length + 1,
          itemBuilder: (context, index) {
            if (index != currentBike.components.length) {
              return _buildSmallComponentCard(
                  context, currentBike.components[index], currentBike.mileage);
            } else {
              return _buildSmallAddComponentCard(context);
            }
          },
        );
      },
    );
  }

  /// Builds a button for adding a new component
  GestureDetector _buildSmallAddComponentCard(BuildContext context) {
    return GestureDetector(
      onTap: () => {
        context.go('/profile/bike/$bikeId/add-component'),
      },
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

  /// Builds a container for a single component item
  Card _buildSmallComponentCard(
      BuildContext context, ComponentModel component, int bikeMileage) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: SvgPicture.asset(
                'assets/icons/component_categories/${component.category.name}.svg',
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
                    '${(component.serviceInterval - (bikeMileage - component.lastService))}${AppLocalizations.of(context)!.km_left}'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Buids a container for displaying the image of the bike
  ClipRRect _buildBikeImage(BikeModel currentBike) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: (currentBike.imageUrl != null)
          ? CachedNetworkImage(imageUrl: currentBike.imageUrl!)
          : AspectRatio(
              aspectRatio: 1,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(Icons.error),
                  Text("Image not found"),
                ],
              ),
            ),
    );
  }

  /// Builds the app bar with title, back button, edit button and settings button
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
                context.pop();
              },
            );
          },
        ),
      ],
    );
  }
}
