import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class AppBannerSmall extends StatelessWidget {
  const AppBannerSmall({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 160,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: -50,
            child: SvgPicture.asset(
              'assets/images/graphic-1.svg',
            ),
          ),
          Positioned(
            top: 30,
            left: 10,
            child: Align(
              alignment: Alignment.topLeft,
              child: SvgPicture.asset(
                'assets/images/logo-chain.svg',
                width: 64,
                height: 64,
              ),
            ),
          )
        ],
      ),
    );
  }
}
