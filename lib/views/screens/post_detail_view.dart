import 'package:flutter/material.dart';
import 'package:gearguard/models/comment_model.dart';
import 'package:gearguard/models/forum_post_model.dart';
import 'package:gearguard/models/forum_user_detail_model.dart';
import 'package:gearguard/utils/get_localized_string.dart';
import 'package:gearguard/utils/get_time_ago.dart';
import 'package:gearguard/views/widgets/custom_snack_bar.dart';
import 'package:gearguard/views/widgets/text_divider.dart';
import 'package:go_router/go_router.dart';
import 'package:gearguard/view_models/post_detail_viewmodel.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

/// A view for displaying the details of a user post
class PostDetailView extends StatelessWidget {
  final String postId;

  const PostDetailView({super.key, required this.postId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: Consumer<PostDetailViewmodel>(
        builder: (context, viewmodel, _) {
          // Displays loading indicator or error message if guide does not exist
          if (viewmodel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final post = viewmodel.getCurrentPost(postId);
          if (post == null) {
            return const Center(child: Text('Post not found'));
          }

          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildPostHeader(context, viewmodel, post),
                          const SizedBox(height: 16),
                          _buildPostContent(context, post),
                          const SizedBox(height: 16),
                          _buildInteractionButtons(context, viewmodel),
                          const SizedBox(height: 16),
                          _buildCommentsList(context, viewmodel, post),
                        ],
                      ),
                    ),
                  ),
                ),
                _buildCommentInput(context, viewmodel),
              ],
            ),
          );
        },
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(AppLocalizations.of(context)!.post),
      leading: IconButton(
        onPressed: () => context.pop(),
        icon: const Icon(Icons.arrow_back),
      ),
    );
  }

  Widget _buildPostHeader(BuildContext context, PostDetailViewmodel viewmodel,
      ForumPostModel post) {
    final authorDetails = viewmodel.getUserDetails(post.userId);

    return Row(
      children: [
        SizedBox(
          width: 40,
          height: 40,
          child: _buildUserAvatar(authorDetails),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    authorDetails?.displayName ?? '•••',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface),
                  ),
                  Text(
                    ' • ${getTimeAgo(post.createdAt, context)}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Text(
                getLocalizedString(post.category.name, context),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Builds the content of the post, including title and body
  Widget _buildPostContent(BuildContext context, ForumPostModel post) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          post.title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          post.content,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  /// Builds interaction buttons for liking the post
  Widget _buildInteractionButtons(
      BuildContext context, PostDetailViewmodel viewmodel) {
    return Row(
      children: [
        _buildLikeButton(viewmodel, context),
        const SizedBox(width: 8),
        _buildCommentButton(context, viewmodel),
      ],
    );
  }

  /// Disabled comment button, only to display number of comments
  OutlinedButton _buildCommentButton(
      BuildContext context, PostDetailViewmodel viewmodel) {
    return OutlinedButton(
      style: ButtonStyle(
        padding: const WidgetStatePropertyAll<EdgeInsets>(
          EdgeInsets.all(0),
        ),
      ),
      onPressed: null,
      child: Row(
        children: [
          Icon(
            Icons.comment_outlined,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(viewmodel.post?.comments.length.toString() ?? '0'),
        ],
      ),
    );
  }

  /// Builds the button for liking a user post
  OutlinedButton _buildLikeButton(
      PostDetailViewmodel viewmodel, BuildContext context) {
    return OutlinedButton(
      style: ButtonStyle(
        padding: const WidgetStatePropertyAll<EdgeInsets>(
          EdgeInsets.all(0),
        ),
      ),
      onPressed: () async {
        try {
          await viewmodel.toggleLike();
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
            viewmodel.isLikedByCurrentUser()
                ? Icons.thumb_up
                : Icons.thumb_up_outlined,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(viewmodel.getLikeCount().toString()),
        ],
      ),
    );
  }

  /// Builds the list of comments a post has
  Widget _buildCommentsList(
    BuildContext context,
    PostDetailViewmodel viewmodel,
    ForumPostModel post,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextDivider(
          text: AppLocalizations.of(context)!.comments,
          leftDiv: false,
        ),
        const SizedBox(height: 16),
        ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: post.comments.length,
          separatorBuilder: (context, index) => const Divider(height: 32),
          itemBuilder: (context, index) {
            final comment = post.comments[index];
            final authorDetails = viewmodel.getUserDetails(comment.userId);

            return _buildCommentItem(
              context,
              comment,
              authorDetails,
            );
          },
        ),
      ],
    );
  }

  /// Build an individual post item
  Widget _buildCommentItem(
    BuildContext context,
    CommentModel comment,
    ForumUserDetailModel? author,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: _buildUserAvatar(author),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    author?.displayName ?? '•••',
                    style: TextStyle(
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    ' • ${getTimeAgo(comment.createdAt, context)}',
                    style: TextStyle(
                      height: 1.2,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                comment.content,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Buidls input field for commenting
  Widget _buildCommentInput(
      BuildContext context, PostDetailViewmodel viewmodel) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
      ),
      child: Form(
        key: viewmodel.formKey,
        child: Row(
          children: [
            Expanded(
              child: TextFormField(
                focusNode: viewmodel.commentFocusNode,
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)!.write_comment,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                validator: (value) => viewmodel.validateComment(context, value),
                onChanged: viewmodel.setNewCommentText,
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () async {
                try {
                  await viewmodel.addComment();
                } catch (error) {
                  if (context.mounted) {
                    CustomSnackBar.show(
                      context: context,
                      message: "Failed to add comment",
                      icon: Icons.error,
                    );
                  }
                }
              },
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a users avatar icon based on imageUrl,
  /// If user does not have an image display he users initial
  Widget _buildUserAvatar(ForumUserDetailModel? userDetails) {
    if (userDetails == null) {
      return const CircularProgressIndicator();
    }

    if (userDetails.imageUrl.isEmpty) {
      return CircleAvatar(
        child: Text(
          userDetails.displayName[0],
          style: const TextStyle(fontSize: 12),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(64),
      child: Image.network(
        userDetails.imageUrl,
        fit: BoxFit.cover,
      ),
    );
  }
}
