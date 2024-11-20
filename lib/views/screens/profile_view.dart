import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:gearguard/models/maintenance_model.dart';
import 'package:gearguard/view_models/profile_viewmodel.dart';
import 'package:gearguard/views/widgets/bike_card_small.dart';
import 'package:gearguard/views/widgets/text_divider.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      actions: [
        IconButton(
          icon: Icon(Icons.edit),
          onPressed: () {
            context.go('/edit');
          },
        ),
        IconButton(
          icon: Icon(Icons.settings),
          onPressed: () {
            context.go('/settings');
          },
        ),
      ],
    );
  }
}

Widget _buildProfileContent(BuildContext context, ProfileViewmodel viewmodel) {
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
      ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: viewmodel.maintenances.length,
        separatorBuilder: (BuildContext context, int index) => const Divider(),
        itemBuilder: (context, index) {
          MaintenanceModel maintenance = viewmodel.maintenances[index];
          BikeModel bike = viewmodel.bikes
              .where((bike) => bike.id == maintenance.bikeId)
              .first;
          return Card(
            margin: EdgeInsets.all(0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${bike.brand} ${bike.model} at km ${maintenance.atMileage}",
                  ),
                  Text(
                    viewmodel.maintenances[index].date
                        .toLocal()
                        .toString()
                        .split(' ')[0],
                  ),
                  Text(
                    "${viewmodel.maintenances[index].components.length.toString()} components",
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ],
  );
}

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

Consumer<ProfileViewmodel> _buildBikeGrid() {
  return Consumer<ProfileViewmodel>(
    builder: (context, viewmodel, child) {
      final user = viewmodel.user;
      if (user == null) return Text("ERROR");

      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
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
}

Widget _buildBikeCard(BuildContext context, BikeModel bike) {
  return GestureDetector(
    onTap: () {
      var currentBikeId = bike.id;
      context.go('/bike/$currentBikeId');
    },
    child: BikeCardSmall(bike: bike),
  );
}

Widget _buildAddBikeCard(BuildContext context) {
  return GestureDetector(
    onTap: () => context.go('/add-bike'),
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
        child: Text(
          user.displayName ?? 'N/A',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ],
  );
}
