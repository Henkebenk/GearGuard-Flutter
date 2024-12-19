import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:gearguard/models/component_model.dart';
import 'package:gearguard/view_models/add_maintenance_viewmodel.dart';
import 'package:gearguard/views/widgets/custom_snack_bar.dart';
import 'package:gearguard/views/widgets/text_divider.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// A view for adding a performed maintenance to the user's profile.
class AddMaintenanceView extends StatelessWidget {
  /// The unique identifier of the bike being maintained
  final String bikeId;

  AddMaintenanceView({required this.bikeId});

  @override
  Widget build(BuildContext context) {
    return Consumer<AddMaintenanceViewmodel>(builder: (context, viewmodel, _) {
      final currentBike = viewmodel.fetchCurrentBike(bikeId);
      return Scaffold(
        appBar: _buildAppBar(context),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(16),
              child:
                  _buildAddMaintenanceContent(context, viewmodel, currentBike!),
            ),
          ),
        ),
      );
    });
  }

  /// Builds the main content of the Add Maintenance view
  Widget _buildAddMaintenanceContent(BuildContext context,
      AddMaintenanceViewmodel viewmodel, BikeModel currentBike) {
    return Column(
      children: [
        _buildMaintenanceDataForm(viewmodel, context, currentBike),
      ],
    );
  }
}

/// Builds the form containing for entering maintenance details
Form _buildMaintenanceDataForm(AddMaintenanceViewmodel viewmodel,
    BuildContext context, BikeModel currentBike) {
  return Form(
    key: viewmodel.formKey,
    child: Column(
      children: [
        _buildDateButton(viewmodel, context),
        SizedBox(height: 16),
        _buildDistanceField(viewmodel, context),
        SizedBox(height: 16),
        _buildNotesField(viewmodel, context),
        SizedBox(height: 16),
        _buildComponentList(viewmodel, currentBike, context),
        SizedBox(height: 16),
        _buildAddMaintenanceButton(context, viewmodel),
      ],
    ),
  );
}

/// Builds a button that opens a date picker for selecting maintenance date
OutlinedButton _buildDateButton(
    AddMaintenanceViewmodel viewmodel, BuildContext context) {
  return OutlinedButton(
    style: ButtonStyle(
      padding: WidgetStatePropertyAll<EdgeInsets>(
        EdgeInsets.fromLTRB(12, 16, 12, 16),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    ),
    onPressed: () => viewmodel.setDate(context),
    child: Row(
      children: [
        Icon(
          Icons.date_range,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        SizedBox(width: 12),
        Text(
          // Shows 'Today' if selected date is today, otherwise shows the date
          (viewmodel.selectedDate.toLocal().toString().split(' ')[0] ==
                  DateTime.now().toLocal().toString().split(' ')[0])
              ? AppLocalizations.of(context)!.today
              : "${viewmodel.selectedDate.toLocal()}".split(' ')[0],
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

/// Builds the save button for submitting the maintenance record
Center _buildAddMaintenanceButton(
    BuildContext context, AddMaintenanceViewmodel viewmodel) {
  return Center(
    child: ElevatedButton(
      onPressed: () => _handleAddMaitenance(context, viewmodel),
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(
          horizontal: 32,
          vertical: 12,
        ),
      ),
      child: Text(AppLocalizations.of(context)!.save_maintenance),
    ),
  );
}

/// Builds a list of selectable components for the bike
/// Components are displayed with their maintenance status and service intervals
Widget _buildComponentList(AddMaintenanceViewmodel viewmodel,
    BikeModel currentBike, BuildContext context) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextDivider(
        text: AppLocalizations.of(context)!.components,
        leftDiv: false,
      ),
      SizedBox(height: 16),
      Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: viewmodel.hasComponentError
                ? Theme.of(context).colorScheme.error
                : Theme.of(context).colorScheme.outline,
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: currentBike.components.length,
          itemBuilder: (context, index) {
            return _buildComponentItem(viewmodel, context,
                currentBike.components[index], currentBike.mileage);
          },
        ),
      ),
      Visibility(
        visible: viewmodel.hasComponentError,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 0, 0),
          child: Text(
            AppLocalizations.of(context)!.components_invalid,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ),
      )
    ],
  );
}

/// Builds an individual component item in the list
/// Shows component details and allows selection for maintenance
Widget _buildComponentItem(AddMaintenanceViewmodel viewmodel,
    BuildContext context, ComponentModel component, int bikeMileage) {
  return CheckboxListTile(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    contentPadding: EdgeInsets.fromLTRB(16, 4, 8, 4),
    value: viewmodel.selectedComponents.contains(component),
    onChanged: (bool? value) => {viewmodel.toggleComponent(component)},
    title: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildComponentItemBrandModel(component, context),
        _buildComponentItemServiceInterval(component, bikeMileage, context)
      ],
    ),
    secondary: SvgPicture.asset(
      'assets/icons/component_categories/${component.category.name}.svg',
      height: 32,
      colorFilter: ColorFilter.mode(
        Theme.of(context).colorScheme.onSurfaceVariant,
        BlendMode.srcIn,
      ),
    ),
  );
}

/// Builds the service interval display for a component
/// Shows remaining distance until service and status (overdue/to service)
Column _buildComponentItemServiceInterval(
    ComponentModel component, int bikeMileage, BuildContext context) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Text(
        "${(component.serviceInterval - (bikeMileage - component.lastService)).abs()}km",
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          // Shows red if service is overdue, primary color if not
          color: ((component.serviceInterval -
                      (bikeMileage - component.lastService)) <
                  0)
              ? Theme.of(context).colorScheme.error
              : Theme.of(context).colorScheme.primary,
        ),
      ),
      Text(
        ((component.serviceInterval - (bikeMileage - component.lastService)) <
                0)
            ? AppLocalizations.of(context)!.overdue
            : AppLocalizations.of(context)!.to_service,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: ((component.serviceInterval -
                      (bikeMileage - component.lastService)) <
                  0)
              ? Theme.of(context).colorScheme.error
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  );
}

/// Builds the brand and model display for a component
Flexible _buildComponentItemBrandModel(
    ComponentModel component, BuildContext context) {
  return Flexible(
    flex: 1,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          component.brand,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          component.model,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

/// Builds the input field for distance traveled since last service
TextFormField _buildDistanceField(
    AddMaintenanceViewmodel viewmodel, BuildContext context) {
  return TextFormField(
    keyboardType: TextInputType.number,
    decoration: InputDecoration(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(24),
        ),
      ),
      labelText: AppLocalizations.of(context)!.distance_since_service,
      prefixIcon: Icon(Icons.pin_outlined),
      suffixText: "km",
    ),
    validator: (value) => viewmodel.validateDistanceSinceService(context),
    onChanged: (value) =>
        viewmodel.setDistanceSinceService(int.tryParse(value) ?? 0),
  );
}

/// Builds the input field for maintenance notes
TextFormField _buildNotesField(
    AddMaintenanceViewmodel viewmodel, BuildContext context) {
  return TextFormField(
    keyboardType: TextInputType.multiline,
    minLines: 1,
    maxLines: 5,
    decoration: InputDecoration(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(24),
        ),
      ),
      labelText: AppLocalizations.of(context)!.notes,
      hintText: AppLocalizations.of(context)!.notes_hint,
      prefixIcon: Icon(Icons.edit_note),
    ),
    validator: (value) => viewmodel.validateNotes(context),
    onChanged: (value) => viewmodel.setNotes(value),
  );
}

/// Builds the app bar with title and back button
AppBar _buildAppBar(BuildContext context) {
  return AppBar(
    title: Text(AppLocalizations.of(context)!.add_maintenance),
    leading: IconButton(
      onPressed: () {
        context.pop();
      },
      icon: const Icon(Icons.arrow_back),
    ),
  );
}

/// Handles the submission of maintenance data
Future<void> _handleAddMaitenance(
    BuildContext context, AddMaintenanceViewmodel viewmodel) async {
  bool formsPassed = viewmodel.formKey.currentState!.validate();
  bool componentsPassed = viewmodel.validateComponents(context);
  if (formsPassed && componentsPassed) {
    try {
      await viewmodel.addMaintenance();
      if (context.mounted) {
        CustomSnackBar.show(
          context: context,
          message: AppLocalizations.of(context)!.save_maintenance_success,
          icon: Icons.check_circle,
        );
        context.pop();
      }
    } catch (error) {
      if (context.mounted) {
        CustomSnackBar.show(
          context: context,
          message: AppLocalizations.of(context)!.save_maintenance_fail,
          icon: Icons.error,
        );
        context.pop();
      }
    }
  }
}
