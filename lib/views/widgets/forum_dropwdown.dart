import 'package:flutter/material.dart';
import 'package:gearguard/models/forum_category_model.dart';
import 'package:gearguard/utils/get_localized_string.dart';
import 'package:gearguard/view_models/forum_viewmodel.dart';
import 'package:provider/provider.dart';

/// A widget that opens a dropdownmenu for selecting a forum category,
/// Used to filter all posts
class ForumDropwdown extends StatelessWidget {
  const ForumDropwdown({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ForumViewmodel>(
      builder: (context, viewmodel, child) {
        return Container(
          padding: EdgeInsets.only(left: 16, right: 16),
          decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(24)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<ForumCategoryModel>(
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: Theme.of(context).colorScheme.secondary,
              ),
              dropdownColor: Theme.of(context).colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(24),
              value: viewmodel.currentCategory,
              onChanged: (ForumCategoryModel? newValue) {
                if (newValue != null) {
                  viewmodel.setCategory(newValue);
                }
              },
              items: ForumCategoryModel.values
                  .map<DropdownMenuItem<ForumCategoryModel>>(
                (ForumCategoryModel value) {
                  return DropdownMenuItem<ForumCategoryModel>(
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
