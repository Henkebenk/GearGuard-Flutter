import 'package:flutter/material.dart';
import 'package:gearguard/view_models/register_viewmodel.dart';
import 'package:gearguard/views/widgets/custom_snack_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

class RegisterView extends StatelessWidget {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    String displayName = '';
    String email = '';
    String password = '';
    String tempPassword = '';

    return Scaffold(
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          child: _buildRegisterContent(
              formKey, context, displayName, email, tempPassword, password),
        ),
      ),
    );
  }

  Padding _buildRegisterContent(
      GlobalKey<FormState> formKey,
      BuildContext context,
      String displayName,
      String email,
      String tempPassword,
      String password) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Consumer<RegisterViewmodel>(
            builder: (context, registerViewmodel, child) {
              return Column(
                children: <Widget>[
                  _buildDisplayNameField(context, registerViewmodel),
                  const SizedBox(height: 16),
                  _buildEmailField(context, registerViewmodel),
                  const SizedBox(height: 16),
                  _buildPasswordField(context, registerViewmodel),
                  const SizedBox(height: 16),
                  _buildConfirmPasswordField(context, registerViewmodel),
                  const SizedBox(height: 16),
                  _buildSignUpButton(context, formKey, registerViewmodel),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(AppLocalizations.of(context)!.sign_up),
      leading: IconButton(
        onPressed: () {
          context.go('/');
        },
        icon: const Icon(Icons.arrow_back),
      ),
    );
  }

  Widget _buildDisplayNameField(
      BuildContext context, RegisterViewmodel viewModel) {
    return TextFormField(
      decoration: InputDecoration(
        border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(24))),
        labelText: AppLocalizations.of(context)!.display_name,
        prefixIcon: const Icon(Icons.person),
        errorMaxLines: 4,
      ),
      validator: (value) => viewModel.validateDisplayName(context, value),
      onChanged: viewModel.setDisplayName,
    );
  }

  Widget _buildEmailField(BuildContext context, RegisterViewmodel viewModel) {
    return TextFormField(
      decoration: InputDecoration(
        border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(24))),
        labelText: AppLocalizations.of(context)!.email,
        prefixIcon: const Icon(Icons.mail),
        errorMaxLines: 4,
      ),
      validator: (value) => viewModel.validateEmail(context, value),
      onChanged: viewModel.setEmail,
    );
  }

  Widget _buildPasswordField(
      BuildContext context, RegisterViewmodel viewModel) {
    return TextFormField(
      decoration: InputDecoration(
        border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(24))),
        labelText: AppLocalizations.of(context)!.password,
        prefixIcon: const Icon(Icons.password),
        errorMaxLines: 10,
      ),
      obscureText: true,
      validator: (value) => viewModel.validatePassword(context, value),
      onChanged: viewModel.setPassword,
    );
  }

  Widget _buildConfirmPasswordField(
      BuildContext context, RegisterViewmodel viewModel) {
    return TextFormField(
      decoration: InputDecoration(
        border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(24))),
        labelText: AppLocalizations.of(context)!.password_confirm,
        prefixIcon: const Icon(Icons.repeat),
        errorMaxLines: 4,
      ),
      obscureText: true,
      validator: (value) => viewModel.validateConfirmPassword(context, value),
    );
  }

  Widget _buildSignUpButton(BuildContext context, GlobalKey<FormState> formKey,
      RegisterViewmodel viewModel) {
    return Consumer<RegisterViewmodel>(
      builder: (context, _, __) {
        return ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
          ),
          onPressed: () async {
            if (formKey.currentState!.validate()) {
              await viewModel.register();
              if (context.mounted) {
                CustomSnackBar.show(
                  context: context,
                  message: AppLocalizations.of(context)!.sign_up_success,
                  icon: Icons.check_circle,
                );
                context.go('/home');
              }
            }
          },
          child: Text(AppLocalizations.of(context)!.sign_up),
        );
      },
    );
  }
}
