import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gearguard/view_models/add_component_viewmodel.dart';
import 'package:gearguard/views/widgets/category_dropdown.dart';
import 'package:gearguard/views/widgets/custom_snack_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// A view for adding a component to a user's bike.
class AddComponentView extends StatelessWidget {
  final String bikeId;

  AddComponentView({required this.bikeId});

  @override
  Widget build(BuildContext context) {
    return Consumer<AddComponentViewmodel>(
      builder: (context, viewmodel, _) {
        viewmodel.fetchCurrentBike(bikeId);
        return Scaffold(
          appBar: _buildAppBar(context),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: _buildAddComponentContent(context, viewmodel),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Builds the main content of the Add Component view
  Widget _buildAddComponentContent(
      BuildContext context, AddComponentViewmodel viewmodel) {
    return Column(
      children: [
        _buildAddImageButton(viewmodel, context),
        SizedBox(height: 32),
        _buildComponentDataForm(viewmodel, context),
      ],
    );
  }

  /// Builds the form for entering component details
  Form _buildComponentDataForm(viewmodel, BuildContext context) {
    return Form(
      key: viewmodel.formKey,
      child: Column(
        children: [
          _buildCategoryField(viewmodel, context),
          SizedBox(
            height: 16,
          ),
          _buildBrandField(viewmodel, context),
          SizedBox(
            height: 16,
          ),
          _buildModelField(viewmodel, context),
          SizedBox(
            height: 16,
          ),
          _buildLastServiceField(viewmodel, context),
          SizedBox(
            height: 16,
          ),
          _buildServiceIntervalField(viewmodel, context),
          SizedBox(
            height: 16,
          ),
          _buildAddComponentButton(context, viewmodel),
        ],
      ),
    );
  }

  /// Builds the button to add a new Component
  Center _buildAddComponentButton(
      BuildContext context, AddComponentViewmodel viewmodel) {
    return Center(
      child: ElevatedButton(
        onPressed: () => _handleAddComponent(context, viewmodel),
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(
            horizontal: 32,
            vertical: 12,
          ),
        ),
        child: Text(AppLocalizations.of(context)!.save_component),
      ),
    );
  }

  /// Builds a text field for brand input
  TextFormField _buildBrandField(
      AddComponentViewmodel viewmodel, BuildContext context) {
    return TextFormField(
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
      onChanged: viewmodel.setBrand,
    );
  }

  /// Builds a text field for last serviced input,
  /// Has the option to select "never", then no input is needed
  Widget _buildLastServiceField(
      AddComponentViewmodel viewmodel, BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextFormField(
            enabled: viewmodel.hasBeenServiced,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(24),
                ),
              ),
              errorMaxLines: 4,
              labelText: AppLocalizations.of(context)!.last_service,
              prefixIcon: Icon(Icons.pin_outlined),
            ),
            onChanged: (value) =>
                viewmodel.setDinstanceSinceService(int.parse(value)),
            validator: (value) => viewmodel.validateLastService(context,
                value != null && value.isNotEmpty ? int.tryParse(value) : null),
          ),
        ),
        SizedBox(
          width: 16,
        ),
        _buildLastMileageDropdown(context, viewmodel),
      ],
    );
  }

  /// Builds a dropdown for selecting wether the component has been servied
  SizedBox _buildLastMileageDropdown(
      BuildContext context, AddComponentViewmodel viewmodel) {
    return SizedBox(
      width: 140,
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.outline,
              width: 1,
            ),
          ),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surface,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        icon: Icon(
          Icons.keyboard_arrow_down,
          color: Theme.of(context).colorScheme.secondary,
        ),
        dropdownColor: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        hint: Text(
          AppLocalizations.of(context)!.category,
        ),
        value: "never",
        onChanged: (value) => viewmodel.setLastServiceType(value!),
        items: [
          DropdownMenuItem(
            value: "km_ago",
            child: Text(
              AppLocalizations.of(context)!.last_service_km_ago,
              style: TextStyle(
                fontWeight: FontWeight.w300,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          DropdownMenuItem(
            value: "never",
            child: Text(
              AppLocalizations.of(context)!.last_service_never,
              style: TextStyle(
                fontWeight: FontWeight.w300,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a text field for service interval input
  Column _buildServiceIntervalField(
      AddComponentViewmodel viewmodel, BuildContext context) {
    return Column(
      children: [
        _buildIntervalHintSection(viewmodel, context),
        FocusScope(
          child: Focus(
            onFocusChange: (focus) => {viewmodel.setShowIntervalTip(focus)},
            child: TextFormField(
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(
                    Radius.circular(24),
                  ),
                ),
                labelText:
                    AppLocalizations.of(context)!.approximated_service_interval,
                prefixIcon: Icon(Icons.build_circle),
                suffixText: "km",
              ),
              validator: (value) => viewmodel.validateServiceInterval(
                  context,
                  value != null && value.isNotEmpty
                      ? int.tryParse(value)
                      : null),
              onChanged: (value) =>
                  viewmodel.setServiceInterval(int.tryParse(value) ?? 0),
            ),
          ),
        ),
      ],
    );
  }

  /// Builds a container showing a recommended service interval based on category
  Visibility _buildIntervalHintSection(
      AddComponentViewmodel viewmodel, BuildContext context) {
    return Visibility(
      visible: viewmodel.showIntervalTip,
      child: Column(
        children: [
          Card(
            margin: EdgeInsets.all(0),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Icon(
                    size: 24,
                    Icons.lightbulb_outline,
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                  SizedBox(
                    width: 8,
                  ),
                  _buildIntervalTextSection(context, viewmodel),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 16,
          ),
        ],
      ),
    );
  }

  /// Builds the section containing the hint text
  Flexible _buildIntervalTextSection(
      BuildContext context, AddComponentViewmodel viewmodel) {
    return Flexible(
      child: RichText(
        text: TextSpan(children: [
          TextSpan(
            style: TextStyle(
              fontWeight: FontWeight.w300,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            text: "${AppLocalizations.of(context)!.recommended}: ",
          ),
          TextSpan(
            style: TextStyle(color: Theme.of(context).colorScheme.primary),
            text: "${viewmodel.recommendedInterval.toString()} km",
          ),
          TextSpan(
            style: TextStyle(
              fontWeight: FontWeight.w300,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            text: AppLocalizations.of(context)!.based_on_cat_type,
          ),
        ]),
      ),
    );
  }

  /// Build a dropdown for selecting component category
  Widget _buildCategoryField(
      AddComponentViewmodel viewmodel, BuildContext context) {
    return CategoryDropdown();
  }

  /// Builds a text field for model input
  TextFormField _buildModelField(
      AddComponentViewmodel viewmodel, BuildContext context) {
    return TextFormField(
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
      onChanged: viewmodel.setModel,
    );
  }

  /// Builds a button for adding a image to the component
  GestureDetector _buildAddImageButton(
      AddComponentViewmodel viewmodel, BuildContext context) {
    return GestureDetector(
      onTap: viewmodel.isLoading
          ? null
          : () => _handleAddComponentImage(context, viewmodel),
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

  /// Handles the adding of a component image, Opens the Image Picker widget
  Future<void> _handleAddComponentImage(
      BuildContext context, AddComponentViewmodel viewmodel) async {
    try {
      await viewmodel.uploadComponentImage(context);
      if (context.mounted) {
        CustomSnackBar.show(
          context: context,
          message: "Succesfully uploaded image!",
          icon: Icons.check_circle,
        );
      }
    } catch (error) {
      if (context.mounted) {
        CustomSnackBar.show(
          context: context,
          message: "Failed to upload image",
          icon: Icons.error,
        );
      }
    }
  }

  /// Handles the submission of component data
  Future<void> _handleAddComponent(
      BuildContext context, AddComponentViewmodel viewmodel) async {
    if (viewmodel.formKey.currentState!.validate()) {
      try {
        await viewmodel.addComponent();
        if (context.mounted) {
          CustomSnackBar.show(
            context: context,
            message: "Succesfully added component",
            icon: Icons.check_circle,
          );
          context.pop();
        }
      } catch (error) {
        if (context.mounted) {
          CustomSnackBar.show(
            context: context,
            message: "Failed to add component: $error",
            icon: Icons.error,
          );
          context.pop();
        }
      }
    }
  }

  /// Displays the currently uploaded component image
  Card _buildUploadedImageCard(AddComponentViewmodel viewmodel) {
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

  /// Placeholder to display when no component image is uploaded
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

  /// Builds the app bar with title and back button
  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(AppLocalizations.of(context)!.add_component),
      leading: IconButton(
        onPressed: () {
          context.pop();
        },
        icon: const Icon(Icons.arrow_back),
      ),
    );
  }
}
