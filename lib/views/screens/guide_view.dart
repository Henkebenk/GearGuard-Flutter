import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:gearguard/models/guide_model.dart';
import 'package:gearguard/utils/get_localized_string.dart';
import 'package:gearguard/view_models/guide_viewmodel.dart';
import 'package:gearguard/views/widgets/difficulty_indicator.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

/// A view for displaying a specific guide using Flutter Markdown
class GuideView extends StatelessWidget {
  final String guideId;
  const GuideView({super.key, required this.guideId});

  @override
  Widget build(BuildContext context) {
    return Consumer<GuideViewmodel>(
      builder: (context, viewmodel, _) {
        final currentGuide = viewmodel.getCurrentGuide(guideId);

        // Displays loading indicator or error message if guide does not exist
        if (viewmodel.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (currentGuide == null) {
          return Scaffold(
            body: Center(
                child: Text(AppLocalizations.of(context)!.guides_not_found)),
          );
        }

        return Scaffold(
          appBar: _buildAppBar(context, viewmodel),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.only(left: 8, right: 8),
                child: _buildGuideContent(currentGuide, context),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Builds the main content of the Guide view
  Card _buildGuideContent(GuideModel currentGuide, BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12.0, 16, 12, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              currentGuide.title,
              style: TextStyle(fontSize: 24),
            ),
            _buildTimeCatDifficultySection(currentGuide, context),
            SizedBox(
              height: 16,
            ),
            _buildGuideBody(currentGuide, context),
            SizedBox(
              height: 32,
            ),
            _buildAuthorDetails(context, currentGuide),
            SizedBox(
              height: 16,
            ),
            _buildTagSection(currentGuide),
          ],
        ),
      ),
    );
  }

  /// Builds the app bar with title and back button
  AppBar _buildAppBar(BuildContext context, GuideViewmodel viewmodel) {
    return AppBar(
      title: Text(AppLocalizations.of(context)!.guide),
      leading: IconButton(
        icon: Icon(Icons.arrow_back),
        onPressed: () {
          viewmodel.clearCurrentGuide();
          context.pop();
        },
      ),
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

  /// Builds a single tag item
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

  /// Builds section for length of guide, category and difficulty
  Row _buildTimeCatDifficultySection(
      GuideModel currentGuide, BuildContext context) {
    return Row(
      children: [
        Text(
          "${currentGuide.timeLength} min • ${getLocalizedString(currentGuide.category.name, context)}",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        Spacer(),
        Text(
          "${AppLocalizations.of(context)!.difficulty} ",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        DifficultyIndicator(
          context: context,
          difficulty: currentGuide.difficulty,
        ),
      ],
    );
  }

  /// Builds section for details about author and timestamps
  Column _buildAuthorDetails(BuildContext context, GuideModel currentGuide) {
    return Column(
      children: [
        Row(
          children: [
            Text(
              "${AppLocalizations.of(context)!.published} ${DateFormat('yyyy-MM-dd').format(currentGuide.createdAt)} ${AppLocalizations.of(context)!.by} ",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
            Text(
              currentGuide.author,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
                fontSize: 12,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Text(
              "${AppLocalizations.of(context)!.last_updated} ${DateFormat('yyyy-MM-dd').format(currentGuide.updatedAt)}",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Builds the body of the guide and styles it using Flutter Markdown package
  MarkdownBody _buildGuideBody(GuideModel currentGuide, BuildContext context) {
    return MarkdownBody(
      data: currentGuide.content,
      selectable: true,
      styleSheet: MarkdownStyleSheet(
        p: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        h1: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
        ),
        h2: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
        ),
        h3: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
        ),
        code: TextStyle(
          fontFamily: 'Courier',
        ),
        blockquote: TextStyle(
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}
