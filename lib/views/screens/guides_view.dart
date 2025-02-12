import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:gearguard/models/guide_model.dart';
import 'package:gearguard/utils/get_localized_string.dart';
import 'package:gearguard/view_models/guides_viewmodel.dart';
import 'package:gearguard/views/widgets/difficulty_indicator.dart';
import 'package:gearguard/views/widgets/guide_dropdown.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

/// A view for displaying a list of all guides
class GuidesView extends StatelessWidget {
  const GuidesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GuidesViewmodel>(builder: (context, viewmodel, _) {
      // Displays loading indicator while waiting for the guides to load in
      if (viewmodel.isLoading) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }
      return Scaffold(
        appBar: _buildAppBar(context),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(left: 8, right: 8),
            child: viewmodel.guides.isEmpty
                ? _buildNoGuideMessage(context, viewmodel.currentCategory!.name)
                : _buildGuidesContent(viewmodel),
          ),
        ),
      );
    });
  }

  /// Builds the main content of the Guides view and presents guides in a list
  ListView _buildGuidesContent(GuidesViewmodel viewmodel) {
    return ListView.separated(
      separatorBuilder: (context, index) => const Divider(),
      itemCount: viewmodel.guides.length,
      itemBuilder: (context, index) {
        final guide = viewmodel.guides[index];
        return _buildGuideItem(guide, context);
      },
    );
  }

  /// Builds a single guide item
  Card _buildGuideItem(GuideModel guide, BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGuideBody(guide, context),
            SizedBox(
              height: 8,
            ),
            _buildGuideDetails(guide),
            SizedBox(
              height: 8,
            ),
            _buildTagSection(guide),
          ],
        ),
      ),
    );
  }

  /// Builds the guide details such as time consumption, complexity and category
  Builder _buildGuideDetails(GuideModel guide) {
    return Builder(
      builder: (context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Text(
              "${guide.timeLength} min • ${getLocalizedString(guide.category.name, context)}",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ),
          Row(
            children: [
              Text(
                "${AppLocalizations.of(context)!.difficulty} ",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
              DifficultyIndicator(
                  context: context, difficulty: guide.difficulty),
            ],
          ),
        ],
      ),
    );
  }

  /// Build the guide title and preview of the body
  ListTile _buildGuideBody(GuideModel guide, BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            guide.title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
          SizedBox(
            height: 8,
          ),
        ],
      ),
      subtitle: Text(
        _getPreviewText(guide.content),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () {
        context.go('/guides/${guide.id}');
      },
    );
  }

  /// Builds the app bar with title and back button
  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(
        AppLocalizations.of(context)!.guides,
      ),
      actions: [
        GuideDropdown(),
        SizedBox(
          width: 8,
        )
      ],
    );
  }

  /// Builds section for the guides tags
  Builder _buildTagSection(GuideModel currentGuide) {
    return Builder(
      builder: (context) => Wrap(
        runSpacing: 4,
        spacing: 4,
        children: List.generate(
          currentGuide.tags.length,
          (index) => _buildTag(context, currentGuide.tags[index]),
        ),
      ),
    );
  }

  /// Builds single tag item
  Widget _buildTag(BuildContext context, String tag) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
      ),
      padding: EdgeInsets.fromLTRB(8, 4, 8, 4),
      child: Text(
        tag,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  /// Removes any Markdown symbols to preview the guide body
  String _getPreviewText(String content) {
    return content
        .replaceAll(RegExp(r'[#*`_\[\]\(\)]'), '')
        .trim()
        .split('\n')
        .first;
  }

  /// Placeholder to display when no guides exist in the selected category
  Widget _buildNoGuideMessage(BuildContext context, String categoryName) {
    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.only(left: 8, right: 8),
          child: Column(
            children: [
              SizedBox(
                height: 64,
              ),
              SvgPicture.asset(
                height: 56,
                'assets/icons/guide.svg',
                colorFilter: ColorFilter.mode(
                  Theme.of(context).colorScheme.secondary,
                  BlendMode.srcIn,
                ),
              ),
              SizedBox(
                height: 32,
              ),
              Text(
                "${AppLocalizations.of(context)!.guides_not_found} ${getLocalizedString(categoryName, context)}",
                style: TextStyle(
                  fontSize: 24,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
