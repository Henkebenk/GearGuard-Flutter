import 'package:flutter/material.dart';

class GuideView extends StatelessWidget{
    const GuideView({Key? key}) : super(key:key);

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Guide"),
        ),
        body: const Center(child: Text("Guide"),)
      );
    }
}