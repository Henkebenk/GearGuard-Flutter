import 'package:flutter/material.dart';
import 'package:gearguard/view_models/forgot_password_viewmodel.dart';
import 'package:gearguard/views/widgets/custom_snack_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

/// A view that allows users to request a password reset.
class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: _buildForgotPasswordContent(),
        ),
      ),
    );
  }

  /// Builds the main content structure of the Forgot Password view
  Widget _buildForgotPasswordContent() {
    return Consumer<ForgotPasswordViewmodel>(
      builder: (context, viewmodel, _) {
        return SingleChildScrollView(
          child: _buildPasswordResetForm(viewmodel, context),
        );
      },
    );
  }

  /// Builds the form containing the email input field
  Form _buildPasswordResetForm(
      ForgotPasswordViewmodel viewmodel, BuildContext context) {
    return Form(
      key: viewmodel.formKey,
      child: Column(
        children: <Widget>[
          _buildEmailField(context, viewmodel),
          SizedBox(
            height: 32,
          ),
          _buildForgotPasswordButton(viewmodel, context),
        ],
      ),
    );
  }

  /// Builds the submit button for requesting password reset
  ElevatedButton _buildForgotPasswordButton(
      ForgotPasswordViewmodel viewmodel, BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(
          horizontal: 32,
          vertical: 12,
        ),
      ),
      onPressed: () => _handleSubmitEmail(context, viewmodel),
      child: Text(AppLocalizations.of(context)!.password_forgot_btn),
    );
  }

  /// Handles the submission of the password reset request
  Future<void> _handleSubmitEmail(
      BuildContext context, ForgotPasswordViewmodel viewmodel) async {
    if (viewmodel.formKey.currentState!.validate()) {
      try {
        await viewmodel.sendPasswordResetMail();
        if (context.mounted) {
          CustomSnackBar.show(
            context: context,
            message: AppLocalizations.of(context)!.password_reset_confirm,
            icon: Icons.check_circle,
          );
          context.go('/');
        }
      } catch (error) {
        if (context.mounted) {
          CustomSnackBar.show(
            context: context,
            message: AppLocalizations.of(context)!.password_reset_fail,
            icon: Icons.error,
          );
          context.go('/');
        }
      }
    }
  }

  /// Builds the input field for email address
  TextFormField _buildEmailField(
      BuildContext context, ForgotPasswordViewmodel viewmodel) {
    return TextFormField(
      decoration: InputDecoration(
        border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(24))),
        labelText: AppLocalizations.of(context)!.email,
        prefixIcon: const Icon(Icons.mail),
      ),
      validator: (value) => viewmodel.validateEmail(context, value),
      onChanged: viewmodel.setEmail,
    );
  }

  /// Builds the app bar with title and back button
  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(AppLocalizations.of(context)!.password_reset),
      leading: IconButton(
        onPressed: () {
          context.pop();
        },
        icon: const Icon(Icons.arrow_back),
      ),
    );
  }
}
