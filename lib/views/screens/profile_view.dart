import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:gearguard/models/component_model.dart';
import 'package:gearguard/models/maintenance_model.dart';
import 'package:gearguard/view_models/profile_viewmodel.dart';
import 'package:gearguard/views/widgets/bike_card_small.dart';
import 'package:gearguard/views/widgets/maintenance_heatmap.dart';
import 'package:gearguard/views/widgets/text_divider.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// A view for displaying user related information
class ProfileView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileViewmodel>(builder: (context, viewmodel, child) {
      return Scaffold(
        appBar: _buildAppBar(context),
        body: SafeArea(
          child: SingleChildScrollView(
            child: _buildProfileContent(context, viewmodel),
          ),
        ),
      );
    });
  }

  /// Builds the app bar with title and back button
  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      actions: [
        IconButton(
          icon: Icon(Icons.edit),
          onPressed: () {
            context.go('/profile/edit');
          },
        ),
        IconButton(
          icon: Icon(Icons.settings),
          onPressed: () {
            context.go('/profile/settings');
          },
        ),
      ],
    );
  }

  /// Builds the main content of the Profile view
  Widget _buildProfileContent(
      BuildContext context, ProfileViewmodel viewmodel) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          _buildUserInfo(context, viewmodel),
          SizedBox(
            height: 32,
          ),
          _buildBikesSection(context),
          SizedBox(
            height: 32,
          ),
          _buildMaintenanceSection(context, viewmodel),
        ],
      ),
    );
  }

  /// Builds the section for displaying maintenance history
  Widget _buildMaintenanceSection(
      BuildContext context, ProfileViewmodel viewmodel) {
    return Column(
      children: [
        TextDivider(
          text: AppLocalizations.of(context)!.maintenance_history,
          leftDiv: false,
        ),
        SizedBox(
          height: 8,
        ),
        MaintenanceHeatmap(maintenances: viewmodel.maintenances),
        SizedBox(
          height: 8,
        ),
        ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: viewmodel.maintenances.length,
          separatorBuilder: (BuildContext context, int index) => const SizedBox(
            height: 16,
          ),
          itemBuilder: (context, index) {
            MaintenanceModel maintenance = viewmodel.maintenances[index];
            BikeModel bike = viewmodel.bikes
                .where((bike) => bike.id == maintenance.bikeId)
                .first;
            return _buildMaintenanceCard(
                bike, viewmodel, index, context, maintenance);
          },
        ),
      ],
    );
  }

  /// Build container for single maintenance item
  Card _buildMaintenanceCard(BikeModel bike, ProfileViewmodel viewmodel,
      int index, BuildContext context, MaintenanceModel maintenance) {
    return Card(
      margin: EdgeInsets.all(0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${bike.brand} ${bike.model}",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        DateFormat('yyyy-MM-dd').format(maintenance.date),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 32,
                  child: _buildMaintenanceBadges(maintenance),
                ),
              ],
            ),
            if (maintenance.notes != "" && maintenance.notes != null)
              Text(
                "${maintenance.notes}",
                style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            Text(
              "${bike.mileage - maintenance.atMileage} ${AppLocalizations.of(context)!.last_service_km_ago}",
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the component icons for each maintenance
  ListView _buildMaintenanceBadges(MaintenanceModel maintenance) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      scrollDirection: Axis.horizontal,
      itemCount:
          maintenance.components.length > 4 ? 4 : maintenance.components.length,
      separatorBuilder: (BuildContext context, int index) => const SizedBox(
        width: 4,
      ),
      itemBuilder: (context, index) {
        ComponentModel component = maintenance.components[index];
        return _buildMaintenanceBadge(context, index, maintenance, component);
      },
    );
  }

  /// Builds a single maintenance component item
  Container _buildMaintenanceBadge(BuildContext context, int index,
      MaintenanceModel maintenance, ComponentModel component) {
    return Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          color: Theme.of(context).colorScheme.surfaceContainerHighest),
      width: 32,
      height: 32,
      padding: EdgeInsets.all(6),
      child: (index == 3 && maintenance.components.length > 4)
          ? Text("+${maintenance.components.length - 3}")
          : SvgPicture.asset(
              'assets/icons/component_categories/${component.category.name}.svg',
              colorFilter: ColorFilter.mode(
                Theme.of(context).colorScheme.onSurface,
                BlendMode.srcIn,
              ),
            ),
    );
  }

  /// Build the section for the users bikes
  Widget _buildBikesSection(BuildContext context) {
    return Column(
      children: [
        TextDivider(
          text: AppLocalizations.of(context)!.bikes,
          leftDiv: false,
        ),
        SizedBox(
          height: 8,
        ),
        _buildBikeGrid(),
      ],
    );
  }

  /// Builds and displays the users bike in a grid
  Consumer<ProfileViewmodel> _buildBikeGrid() {
    return Consumer<ProfileViewmodel>(
      builder: (context, viewmodel, child) {
        final user = viewmodel.user;
        if (user == null) return Text("ERROR");

        // Layout Builder to incresa crossaxiscount on larger screens
        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            int crossAxisCount = constraints.maxWidth ~/ 300;
            crossAxisCount = crossAxisCount.clamp(2, 4);

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                childAspectRatio: 5 / 4,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: viewmodel.bikes.length + 1,
              itemBuilder: (context, index) {
                if (index != viewmodel.bikes.length) {
                  var bike = viewmodel.bikes[index];
                  return _buildBikeCard(context, bike);
                } else {
                  return _buildAddBikeCard(context);
                }
              },
            );
          },
        );
      },
    );
  }

  /// Builds a single bike item
  Widget _buildBikeCard(BuildContext context, BikeModel bike) {
    return GestureDetector(
      onTap: () {
        var currentBikeId = bike.id;
        context.go('/profile/bike/$currentBikeId');
      },
      child: BikeCardSmall(bike: bike),
    );
  }

  /// Builds button for adding new bike
  Widget _buildAddBikeCard(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('/profile/add-bike'),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0),
        ),
        elevation: 3,
        color: Theme.of(context).colorScheme.surfaceContainer,
        child: Icon(
          Icons.add_circle_outline,
          color: Theme.of(context).colorScheme.secondary,
        ),
      ),
    );
  }

  /// Builds user information section
  Widget _buildUserInfo(BuildContext context, ProfileViewmodel viewmodel) {
    final user = viewmodel.user;
    if (user == null) return Text("ERROR");

    return Row(
      children: [
        (user.photoURL != null)
            ? CircleAvatar(
                radius: 42,
                backgroundImage: CachedNetworkImageProvider(user.photoURL!),
              )
            : CircleAvatar(
                radius: 42,
                child: Text(
                  user.displayName?[0] ?? 'N/A',
                  style: TextStyle(
                    fontSize: 24,
                  ),
                ),
              ),
        SizedBox(
          width: 16,
        ),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.displayName ?? 'N/A',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text("Linköping, Sverige",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.secondary,
                  ))
            ],
          ),
        ),
      ],
    );
  }
}
