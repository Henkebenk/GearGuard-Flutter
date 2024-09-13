import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class AppBannerLarge extends StatelessWidget {
  const AppBannerLarge({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 240,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            child: SvgPicture.asset(
              'assets/images/graphic-1.svg',
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: SvgPicture.asset(
              'assets/images/graphic-2.svg',
            ),
          ),
          Positioned.fill(
              top: 30,
              child: Align(
                alignment: Alignment.topCenter,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      'assets/images/logo-chain.svg',
                      width: 64,
                      height: 64,
                    ),
                    SvgPicture.asset(
                      'assets/images/logo-text.svg',
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
