import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class GuideView extends StatelessWidget {
  const GuideView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Guide')),
      body: Center(
        child: Column(
          children: [
            _buildNoGuideMessage(context)
          ],
        )
      )
    );
  }

  Widget _buildNoGuideMessage(BuildContext context) {
    return Center(
      child: Column(
        children: [
          SizedBox(
            height: 64,
          ),
          SvgPicture.asset(
            height: 56,
            'assets/icons/guide.svg',
            colorFilter: ColorFilter.mode(
              Theme.of(context).colorScheme.secondary,
              BlendMode.srcIn,
            ),
          ),
          SizedBox(
            height: 32,
          ),
          Text(
            AppLocalizations.of(context)!.guides_not_found,
            style: TextStyle(
              fontSize: 24,
            ),
          ),
        ],
      ),
    );
  }
}