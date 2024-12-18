import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:gearguard/models/guide_category_model.dart';
import 'package:gearguard/utils/get_localized_string.dart';
import 'package:gearguard/view_models/guides_viewmodel.dart';
import 'package:gearguard/views/widgets/difficulty_indicator.dart';
import 'package:gearguard/views/widgets/guide_dropdown.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

class GuidesView extends StatelessWidget {
  const GuidesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.guides,
        ),
        actions: [
          GuideDropdown(),
          SizedBox(
            width: 8,
          )
        ],
      ),
      body: SafeArea(
        child: Consumer<GuidesViewmodel>(
          builder: (context, viewmodel, _) {
            return Padding(
              padding: const EdgeInsets.only(left: 8, right: 8),
              child: viewmodel.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : viewmodel.guides.isEmpty
                      ? _buildNoGuideMessage(
                          context, viewmodel.currentCategory!.name)
                      : ListView.separated(
                          separatorBuilder: (context, index) => const Divider(),
                          itemCount: viewmodel.guides.length,
                          itemBuilder: (context, index) {
                            final guide = viewmodel.guides[index];
                            print(guide.category);
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      title: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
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
                                    ),
                                    SizedBox(
                                      height: 8,
                                    ),
                                    // Replace the Row and Wrap with:
                                    Builder(
                                      builder: (context) => Row(
                                        children: [
                                          Text(
                                            "${guide.timeLength} min • ${getLocalizedString(guide.category.name, context)}",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                              fontSize: 12,
                                            ),
                                          ),
                                          Spacer(),
                                          Text(
                                            "${AppLocalizations.of(context)!.difficulty} ",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                              fontSize: 12,
                                            ),
                                          ),
                                          DifficultyIndicator(
                                              context: context,
                                              difficulty: guide.difficulty),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: 8,
                                    ),
                                    Builder(
                                      builder: (context) => Wrap(
                                        runSpacing: 4,
                                        spacing: 4,
                                        children: guide.tags
                                            .map(
                                              (tag) => Container(
                                                decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .surfaceContainerHigh),
                                                padding: EdgeInsets.fromLTRB(
                                                    8, 4, 8, 4),
                                                child: Text(
                                                  tag,
                                                  style: TextStyle(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurfaceVariant),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            );
          },
        ),
      ),
    );
  }

  String _getPreviewText(String content) {
    return content
        .replaceAll(RegExp(r'[#*`_\[\]\(\)]'), '')
        .trim()
        .split('\n')
        .first;
  }

  Widget _buildNoGuideMessage(BuildContext context, String categoryName) {
    return Center(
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
    );
  }
}
