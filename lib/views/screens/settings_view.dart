import 'package:flutter/material.dart';
import 'package:gearguard/view_models/settings_viewmodel.dart';
import 'package:gearguard/views/widgets/custom_alert_dialogue.dart';
import 'package:gearguard/views/widgets/locale_dropdown.dart';
import 'package:gearguard/views/widgets/settings_button.dart';
import 'package:gearguard/views/widgets/text_divider.dart';
import 'package:gearguard/views/widgets/theme_toggle_button.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// A view for displaying app settings
class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          child: _buildSettingsContent(context),
        ),
      ),
    );
  }

  /// Builds the main content of the Settings view
  Padding _buildSettingsContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Center(
        child: Column(
          children: [
            _buildSystemSettings(context),
            _buildAccountSettings(context),
          ],
        ),
      ),
    );
  }

  /// Builds the account settings section
  Column _buildAccountSettings(BuildContext context) {
    return Column(
      children: [
        TextDivider(
          text: AppLocalizations.of(context)!.account,
          leftDiv: false,
        ),
        Consumer<SettingsViewmodel>(
          builder: (context, viewmodel, child) {
            if (viewmodel.isLoading) {
              return CircularProgressIndicator();
            }
            return Column(
              children: [
                viewmodel.isConnectedToStrava
                    ? SettingsButton(
                        onPressed: () => viewmodel.disconnectStrava(),
                        svgIconUrl: 'assets/icons/strava_clean.svg',
                        label: AppLocalizations.of(context)!
                            .disconnect_from_strava)
                    : SettingsButton(
                        onPressed: () => viewmodel.connectStrava(),
                        svgIconUrl: 'assets/icons/strava_clean.svg',
                        label: AppLocalizations.of(context)!.sync_with_strava),
                if (viewmodel.getUserProviderId() != null &&
                    viewmodel.getUserProviderId() == 'password')
                  SettingsButton(
                    onPressed: () =>
                        context.go('/profile/settings/change-password'),
                    iconData: Icons.password,
                    label: AppLocalizations.of(context)!.change_password,
                  ),
                SettingsButton(
                  onPressed: viewmodel.signOut,
                  iconData: Icons.logout,
                  label: AppLocalizations.of(context)!.sign_out,
                ),
              ],
            );
          },
        ),
        SettingsButton(
          onPressed: () => showDialog<String>(
            context: context,
            builder: (BuildContext context) => CustomAlertDialog(
              alertTitle: '${AppLocalizations.of(context)!.delete_account}?',
              alertDescription:
                  AppLocalizations.of(context)!.delete_account_confirmation,
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, 'Cancel'),
                  child: Text(AppLocalizations.of(context)!.cancel_msg),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, 'OK'),
                  child: Text(AppLocalizations.of(context)!.delete_account),
                ),
              ],
            ),
          ),
          iconData: Icons.delete_forever,
          label: AppLocalizations.of(context)!.delete_account,
        ),
      ],
    );
  }

  /// Builds the system settings section
  Column _buildSystemSettings(BuildContext context) {
    return Column(
      children: [
        TextDivider(
          text: AppLocalizations.of(context)!.system,
          leftDiv: false,
        ),
        LocaleDropdown(),
        Padding(
          padding: const EdgeInsets.only(left: 8.0, right: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.dark_mode,
                      color: Theme.of(context).colorScheme.secondary),
                  SizedBox(
                    width: 8,
                  ),
                  Text(AppLocalizations.of(context)!.dark_mode),
                ],
              ),
              ThemeToggleButton(),
            ],
          ),
        ),
      ],
    );
  }

  /// Builds the app bar with title and back button
  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(AppLocalizations.of(context)!.settings),
      leading: IconButton(
        onPressed: () {
          context.pop();
        },
        icon: const Icon(Icons.arrow_back),
      ),
    );
  }
}
