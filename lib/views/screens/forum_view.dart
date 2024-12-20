import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gearguard/models/forum_post_model.dart';
import 'package:gearguard/models/forum_user_detail_model.dart';
import 'package:gearguard/utils/get_localized_string.dart';
import 'package:gearguard/utils/get_time_ago.dart';
import 'package:gearguard/view_models/forum_viewmodel.dart';
import 'package:gearguard/views/widgets/custom_snack_bar.dart';
import 'package:gearguard/views/widgets/forum_dropwdown.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// A view for viewing user-posted posts on the community forum
class ForumView extends StatelessWidget {
  const ForumView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      floatingActionButton: ElevatedButton(
        onPressed: () => context.go('/forum/create'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
          foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
        ),
        child: const Icon(Icons.edit),
      ),
      body: SafeArea(
        child: Consumer<ForumViewmodel>(
          builder: (context, viewmodel, _) {
            return _buildForumContent(viewmodel, context);
          },
        ),
      ),
    );
  }

  /// Builds the app bar with title and back button
  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(AppLocalizations.of(context)!.forum),
      actions: [
        // Dropdown for filtering by category
        ForumDropwdown(),
        SizedBox(
          width: 8,
        )
      ],
    );
  }

  /// Builds the main content of the Forum view
  Padding _buildForumContent(ForumViewmodel viewmodel, BuildContext context) {
    return Padding(
        padding: const EdgeInsets.only(left: 8, right: 8),
        child: Column(
          children: [
            _buildSearchField(context, viewmodel),
            Expanded(
              child: viewmodel.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : viewmodel.posts.isEmpty
                      ? _buildNoPostsMessage(
                          context, viewmodel.currentCategory?.name, viewmodel)
                      : _buildPostsSection(viewmodel),
            ),
          ],
        ));
  }

  /// Builds a field for searching posts by a keyword
  Padding _buildSearchField(BuildContext context, ForumViewmodel viewmodel) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context)!.search,
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24.0),
          ),
        ),
        onChanged: viewmodel.setSearchTerm,
      ),
    );
  }

  /// Builds the list of posts
  ListView _buildPostsSection(ForumViewmodel viewmodel) {
    return ListView.separated(
      separatorBuilder: (BuildContext context, int index) => const Divider(),
      itemCount: viewmodel.posts.length,
      itemBuilder: (context, index) {
        final post = viewmodel.posts[index];
        final userDetail = viewmodel.getUserDetails(post.userId);

        // Sets an avatar icon based on the user profile image,
        // If none exists, use the display name initials
        Widget userImageWidget;
        if (userDetail == null) {
          userImageWidget = const Icon(Icons.error);
        } else if (userDetail.imageUrl == '') {
          userImageWidget = CircleAvatar(
            radius: 42,
            child: Text(
              userDetail.displayName[0],
              style: TextStyle(fontSize: 12),
            ),
          );
        } else {
          userImageWidget = ClipRRect(
            borderRadius: BorderRadius.circular(64),
            child: Image.network(userDetail.imageUrl, fit: BoxFit.cover),
          );
        }

        return _buildPostItem(
            userImageWidget, userDetail, post, context, viewmodel);
      },
    );
  }

  /// Builds an individuald post item
  Card _buildPostItem(Widget userImageWidget, ForumUserDetailModel? userDetail,
      ForumPostModel post, BuildContext context, ForumViewmodel viewmodel) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                _buildUserAvatar(userImageWidget),
                SizedBox(width: 4),
                _buildAuthorDetails(userDetail, post, context)
              ],
            ),
            _buildPostBody(post, context),
            Row(
              children: [
                _buildLikeButton(viewmodel, post, context),
                SizedBox(width: 8),
                _buidCommentButton(viewmodel, post, context),
              ],
            )
          ],
        ),
      ),
    );
  }

  // Builds the body of the individual post
  ListTile _buildPostBody(ForumPostModel post, BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.all(0),
      title: Text(
        post.title,
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(post.content),
      onTap: () {
        context.go('/forum/post/${post.id}');
      },
    );
  }

  /// Builds a field for the author details
  Column _buildAuthorDetails(ForumUserDetailModel? userDetail,
      ForumPostModel post, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              userDetail?.displayName ?? '•••',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
            Text(
              " • ${getTimeAgo(post.createdAt, context)}",
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12),
            )
          ],
        ),
        Text(
          getLocalizedString(post.category.name, context),
          style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12),
        )
      ],
    );
  }

  // Builds the avatar icon for the user, based on
  SizedBox _buildUserAvatar(Widget userImageWidget) {
    return SizedBox(
      width: 24,
      height: 24,
      child: userImageWidget,
    );
  }

  // Builds a button for the post comment
  OutlinedButton _buidCommentButton(
      ForumViewmodel viewmodel, ForumPostModel post, BuildContext context) {
    return OutlinedButton(
      style: ButtonStyle(
        padding: WidgetStatePropertyAll<EdgeInsets>(EdgeInsets.all(0)),
      ),
      onPressed: () => {},
      child: Row(
        children: [
          Icon(
            Icons.comment_outlined,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          SizedBox(
            width: 4,
          ),
          Text(post.comments.length.toString())
        ],
      ),
    );
  }

  // Builds a button for the post like
  OutlinedButton _buildLikeButton(
      ForumViewmodel viewmodel, ForumPostModel post, BuildContext context) {
    return OutlinedButton(
      style: ButtonStyle(
        padding: WidgetStatePropertyAll<EdgeInsets>(EdgeInsets.all(0)),
      ),
      onPressed: () async {
        try {
          await viewmodel.toggleLike(post.id);
        } catch (error) {
          if (context.mounted) {
            CustomSnackBar.show(
              context: context,
              message: "Failed to like post",
              icon: Icons.error,
            );
          }
        }
      },
      child: Row(
        children: [
          Icon(
            viewmodel.isLikedByCurrentUser(post.id)
                ? Icons.thumb_up
                : Icons.thumb_up_outlined,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          SizedBox(width: 4),
          Text(post.likedBy.length.toString())
        ],
      ),
    );
  }

  // Builds placeholder for when no posts exists for the selected category
  Widget _buildNoPostsMessage(
      BuildContext context, String? category, ForumViewmodel viewmodel) {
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
                'assets/icons/no_posts.svg',
                colorFilter: ColorFilter.mode(
                  Theme.of(context).colorScheme.secondary,
                  BlendMode.srcIn,
                ),
              ),
              SizedBox(
                height: 32,
              ),
              (viewmodel.searchTerm.isEmpty)
                  ? Text(
                      AppLocalizations.of(context)!.posts_not_found(
                          getLocalizedString(category!, context)),
                      style: TextStyle(
                        fontSize: 24,
                      ),
                      textAlign: TextAlign.center,
                    )
                  : Text(
                      AppLocalizations.of(context)!.posts_not_found_searh(
                          getLocalizedString(category!, context),
                          viewmodel.searchTerm),
                      style: TextStyle(
                        fontSize: 24,
                      ),
                      textAlign: TextAlign.center,
                    ),
              SizedBox(
                height: 16,
              ),
              Directionality(
                textDirection: TextDirection.rtl,
                child: ElevatedButton.icon(
                  onPressed: () => context.go('/forum/create'),
                  label: Text(AppLocalizations.of(context)!.first_to_post),
                  icon: Icon(Icons.edit),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
