import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gearguard/models/forum_post_model.dart';
import 'package:gearguard/models/forum_user_detail.dart';
import 'package:gearguard/utils/get_localized_string.dart';
import 'package:gearguard/utils/get_time_ago.dart';
import 'package:gearguard/view_models/forum_viewmodel.dart';
import 'package:gearguard/views/widgets/custom_snack_bar.dart';
import 'package:gearguard/views/widgets/forum_dropwdown.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ForumView extends StatelessWidget {
  const ForumView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.forum),
        actions: [
          ForumDropwdown(),
          SizedBox(
            width: 8,
          )
        ],
      ),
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
            return Padding(
              padding: const EdgeInsets.only(left: 8, right: 8),
              child: viewmodel.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : viewmodel.posts.isEmpty
                      ? _buildNoPostsMessage(
                          context, viewmodel.currentCategory?.name)
                      : ListView.separated(
                          separatorBuilder: (BuildContext context, int index) =>
                              const Divider(),
                          itemCount: viewmodel.posts.length,
                          itemBuilder: (context, index) {
                            final post = viewmodel.posts[index];
                            return Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: FutureBuilder<ForumUserDetail?>(
                                future:
                                    viewmodel.getForumUserDetails(post.userId),
                                builder: (context, snapshot) {
                                  Widget userImageWidget;
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    userImageWidget =
                                        const CircularProgressIndicator();
                                  } else if (snapshot.hasError) {
                                    userImageWidget = const Icon(Icons.error);
                                  } else if (snapshot.data == null) {
                                    userImageWidget = const Text("Error");
                                  } else if (snapshot.data!.imageUrl == '') {
                                    userImageWidget = CircleAvatar(
                                      radius: 42,
                                      child: Text(
                                        snapshot.data?.displayName[0] ?? 'N/A',
                                        style: TextStyle(
                                          fontSize: 12,
                                        ),
                                      ),
                                    );
                                  } else {
                                    userImageWidget = ClipRRect(
                                      borderRadius: BorderRadius.circular(64),
                                      child: Image.network(
                                          snapshot.data?.imageUrl ?? '',
                                          fit: BoxFit.cover),
                                    );
                                  }

                                  return Card(
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              SizedBox(
                                                width: 24,
                                                height: 24,
                                                child: userImageWidget,
                                              ),
                                              SizedBox(
                                                width: 4,
                                              ),
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Text(
                                                        snapshot.data
                                                                ?.displayName ??
                                                            '•••',
                                                        style: TextStyle(
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            fontSize: 12),
                                                      ),
                                                      Text(
                                                        " • ${getTimeAgo(post.createdAt, context)}",
                                                        style: TextStyle(
                                                            color: Theme.of(
                                                                    context)
                                                                .colorScheme
                                                                .onSurfaceVariant,
                                                            fontSize: 12),
                                                      )
                                                    ],
                                                  ),
                                                  Text(
                                                    getLocalizedString(
                                                        post.category.name,
                                                        context),
                                                    style: TextStyle(
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSurfaceVariant,
                                                        fontSize: 12),
                                                  )
                                                ],
                                              )
                                            ],
                                          ),
                                          ListTile(
                                            contentPadding: EdgeInsets.all(0),
                                            title: Text(
                                              post.title,
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w600),
                                            ),
                                            subtitle: Text(post.content),
                                            onTap: () {
                                              context
                                                  .go('/forum/post/${post.id}');
                                            },
                                          ),
                                          Row(
                                            children: [
                                              _buildLikeButton(
                                                  viewmodel, post, context),
                                              SizedBox(
                                                width: 8,
                                              ),
                                              _buidCommentButton(
                                                  viewmodel, post, context),
                                            ],
                                          )
                                        ],
                                      ),
                                    ),
                                  );
                                },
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

  Widget _buildNoPostsMessage(BuildContext context, String? category) {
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
              'assets/icons/no_posts.svg',
              colorFilter: ColorFilter.mode(
                Theme.of(context).colorScheme.secondary,
                BlendMode.srcIn,
              ),
            ),
            SizedBox(
              height: 32,
            ),
            Text(
              "${AppLocalizations.of(context)!.posts_not_found} ${getLocalizedString(category!, context)}",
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
    );
  }
}
