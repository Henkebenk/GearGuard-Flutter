import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gearguard/view_models/change_password_viewmodel.dart';
import 'package:gearguard/views/widgets/custom_snack_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

class LinkStravaView extends StatelessWidget {
  const LinkStravaView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: _buildLinkStravaContent(),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(AppLocalizations.of(context)!.link_strava),
      leading: IconButton(
        onPressed: () => context.pop(),
        icon: const Icon(Icons.arrow_back),
      ),
    );
  }

  Widget _buildLinkStravaContent() {
    return Consumer<ChangePasswordViewmodel>(
      builder: (context, viewmodel, _) {
        return SingleChildScrollView(
          child: _buildLinkStravaForm(viewmodel, context),
        );
      },
    );
  }

  Widget _buildLinkStravaForm(
      ChangePasswordViewmodel viewmodel, BuildContext context) {
    return Form(
      key: viewmodel.formKey,
      child: Column(
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                width: 64,
                height: 64,
                'assets/icons/gearguard_chain.svg',
                colorFilter: ColorFilter.mode(
                  Theme.of(context).colorScheme.onSurface,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                Icons.link,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              const SizedBox(width: 16),
              SvgPicture.asset(
                width: 56,
                height: 56,
                'assets/icons/strava_clean.svg',
                colorFilter: ColorFilter.mode(
                  Theme.of(context).colorScheme.onSurface,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildChangePasswordButton(context, viewmodel),
        ],
      ),
    );
  }

  Widget _buildChangePasswordButton(
      BuildContext context, ChangePasswordViewmodel viewmodel) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: 32,
          vertical: 12,
        ),
      ),
      onPressed: () => _handleChangePassword(context, viewmodel),
      child: Text("Link with strava"),
    );
  }

  Future<void> _handleChangePassword(
      BuildContext context, ChangePasswordViewmodel viewmodel) async {
    if (viewmodel.formKey.currentState!.validate()) {
      try {
        await viewmodel.changePassword();
        if (context.mounted) {
          CustomSnackBar.show(
            context: context,
            message: AppLocalizations.of(context)!.password_change_success,
            icon: Icons.check_circle,
          );
          context.go('/profile');
        }
      } catch (error) {
        if (context.mounted) {
          CustomSnackBar.show(
            context: context,
            message: AppLocalizations.of(context)!.password_change_fail,
            icon: Icons.error,
          );
          context.go('/profile');
        }
      }
    }
  }
}
