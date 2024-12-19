import 'package:flutter/material.dart';
import 'package:gearguard/view_models/create_post_viewmodel.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:gearguard/views/widgets/custom_snack_bar.dart';
import 'package:gearguard/views/widgets/forum_category_dropdown.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// A view for creating new forum posts.
class CreatePostView extends StatelessWidget {
  const CreatePostView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildCreatePostContent(),
          ),
        ),
      ),
    );
  }

  /// Builds the main content structure of the Create Post view
  Widget _buildCreatePostContent() {
    return Consumer<CreatePostViewmodel>(
      builder: (context, viewmodel, _) {
        if (viewmodel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return Form(
          key: viewmodel.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCategoryDropdown(viewmodel, context),
              const SizedBox(height: 16),
              _buildTitleField(viewmodel, context),
              const SizedBox(height: 16),
              _buildContentField(viewmodel, context),
              const SizedBox(height: 24),
              _buildCreatePostButton(context, viewmodel),
            ],
          ),
        );
      },
    );
  }

  /// Builds the dropdown for selecting post category
  Widget _buildCategoryDropdown(
      CreatePostViewmodel viewmodel, BuildContext context) {
    return const ForumCategoryDropdown();
  }

  /// Builds the input field for post title
  TextFormField _buildTitleField(
    CreatePostViewmodel viewmodel,
    BuildContext context,
  ) {
    return TextFormField(
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.abc),
        labelText: AppLocalizations.of(context)!.title,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      validator: (value) => viewmodel.validateTitle(context, value),
      onChanged: viewmodel.setTitle,
    );
  }

  /// Builds the input field for post content
  TextFormField _buildContentField(
    CreatePostViewmodel viewmodel,
    BuildContext context,
  ) {
    return TextFormField(
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.notes),
        labelText: AppLocalizations.of(context)!.content,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      maxLines: 8,
      validator: (value) => viewmodel.validateContent(context, value),
      onChanged: viewmodel.setContent,
    );
  }

  /// Builds the publish button for submitting the post
  Widget _buildCreatePostButton(
    BuildContext context,
    CreatePostViewmodel viewmodel,
  ) {
    return Center(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
        ),
        onPressed: () => _handleCreatePost(context, viewmodel),
        child: Text(AppLocalizations.of(context)!.publish_post),
      ),
    );
  }

  /// Builds the app bar with title and back button
  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(AppLocalizations.of(context)!.create_post),
      leading: IconButton(
        onPressed: () => context.pop(),
        icon: const Icon(Icons.arrow_back),
      ),
    );
  }

  /// Handles the submission of a new post
  Future<void> _handleCreatePost(
    BuildContext context,
    CreatePostViewmodel viewmodel,
  ) async {
    if (viewmodel.formKey.currentState!.validate()) {
      try {
        await viewmodel.createPost();
        if (context.mounted) {
          CustomSnackBar.show(
            context: context,
            message: 'Post created successfully',
            icon: Icons.check_circle,
          );
          context.pop();
        }
      } catch (error) {
        if (context.mounted) {
          CustomSnackBar.show(
            context: context,
            message: 'Failed to create post',
            icon: Icons.error,
          );
        }
      }
    }
  }
}
