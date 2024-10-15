import 'package:flutter/material.dart';
import 'package:gearguard/view_models/change_password_viewmodel.dart';
import 'package:gearguard/views/widgets/custom_snack_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

class ChangePasswordView extends StatelessWidget {
  const ChangePasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: _buildChangePasswordContent(),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(AppLocalizations.of(context)!.password_change),
      leading: IconButton(
        onPressed: () => context.go('/settings'),
        icon: const Icon(Icons.arrow_back),
      ),
    );
  }

  Widget _buildChangePasswordContent() {
    return Consumer<ChangePasswordViewmodel>(
      builder: (context, viewmodel, _) {
        return SingleChildScrollView(
          child: _buildChangePasswordForm(viewmodel, context),
        );
      },
    );
  }

  Widget _buildChangePasswordForm(
      ChangePasswordViewmodel viewmodel, BuildContext context) {
    return Form(
      key: viewmodel.formKey,
      child: Column(
        children: <Widget>[
          _buildCurrentPasswordField(context, viewmodel),
          const SizedBox(height: 16),
          _buildNewPasswordField(context, viewmodel),
          const SizedBox(height: 16),
          _buildNewPasswordConfirmField(context, viewmodel),
          const SizedBox(height: 16),
          _buildChangePasswordButton(context, viewmodel),
        ],
      ),
    );
  }

  Widget _buildCurrentPasswordField(
      BuildContext context, ChangePasswordViewmodel viewmodel) {
    return TextFormField(
      decoration: InputDecoration(
        border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(24))),
        labelText: AppLocalizations.of(context)!.password_current,
        prefixIcon: const Icon(Icons.password),
      ),
      obscureText: true,
      validator: (value) => viewmodel.validateOldPassword(context, value),
      onChanged: viewmodel.setOldPassword,
    );
  }

  Widget _buildNewPasswordField(
      BuildContext context, ChangePasswordViewmodel viewmodel) {
    return TextFormField(
      decoration: InputDecoration(
        border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(24))),
        labelText: AppLocalizations.of(context)!.password_new,
        prefixIcon: const Icon(Icons.password),
      ),
      obscureText: true,
      validator: (value) => viewmodel.validateNewPassword(context, value),
      onChanged: viewmodel.setnewPassword,
    );
  }

  Widget _buildNewPasswordConfirmField(
      BuildContext context, ChangePasswordViewmodel viewmodel) {
    return TextFormField(
      decoration: InputDecoration(
        border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(24))),
        labelText: AppLocalizations.of(context)!.password_new_confirm,
        prefixIcon: const Icon(Icons.repeat),
      ),
      obscureText: true,
      validator: (value) => viewmodel.validateConfirmPassword(context, value),
    );
  }

  Widget _buildChangePasswordButton(
      BuildContext context, ChangePasswordViewmodel viewmodel) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: 32,
          vertical: 12,
        ),
      ),
      onPressed: () => _handleChangePassword(context, viewmodel),
      child: Text(AppLocalizations.of(context)!.password_update),
    );
  }

  Future<void> _handleChangePassword(
      BuildContext context, ChangePasswordViewmodel viewmodel) async {
    if (viewmodel.formKey.currentState!.validate()) {
      try {
        await viewmodel.changePassword();
        if (context.mounted) {
          CustomSnackBar.show(
            context: context,
            message: AppLocalizations.of(context)!.password_change_success,
            icon: Icons.check_circle,
          );
          context.go('/profile');
        }
      } catch (error) {
        if (context.mounted) {
          CustomSnackBar.show(
            context: context,
            message: AppLocalizations.of(context)!.password_change_fail,
            icon: Icons.error,
          );
          context.go('/profile');
        }
      }
    }
  }
}