import 'package:flutter/material.dart';
import 'package:gearguard/models/guide_category_model.dart';
import 'package:gearguard/utils/get_localized_string.dart';
import 'package:gearguard/view_models/guides_viewmodel.dart';
import 'package:provider/provider.dart';

/// A widget that opens a dropdownmenu for selecting a guide category,
/// Used to filter all guides
class GuideDropdown extends StatelessWidget {
  const GuideDropdown({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GuidesViewmodel>(
      builder: (context, viewmodel, child) {
        return Container(
          padding: EdgeInsets.only(left: 16, right: 16),
          decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(24)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<GuideCategoryModel>(
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: Theme.of(context).colorScheme.secondary,
              ),
              dropdownColor: Theme.of(context).colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(24),
              value: viewmodel.currentCategory,
              onChanged: (GuideCategoryModel? newValue) {
                if (newValue != null) {
                  viewmodel.setCategory(newValue);
                }
              },
              items: GuideCategoryModel.values
                  .map<DropdownMenuItem<GuideCategoryModel>>(
                (GuideCategoryModel value) {
                  return DropdownMenuItem<GuideCategoryModel>(
                    value: value,
                    child: Text(getLocalizedString(value.name, context)),
                  );
                },
              ).toList(),
            ),
          ),
        );
      },
    );
  }
}
