import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gearguard/view_models/settings_viewmodel.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// A widget that opens a dropdownmenu for selecting a locale
class LocaleDropdown extends StatelessWidget {
  const LocaleDropdown({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsViewmodel>(
      builder: (context, settingsViewModel, child) {
        return Padding(
          padding: EdgeInsets.only(left: 8.0, right: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.language,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  SizedBox(width: 8),
                  Text(
                    AppLocalizations.of(context)!.language,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              DropdownButtonHideUnderline(
                child: DropdownButton<Locale>(
                  icon: Icon(
                    Icons.keyboard_arrow_down,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  dropdownColor: Theme.of(context).colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(24),
                  value: settingsViewModel.currentLocale,
                  onChanged: (Locale? newValue) {
                    if (newValue != null) {
                      settingsViewModel.setLocale(newValue);
                    }
                  },
                  items: settingsViewModel.supportedLocales
                      .map<DropdownMenuItem<Locale>>(
                    (Locale value) {
                      return DropdownMenuItem<Locale>(
                        value: value,
                        child:
                            Text(settingsViewModel.getDisplayLanguage(value)),
                      );
                    },
                  ).toList(),
                ),
              )
            ],
          ),
        );
      },
    );
  }
}
