import 'package:flutter/material.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  String _currentPassword = '';
  String _newPassword = '';
  String _newTempPassword = '';

  void _changePassword() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final authService = Provider.of<AuthService>(context, listen: false);

      try {
        await authService.updatePassword(_currentPassword, _newPassword);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.password_change_success),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${AppLocalizations.of(context)!.password_change_fail}: $error'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.password_change),
        leading: IconButton(
          onPressed: () {
            context.go('/settings');
          },
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: <Widget>[
                  TextFormField(
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(24))),
                      labelText: AppLocalizations.of(context)!.password_current,
                      prefixIcon: const Icon(Icons.password),
                    ),
                    obscureText: true,
                    validator: (value) =>
                        value!.isEmpty ? AppLocalizations.of(context)!.password_empty : null,
                    onSaved: (value) => _currentPassword = value!,
                  ),
                  SizedBox(
                    height: 16,
                  ),
                  TextFormField(
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(24))),
                      labelText: AppLocalizations.of(context)!.password_new,
                      prefixIcon: const Icon(Icons.password),
                    ),
                    obscureText: true,
                    validator: (value) =>
                        value!.isEmpty ? AppLocalizations.of(context)!.password_empty : null,
                    onChanged: (value) => _newTempPassword = value,
                    onSaved: (value) => _newPassword = value!,
                  ),
                  SizedBox(
                    height: 16,
                  ),
                  TextFormField(
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(
                            borderRadius:
                                BorderRadius.all(Radius.circular(24))),
                        labelText: AppLocalizations.of(context)!.password_new_confirm,
                        prefixIcon: const Icon(Icons.repeat),
                      ),
                      obscureText: true,
                      validator: (value) {
                        if (value != _newTempPassword) {
                          return AppLocalizations.of(context)!.password_mismatch;
                        } else {
                          return null;
                        }
                      }),
                  SizedBox(
                    height: 16,
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 12,
                      ),
                    ),
                    onPressed: _changePassword,
                    child: Text(AppLocalizations.of(context)!.password_update),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
