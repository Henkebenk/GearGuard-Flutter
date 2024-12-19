import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gearguard/models/component_category_model.dart';
import 'package:gearguard/utils/get_localized_string.dart';
import 'package:gearguard/view_models/add_component_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// A widget that opens a dropdownmeny to select a category
class CategoryDropdown extends StatelessWidget {
  const CategoryDropdown({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AddComponentViewmodel>(
      builder: (context, viewmodel, child) {
        return DropdownButtonFormField<ComponentCategoryModel>(
          decoration: InputDecoration(
            prefixIcon: Padding(
              padding: const EdgeInsets.all(12.0),
              child: viewmodel.currentCategory == null
                  ? Icon(Icons.category)
                  : SvgPicture.asset(
                      'assets/icons/component_categories/${viewmodel.currentCategory!.name}.svg',
                      height: 24,
                      width: 24,
                      colorFilter: ColorFilter.mode(
                        Theme.of(context).colorScheme.onSurfaceVariant,
                        BlendMode.srcIn,
                      ),
                    ),
            ),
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
          value: viewmodel.currentCategory,
          hint: Text(
            AppLocalizations.of(context)!.category,
          ),
          onChanged: (ComponentCategoryModel? newValue) {
            if (newValue != null) {
              viewmodel.setCategory(newValue);
            }
          },
          items: ComponentCategoryModel.values
              .map<DropdownMenuItem<ComponentCategoryModel>>(
            (ComponentCategoryModel value) {
              return DropdownMenuItem<ComponentCategoryModel>(
                value: value,
                child: Text(
                  // Convert to readable format
                  getLocalizedString(value.name, context),
                  style: TextStyle(
                    fontWeight: FontWeight.w300,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              );
            },
          ).toList(),
          validator: (value) => viewmodel.validateCategory(context, value),
        );
      },
    );
  }
}
