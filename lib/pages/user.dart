import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../viewmodel.dart';
import '../model.dart';
import '../widgets/app_banner_small.dart';

class UserPage extends StatelessWidget {
  const UserPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppBannerSmall(),
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16),
            child: Text(
              "My Bikes",
              style: const TextStyle(fontSize: 32.0, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
