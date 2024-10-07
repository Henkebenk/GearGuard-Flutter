import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/auth_service.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  String _email = '';
  String _password = '';

  void _emailSignIn() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final authService = Provider.of<AuthService>(context, listen: false);

      try {
        await authService.signInWithEmail(_email, _password);
        if (mounted) {
          context.go('/home');
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${AppLocalizations.of(context)!.sign_in_fail}: $error'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  Future<void> _googleSignIn() async {
    final authService = Provider.of<AuthService>(context, listen: false);

    try {
      await authService.signInWithGoogle();
      if (mounted) {
        context.go('/home');
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppLocalizations.of(context)!.sign_in_fail}: $error'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _facebookSignIn() async {
    final authService = Provider.of<AuthService>(context, listen: false);

    try {
      await authService.signInWithFacebook();
      if (mounted) {
        context.go('/home');
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppLocalizations.of(context)!.sign_in_fail}: $error'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 32,
                      ),
                      SvgPicture.asset(
                        'assets/icons/gearguard_full.svg',
                        colorFilter: ColorFilter.mode(
                            Theme.of(context).colorScheme.secondary,
                            BlendMode.srcIn),
                      ),
                      SizedBox(
                        height: 64,
                      ),
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            TextFormField(
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(24),
                                  ),
                                ),
                                labelText: AppLocalizations.of(context)!.email,
                                prefixIcon: Icon(Icons.mail),
                              ),
                              validator: (value) => value!.isEmpty
                                  ? AppLocalizations.of(context)!.email_empty
                                  : null,
                              onSaved: (value) => _email = value!,
                            ),
                            SizedBox(
                              height: 16,
                            ),
                            TextFormField(
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(24),
                                  ),
                                ),
                                labelText: AppLocalizations.of(context)!.password,
                                prefixIcon: Icon(Icons.password),
                              ),
                              obscureText: true,
                              validator: (value) => value!.isEmpty
                                  ? AppLocalizations.of(context)!.password_empty
                                  : null,
                              onSaved: (value) => _password = value!,
                            ),
                            SizedBox(height: 16),
                            Center(
                              child: ElevatedButton(
                                onPressed: _emailSignIn,
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 32,
                                    vertical: 12,
                                  ),
                                ),
                                child: Text(AppLocalizations.of(context)!.sign_in),
                              ),
                            ),
                            Center(
                              child: TextButton(
                                onPressed: () => context.go('/forgot-password'),
                                child: Text(AppLocalizations.of(context)!.password_forgot),
                              ),
                            ),
                            SizedBox(height: 64),
                            Row(children: <Widget>[
                              Expanded(child: Divider()),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(AppLocalizations.of(context)!.or),
                              ),
                              Expanded(child: Divider()),
                            ]),
                            SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _googleSignIn,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SvgPicture.asset(
                                    'assets/icons/google.svg',
                                    semanticsLabel: 'Google icon',
                                    width: 24,
                                    height: 24,
                                  ),
                                  SizedBox(width: 8),
                                  Text(AppLocalizations.of(context)!.continue_google),
                                ],
                              ),
                            ),
                            SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _facebookSignIn,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SvgPicture.asset(
                                    'assets/icons/facebook.svg',
                                    semanticsLabel: 'Facebook icon',
                                    width: 24,
                                    height: 24,
                                  ),
                                  SizedBox(width: 8),
                                  Text(AppLocalizations.of(context)!.continue_facebook),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(AppLocalizations.of(context)!.no_account),
                  TextButton(
                    onPressed: () => context.go('/register'),
                    child: Text(AppLocalizations.of(context)!.sign_up),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
