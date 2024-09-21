import 'package:flutter/material.dart';
import 'package:gearguard/views/widgets/locale_dropdown.dart';
import 'package:gearguard/views/widgets/settings_button.dart';
import 'package:gearguard/views/widgets/theme_toggle_button.dart';
import 'package:go_router/go_router.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  void _logOut() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    await authService.signOut();
    if (!mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.settings),
        leading: IconButton(
          onPressed: () {
            context.go('/profile');
          },
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Column(
                children: [
                  Row(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(right: 16.0),
                        child: Text(
                          AppLocalizations.of(context)!.system,
                          style: TextStyle(
                            fontSize: 24,
                          ),
                        ),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),
                  LocaleDropdown(),
                  // SettingsDropdown(
                  //     iconData: Icons.language,
                  //     label: "Lanugage"),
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
                  Row(children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: Text(
                        AppLocalizations.of(context)!.account,
                        style: TextStyle(
                          fontSize: 24,
                        ),
                      ),
                    ),
                    Expanded(child: Divider()),
                  ]),
                  SettingsButton(
                      onPressed: () => context.go('/change-password'),
                      iconData: Icons.password,
                      label: AppLocalizations.of(context)!.change_password),
                  SettingsButton(
                      onPressed: _logOut,
                      iconData: Icons.logout,
                      label: AppLocalizations.of(context)!.sign_out),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
