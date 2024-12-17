import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:gearguard/view_models/guide_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

class GuideView extends StatelessWidget {
  final String guideId;
  const GuideView({super.key, required this.guideId});

  @override
  Widget build(BuildContext context) {
    return Consumer<GuideViewmodel>(
      builder: (context, viewmodel, _) {
        final currentGuide = viewmodel.getCurrentGuide(guideId);

        if (viewmodel.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (currentGuide == null) {
          return const Scaffold(
            body: Center(child: Text('Guide not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(currentGuide.title),
            leading: IconButton(
              icon: Icon(Icons.arrow_back),
              onPressed: () {
                viewmodel.clearCurrentGuide();
                context.pop();
              },
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MarkdownBody(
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
                          backgroundColor: Colors.black12,
                          color: Colors.redAccent,
                          fontFamily: 'Courier',
                        ),
                        blockquote: TextStyle(
                          color: Colors.deepPurple,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
