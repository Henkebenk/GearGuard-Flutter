import 'package:flutter/material.dart';
import 'package:gearguard/view_models/sign_up_viewmodel.dart';
import 'package:gearguard/views/widgets/custom_snack_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

class SignUpView extends StatelessWidget {
  const SignUpView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildSignUpContent(context),
          ),
        ),
      ),
    );
  }

  Widget _buildSignUpContent(BuildContext context) {
    return Consumer<SignUpViewmodel>(
      builder: (context, viewmodel, _) {
        return Form(
          key: viewmodel.formKey,
          child: Column(
            children: <Widget>[
              _buildDisplayNameField(context, viewmodel),
              const SizedBox(height: 16),
              _buildEmailField(context, viewmodel),
              const SizedBox(height: 16),
              _buildPasswordField(context, viewmodel),
              const SizedBox(height: 16),
              _buildConfirmPasswordField(context, viewmodel),
              const SizedBox(height: 16),
              _buildSignUpButton(context, viewmodel),
            ],
          ),
        );
      },
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(AppLocalizations.of(context)!.sign_up),
      leading: IconButton(
        onPressed: () => context.go('/'),
        icon: const Icon(Icons.arrow_back),
      ),
    );
  }

  Widget _buildDisplayNameField(
      BuildContext context, SignUpViewmodel viewmodel) {
    return TextFormField(
      decoration: InputDecoration(
        border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(24))),
        labelText: AppLocalizations.of(context)!.display_name,
        prefixIcon: const Icon(Icons.person),
        errorMaxLines: 4,
      ),
      validator: (value) => viewmodel.validateDisplayName(context, value),
      onChanged: viewmodel.setDisplayName,
    );
  }

  Widget _buildEmailField(BuildContext context, SignUpViewmodel viewmodel) {
    return TextFormField(
      decoration: InputDecoration(
        border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(24))),
        labelText: AppLocalizations.of(context)!.email,
        prefixIcon: const Icon(Icons.mail),
        errorMaxLines: 4,
      ),
      validator: (value) => viewmodel.validateEmail(context, value),
      onChanged: viewmodel.setEmail,
    );
  }

  Widget _buildPasswordField(
      BuildContext context, SignUpViewmodel viewmodel) {
    return TextFormField(
      decoration: InputDecoration(
        border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(24))),
        labelText: AppLocalizations.of(context)!.password,
        prefixIcon: const Icon(Icons.password),
        errorMaxLines: 10,
      ),
      obscureText: true,
      validator: (value) => viewmodel.validatePassword(context, value),
      onChanged: viewmodel.setPassword,
    );
  }

  Widget _buildConfirmPasswordField(
      BuildContext context, SignUpViewmodel viewmodel) {
    return TextFormField(
      decoration: InputDecoration(
        border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(24))),
        labelText: AppLocalizations.of(context)!.password_confirm,
        prefixIcon: const Icon(Icons.repeat),
        errorMaxLines: 4,
      ),
      obscureText: true,
      validator: (value) => viewmodel.validateConfirmPassword(context, value),
    );
  }

  Widget _buildSignUpButton(BuildContext context, SignUpViewmodel viewmodel) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
      ),
      onPressed: () => _handleSignUp(context, viewmodel),
      child: Text(AppLocalizations.of(context)!.sign_up),
    );
  }

  void _handleSignUp(BuildContext context, SignUpViewmodel viewmodel) async {
    if (viewmodel.formKey.currentState!.validate()) {
      await viewmodel.signUp();
      if (context.mounted) {
        CustomSnackBar.show(
          context: context,
          message: AppLocalizations.of(context)!.sign_up_success,
          icon: Icons.check_circle,
        );
        context.go('/home');
      }
    }
  }
}
