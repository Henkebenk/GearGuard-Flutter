import 'package:flutter/material.dart';
import 'package:gearguard/models/forum_category_model.dart';
import 'package:gearguard/utils/get_localized_string.dart';
import 'package:gearguard/view_models/create_post_viewmodel.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

/// A widget that opens a dropdownmenu for selecting a forum category,
/// Used when creating a new post
class ForumCategoryDropdown extends StatelessWidget {
  const ForumCategoryDropdown({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CreatePostViewmodel>(
      builder: (context, viewmodel, child) {
        return DropdownButtonFormField<ForumCategoryModel>(
          decoration: InputDecoration(
            prefixIcon: Icon(
              Icons.category,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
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
          value: viewmodel.selectedCategory,
          hint: Text(
            AppLocalizations.of(context)!.category,
          ),
          onChanged: (ForumCategoryModel? newValue) {
            if (newValue != null && newValue != ForumCategoryModel.all) {
              viewmodel.setCategory(newValue);
            }
          },
          items: ForumCategoryModel.values
              .where((category) => category != ForumCategoryModel.all)
              .map<DropdownMenuItem<ForumCategoryModel>>(
            (ForumCategoryModel value) {
              return DropdownMenuItem<ForumCategoryModel>(
                value: value,
                child: Text(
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
