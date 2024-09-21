import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/auth_service.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  String _displayName = '';
  String _email = '';
  String _password = '';
  String _tempPassword = '';

  void _registerWithEmail() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final authService = Provider.of<AuthService>(context, listen: false);

      try {
        await authService.registerWithEmail(_email, _password, _displayName);
        if (mounted) {
          context.go('/home');
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${AppLocalizations.of(context)!.sign_up_fail}: $error'),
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
        title: Text(AppLocalizations.of(context)!.sign_up),
        leading: IconButton(
          onPressed: () {
            context.go('/');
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
                      labelText: AppLocalizations.of(context)!.display_name,
                      prefixIcon: const Icon(Icons.person),
                    ),
                    validator: (value) =>
                        value!.isEmpty ? AppLocalizations.of(context)!.display_name_empty : null,
                    onSaved: (value) => _displayName = value!,
                  ),
                  SizedBox(
                    height: 16,
                  ),
                  TextFormField(
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(24))),
                      labelText: AppLocalizations.of(context)!.email,
                      prefixIcon: const Icon(Icons.mail),
                    ),
                    validator: (value) =>
                        value!.isEmpty ? AppLocalizations.of(context)!.email_empty : null,
                    onSaved: (value) => _email = value!,
                  ),
                  SizedBox(
                    height: 16,
                  ),
                  TextFormField(
                    decoration:  InputDecoration(
                      border: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(24))),
                      labelText: AppLocalizations.of(context)!.password,
                      prefixIcon: const Icon(Icons.password),
                    ),
                    obscureText: true,
                    validator: (value) =>
                        value!.isEmpty ? AppLocalizations.of(context)!.password_empty : null,
                    onChanged: (value) => _tempPassword = value,
                    onSaved: (value) => _password = value!,
                  ),
                  SizedBox(
                    height: 16,
                  ),
                  TextFormField(
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(
                            borderRadius:
                                BorderRadius.all(Radius.circular(24))),
                        labelText: AppLocalizations.of(context)!.password_confirm,
                        prefixIcon: const Icon(Icons.repeat),
                      ),
                      obscureText: true,
                      validator: (value) {
                        if (value != _tempPassword) {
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
                    onPressed: _registerWithEmail,
                    child: Text(AppLocalizations.of(context)!.sign_up),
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
