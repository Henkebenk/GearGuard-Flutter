import 'package:flutter/material.dart';
import 'package:gearguard/view_models/sign_in_viewmodel.dart';
import 'package:gearguard/views/widgets/custom_snack_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SignInView extends StatelessWidget {
  const SignInView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _buildSignInContent(context),
      ),
    );
  }

  Widget _buildSignInContent(BuildContext context) {
    return Consumer<SignInViewmodel>(
      builder: (context, viewmodel, _) {
        return Column(
          children: [
            buildUpperSignInContent(context, viewmodel),
            buildSignInFooter(context),
          ],
        );
      },
    );
  }

  Expanded buildUpperSignInContent(
      BuildContext context, SignInViewmodel viewmodel) {
    return Expanded(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              SizedBox(
                height: 32,
              ),
              _buildBannerLogo(context),
              SizedBox(
                height: 64,
              ),
              _buildSignInForm(viewmodel, context),
            ],
          ),
        ),
      ),
    );
  }

  Form _buildSignInForm(SignInViewmodel viewmodel, BuildContext context) {
    return Form(
      key: viewmodel.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildEmailField(viewmodel, context),
          SizedBox(
            height: 16,
          ),
          _buildPasswordField(viewmodel, context),
          SizedBox(
            height: 16,
          ),
          _buildEmailSignInButton(viewmodel, context),
          _buildForgotPasswordButton(context),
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
          _buildSignInWithGoogleButton(viewmodel, context),
          SizedBox(height: 16),
          _buildSignInWIthFacebookButton(viewmodel, context),
        ],
      ),
    );
  }

  ElevatedButton _buildSignInWIthFacebookButton(
      SignInViewmodel viewmodel, BuildContext context) {
    return ElevatedButton(
      onPressed: viewmodel.signInWithFacebook,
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
    );
  }

  ElevatedButton _buildSignInWithGoogleButton(
      SignInViewmodel viewmodel, BuildContext context) {
    return ElevatedButton(
      onPressed: viewmodel.signInWithGoogle,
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
    );
  }

  Center _buildForgotPasswordButton(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: () => context.go('/forgot-password'),
        child: Text(AppLocalizations.of(context)!.password_forgot),
      ),
    );
  }

  Center _buildEmailSignInButton(
      SignInViewmodel viewmodel, BuildContext context) {
    return Center(
      child: ElevatedButton(
        onPressed: () => _handleSignIn(context, viewmodel),
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(
            horizontal: 32,
            vertical: 12,
          ),
        ),
        child: Text(AppLocalizations.of(context)!.sign_in),
      ),
    );
  }

  void _handleSignIn(BuildContext context, SignInViewmodel viewmodel) async {
    if (viewmodel.formKey.currentState!.validate()) {
      try {
        await viewmodel.signInWithEmail();
      } catch (e) {
        if (context.mounted) {
          CustomSnackBar.show(
            context: context,
            message: AppLocalizations.of(context)!.sign_in_fail,
            icon: Icons.error,
          );
          context.go('/home');
        }
      }
    }
  }

  TextFormField _buildPasswordField(
      SignInViewmodel viewmodel, BuildContext context) {
    return TextFormField(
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
      validator: (value) => viewmodel.validatePassword(context, value),
      onChanged: viewmodel.setPassword,
    );
  }

  TextFormField _buildEmailField(
      SignInViewmodel viewmodel, BuildContext context) {
    return TextFormField(
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(24),
          ),
        ),
        labelText: AppLocalizations.of(context)!.email,
        prefixIcon: Icon(Icons.mail),
      ),
      validator: (value) => viewmodel.validateEmail(context, value),
      onChanged: viewmodel.setEmail,
    );
  }

  SvgPicture _buildBannerLogo(BuildContext context) {
    return SvgPicture.asset(
      'assets/icons/gearguard_full.svg',
      colorFilter: ColorFilter.mode(
        Theme.of(context).colorScheme.secondary,
        BlendMode.srcIn,
      ),
    );
  }

  Padding buildSignInFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(AppLocalizations.of(context)!.no_account),
          TextButton(
            onPressed: () => context.go('/sign-up'),
            child: Text(AppLocalizations.of(context)!.sign_up),
          ),
        ],
      ),
    );
  }
}
