import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gearguard/models/forum_user_detail.dart';
import 'package:gearguard/utils/get_localized_string.dart';
import 'package:gearguard/view_models/forum_viewmodel.dart';
import 'package:gearguard/views/widgets/forum_dropwdown.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:gearguard/utils/camel_case_to_readable.dart';
import 'dart:math';

class ForumView extends StatelessWidget {
  const ForumView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Forum'),
        actions: [ForumDropwdown(), SizedBox(width: 8,)],
      ),
      floatingActionButton: ElevatedButton(
        onPressed: () => context.go('/forum'),
        child: const Icon(Icons.edit),
      ),
      body: SafeArea(
        child: Consumer<ForumViewmodel>(
          builder: (context, viewmodel, _) {
            return Padding(
              padding: const EdgeInsets.only(left: 8,right: 8),
              child: viewmodel.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : viewmodel.posts.isEmpty
                      ? _buildNoPostsMessage(context, viewmodel.currentCategory?.name)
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
                                  var rng = Random();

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
                                                        " • ${_getTimeAgo(post.createdAt, context)}",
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
                                                    getLocalizedString(post.category.name,context),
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
                                                fontWeight: FontWeight.w600
                                              ),
                                            ),
                                            subtitle: Text(post.content),
                                            onTap: () {
                                              // Navigate to post details
                                            },
                                          ),
                                          Row(
                                            children: [
                                              OutlinedButton(
                                                style: ButtonStyle(
                                                  padding:
                                                      WidgetStatePropertyAll<
                                                              EdgeInsets>(
                                                          EdgeInsets.all(0)),
                                                ),
                                                onPressed: () => {},
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      Icons.thumb_up_outlined,
                                                      size: 16,
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                                    SizedBox(
                                                      width: 4,
                                                    ),
                                                    Text(rng
                                                        .nextInt(10)
                                                        .toString())
                                                  ],
                                                ),
                                              ),
                                              SizedBox(
                                                width: 8,
                                              ),
                                              OutlinedButton(
                                                style: ButtonStyle(
                                                  padding:
                                                      WidgetStatePropertyAll<
                                                              EdgeInsets>(
                                                          EdgeInsets.all(0)),
                                                ),
                                                onPressed: () => {},
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      Icons.comment_outlined,
                                                      size: 16,
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                                    SizedBox(
                                                      width: 4,
                                                    ),
                                                    Text(rng
                                                        .nextInt(5)
                                                        .toString())
                                                  ],
                                                ),
                                              ),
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

  Widget _buildNoPostsMessage(BuildContext context, String? category) {
    return Center(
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
              onPressed: () => context.go('/profile'),
              label: Text(AppLocalizations.of(context)!.first_to_post),
              icon:Icon(Icons.edit),
            ),
          )
        ],
      ),
    );
  }

  String _getTimeAgo(DateTime timeThen, BuildContext context) {
    DateTime timeNow = DateTime.now();
    int timeAgo = timeNow.difference(timeThen).inMinutes;

    if (timeAgo <= 1) {
      return AppLocalizations.of(context)!.time_just_now;
    } else if (timeAgo < 60) {
      return "$timeAgo ${AppLocalizations.of(context)!.time_min_ago}";
    } else if (timeAgo < 1440) {
      return "${(timeAgo / 60).round()} ${AppLocalizations.of(context)!.time_hour_ago}";
    } else if (timeAgo < 43829.0639) {
      return "${(timeAgo / 60).round()} ${AppLocalizations.of(context)!.time_days_ago}";
    } else if (timeAgo < 525948.766) {
      return "${(timeAgo / 43829.0639).round()} ${AppLocalizations.of(context)!.time_months_ago}";
    } else {
      return "${(timeAgo / 525948.766).round()} ${AppLocalizations.of(context)!.time_years_ago}";
    }
  }
}
