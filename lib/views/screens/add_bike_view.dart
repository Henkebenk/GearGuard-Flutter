import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gearguard/view_models/add_bike_viewmodel.dart';
import 'package:gearguard/views/widgets/custom_snack_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:strava_client/strava_client.dart';

class AddBikeView extends StatelessWidget {
  const AddBikeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: _buildAddBikeContent(),
          ),
        ),
      ),
    );
  }

  Consumer<AddBikeViewmodel> _buildAddBikeContent() {
    return Consumer<AddBikeViewmodel>(builder: (context, viewmodel, _) {
      return Column(
        children: [
          _buildAddPictureButton(viewmodel, context),
          SizedBox(height: 32),
          _buildImportFromStravaButton(viewmodel, context),
          _buildStravaBikesSection(viewmodel, context),
          SizedBox(height: 16),
          _buildBikeDataForm(viewmodel, context),
        ],
      );
    });
  }

  Form _buildBikeDataForm(AddBikeViewmodel viewmodel, BuildContext context) {
    return Form(
      key: viewmodel.formKey,
      child: Column(
        children: [
          _buildBrandField(viewmodel, context),
          SizedBox(
            height: 16,
          ),
          _buildModelField(viewmodel, context),
          SizedBox(
            height: 16,
          ),
          _buildYearField(viewmodel, context),
          SizedBox(
            height: 16,
          ),
          _buildTypeField(viewmodel, context),
          SizedBox(
            height: 16,
          ),
          _buildMileageField(viewmodel, context),
          SizedBox(
            height: 16,
          ),
          _buildAddBikeButton(context, viewmodel),
        ],
      ),
    );
  }

  Center _buildAddBikeButton(BuildContext context, AddBikeViewmodel viewmodel) {
    return Center(
      child: ElevatedButton(
        onPressed: () => _handleAddBike(context, viewmodel),
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(
            horizontal: 32,
            vertical: 12,
          ),
        ),
        child: Text(AppLocalizations.of(context)!.save_bike),
      ),
    );
  }

  TextFormField _buildMileageField(
      AddBikeViewmodel viewmodel, BuildContext context) {
    return TextFormField(
      enabled: !viewmodel.isStravaBike,
      controller: viewmodel.mileageController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(24),
          ),
        ),
        labelText: AppLocalizations.of(context)!.mileage,
        suffixText: "km",
        prefixIcon: Icon(Icons.pin),
      ),
      validator: (value) => viewmodel.validateMileage(context,
          value != null && value.isNotEmpty ? int.tryParse(value) : null),
    );
  }

  TextFormField _buildTypeField(
      AddBikeViewmodel viewmodel, BuildContext context) {
    return TextFormField(
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(24),
          ),
        ),
        labelText: AppLocalizations.of(context)!.type,
        prefixIcon: Icon(Icons.pedal_bike),
      ),
      validator: (value) => viewmodel.validateType(context, value),
      onChanged: viewmodel.setType,
    );
  }

  TextFormField _buildYearField(
      AddBikeViewmodel viewmodel, BuildContext context) {
    return TextFormField(
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(24),
          ),
        ),
        labelText: AppLocalizations.of(context)!.year_model,
        prefixIcon: Icon(Icons.date_range),
      ),
      validator: (value) => viewmodel.validateYear(context,
          value != null && value.isNotEmpty ? int.tryParse(value) : null),
      onChanged: (value) => viewmodel.setYear(int.tryParse(value) ?? 0),
    );
  }

  TextFormField _buildModelField(
      AddBikeViewmodel viewmodel, BuildContext context) {
    return TextFormField(
      enabled: !viewmodel.isStravaBike,
      controller: viewmodel.modelController,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(24),
          ),
        ),
        labelText: AppLocalizations.of(context)!.model,
        prefixIcon: Icon(Icons.abc),
      ),
      validator: (value) => viewmodel.validateModel(context, value),
    );
  }

  TextFormField _buildBrandField(
      AddBikeViewmodel viewmodel, BuildContext context) {
    return TextFormField(
      enabled: !viewmodel.isStravaBike,
      controller: viewmodel.brandController,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(24),
          ),
        ),
        labelText: AppLocalizations.of(context)!.brand,
        prefixIcon: Icon(Icons.abc),
      ),
      validator: (value) => viewmodel.validateBrand(context, value),
    );
  }

  ElevatedButton _buildImportFromStravaButton(
      AddBikeViewmodel viewmodel, BuildContext context) {
    return ElevatedButton(
      onPressed: () => viewmodel.toggleStravaBikes(),
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.fromLTRB(16, 12, 12, 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(24),
            bottom: Radius.circular(viewmodel.isStravabikesVisible ? 0 : 24),
          ),
        ),
      ),
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                'assets/icons/strava.svg',
                semanticsLabel: 'Strava icon',
                width: 24,
                height: 24,
              ),
              SizedBox(width: 8),
              Text(AppLocalizations.of(context)!.import_bike_data),
            ],
          ),
          Icon(viewmodel.isStravabikesVisible
              ? Icons.keyboard_arrow_up
              : Icons.keyboard_arrow_down),
        ],
      ),
    );
  }

  Widget _buildStravaBikesSection(
      AddBikeViewmodel viewmodel, BuildContext context) {
    List<SummaryGear> stravaUserBikes = viewmodel.stravaUserBikes;
    return Visibility(
      visible: viewmodel.isStravabikesVisible,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(24),
          ),
        ),
        child: ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemCount: stravaUserBikes.length,
          itemBuilder: (context, index) {
            return _buildStravaBikeItem(
                viewmodel, context, stravaUserBikes[index]);
          },
        ),
      ),
    );
  }

  Widget _buildStravaBikeItem(AddBikeViewmodel viewmodel, BuildContext context,
      SummaryGear stravaUserBike) {
    String bikeDistanceFull = stravaUserBike.distance.toString();
    String bikeDistanceRounded =
        bikeDistanceFull.substring(0, bikeDistanceFull.length - 3);

    return CheckboxListTile(
      tileColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      contentPadding: EdgeInsets.fromLTRB(16, 4, 8, 4),
      value:
          viewmodel.isStravaBike && viewmodel.stravaBikeId == stravaUserBike.id,
      onChanged: (bool? value) =>
          viewmodel.populateStravaBikeData(stravaUserBike),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            flex: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stravaUserBike.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 4,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "$bikeDistanceRounded km",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  GestureDetector _buildAddPictureButton(
      AddBikeViewmodel viewmodel, BuildContext context) {
    return GestureDetector(
      onTap: viewmodel.isLoading
          ? null
          : () => _handleAddBikePicture(context, viewmodel),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              AspectRatio(
                aspectRatio: 5 / 4,
                child: (viewmodel.croppedImage == null ||
                        viewmodel.croppedImage!.path.isEmpty)
                    ? _buildNoImageCard()
                    : _buildUploadedImageCard(viewmodel),
              )
            ],
          ),
          if (viewmodel.isLoading) CircularProgressIndicator(),
        ],
      ),
    );
  }

  Card _buildUploadedImageCard(AddBikeViewmodel viewmodel) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.0),
      ),
      elevation: 4,
      semanticContainer: true,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: Image.file(
        File(viewmodel.croppedImage!.path),
        fit: BoxFit.cover,
      ),
    );
  }

  Card _buildNoImageCard() {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.0),
      ),
      elevation: 4,
      semanticContainer: true,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: Icon(
        Icons.add_photo_alternate,
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(AppLocalizations.of(context)!.add_bike),
      leading: IconButton(
        onPressed: () {
          context.go('/profile');
        },
        icon: const Icon(Icons.arrow_back),
      ),
    );
  }

  Future<void> _handleAddBikePicture(
      BuildContext context, AddBikeViewmodel viewmodel) async {
    print("TRYING TO ADD PIC");
    try {
      await viewmodel.uploadBikePicture(context);
      if (context.mounted) {
        CustomSnackBar.show(
          context: context,
          message: "Succesfully uploaded picture!", //TODO: ADD TRANSLATION
          icon: Icons.check_circle,
        );
      }
    } catch (error) {
      if (context.mounted) {
        CustomSnackBar.show(
          context: context,
          message: "Failed to upload picture",
          icon: Icons.error,
        );
      }
    }
  }

  Future<void> _handleAddBike(
      BuildContext context, AddBikeViewmodel viewmodel) async {
    if (viewmodel.formKey.currentState!.validate()) {
      try {
        await viewmodel.addBike();
        if (context.mounted) {
          CustomSnackBar.show(
            context: context,
            message: "Succesfully added bike!",
            icon: Icons.check_circle,
          );
          context.go('/profile');
        }
      } catch (error) {
        if (context.mounted) {
          CustomSnackBar.show(
            context: context,
            message: "Failed to add bike",
            icon: Icons.error,
          );
          context.pop();
        }
      }
    }
  }
}
