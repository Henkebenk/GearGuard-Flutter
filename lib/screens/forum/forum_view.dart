import 'package:flutter/material.dart';

class ForumView extends StatelessWidget{
    const ForumView({Key? key}) : super(key:key);

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Forum"),
        ),
        body: const Center(child: Text("Forum"),)
      );
    }
}