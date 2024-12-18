import 'package:flutter/material.dart';
import 'package:gearguard/models/comment_model.dart';
import 'package:gearguard/models/forum_post_model.dart';
import 'package:gearguard/models/forum_user_detail.dart';
import 'package:gearguard/utils/get_localized_string.dart';
import 'package:gearguard/utils/get_time_ago.dart';
import 'package:gearguard/views/widgets/custom_snack_bar.dart';
import 'package:gearguard/views/widgets/text_divider.dart';
import 'package:go_router/go_router.dart';
import 'package:gearguard/view_models/post_detail_viewmodel.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

class PostDetailView extends StatelessWidget {
  final String postId;

  const PostDetailView({super.key, required this.postId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.post),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: Consumer<PostDetailViewmodel>(
        builder: (context, viewmodel, _) {
          return FutureBuilder<ForumPostModel?>(
            future: viewmodel.getCurrentPost(postId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final currentPost = snapshot.data;
              if (currentPost == null) {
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
                              _buildPostHeader(context, viewmodel),
                              const SizedBox(height: 16),
                              _buildPostContent(context, currentPost),
                              const SizedBox(height: 16),
                              _buildInteractionButtons(context, viewmodel),
                              const SizedBox(height: 16),
                              _buildCommentsList(context, viewmodel),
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
          );
        },
      ),
    );
  }

  Widget _buildPostHeader(BuildContext context, PostDetailViewmodel viewmodel) {
    return Row(
      children: [
        SizedBox(
          width: 40,
          height: 40,
          child: _buildAuthorAvatar(viewmodel.postAuthor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    viewmodel.postAuthor?.displayName ?? '•••',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface),
                  ),
                  Text(
                    ' • ${getTimeAgo(viewmodel.post!.createdAt, context)}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Text(
                getLocalizedString(viewmodel.post!.category.name, context),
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

  Widget _buildInteractionButtons(
      BuildContext context, PostDetailViewmodel viewmodel) {
    return Row(
      children: [
        OutlinedButton(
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
        ),
        const SizedBox(width: 8),
        OutlinedButton(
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
        ),
      ],
    );
  }

  Widget _buildCommentsList(
      BuildContext context, PostDetailViewmodel viewmodel) {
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
          itemCount: viewmodel.post?.comments.length ?? 0,
          separatorBuilder: (context, index) => const Divider(height: 32),
          itemBuilder: (context, index) {
            final comment = viewmodel.post!.comments[index];
            return FutureBuilder<ForumUserDetail?>(
              future: viewmodel.getCommentAuthorDetails(comment.userId),
              builder: (context, snapshot) {
                return _buildCommentItem(
                  context,
                  comment,
                  snapshot.data,
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildCommentItem(
    BuildContext context,
    CommentModel comment,
    ForumUserDetail? author,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: _buildAuthorAvatar(author),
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
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.write_comment,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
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
    );
  }

  Widget _buildAuthorAvatar(ForumUserDetail? author) {
    if (author == null) {
      return const CircularProgressIndicator();
    }

    if (author.imageUrl.isEmpty) {
      return CircleAvatar(
        child: Text(
          author.displayName[0],
          style: const TextStyle(fontSize: 12),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(64),
      child: Image.network(
        author.imageUrl,
        fit: BoxFit.cover,
      ),
    );
  }
}
