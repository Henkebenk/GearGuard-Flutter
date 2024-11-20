import 'package:flutter/material.dart';
import 'package:gearguard/view_models/profile_edit_viewmodel.dart';
import 'package:gearguard/views/widgets/custom_snack_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

class ProfileEditView extends StatelessWidget {
  const ProfileEditView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildProfileEditContent(context),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileEditContent(BuildContext context) {
    return Consumer<ProfileEditViewmodel>(
      builder: (context, viewmodel, _) {
        if (viewmodel.user == null) return const Text("ERROR");
        return Column(
          children: [
            _buildEditProfilePictureButton(context, viewmodel),
            const SizedBox(height: 32),
            _buildEditDisplayNameForm(context, viewmodel),
          ],
        );
      },
    );
  }

  Widget _buildEditDisplayNameForm(
      BuildContext context, ProfileEditViewmodel viewmodel) {
    return Form(
      key: viewmodel.formKey,
      child: Column(
        children: [
          _buildDisplayNameField(context, viewmodel),
          const SizedBox(height: 16),
          _buildSaveChangesButton(context, viewmodel),
        ],
      ),
    );
  }

  Widget _buildSaveChangesButton(
      BuildContext context, ProfileEditViewmodel viewmodel) {
    return ElevatedButton(
      onPressed: () => _handleSaveChanges(context, viewmodel),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
      ),
      child: Text(AppLocalizations.of(context)!.save_changes),
    );
  }

  Future<void> _handleSaveChanges(
      BuildContext context, ProfileEditViewmodel viewmodel) async {
    if (viewmodel.formKey.currentState!.validate()) {
      await viewmodel.updateDisplayName();
      if (context.mounted) {
        CustomSnackBar.show(
          context: context,
          message: AppLocalizations.of(context)!.new_display_name_success,
          icon: Icons.check_circle,
        );
        context.go('/profile');
      }
    }
  }

  Widget _buildDisplayNameField(
      BuildContext context, ProfileEditViewmodel viewmodel) {
    return TextFormField(
      decoration: InputDecoration(
        border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(24))),
        labelText: viewmodel.user!.displayName,
        hintText: AppLocalizations.of(context)!.new_display_name,
        prefixIcon: const Icon(Icons.person),
      ),
      validator: (value) => viewmodel.validateDisplayName(context, value),
      onChanged: viewmodel.setNewDisplayName,
    );
  }

  Widget _buildEditProfilePictureButton(
      BuildContext context, ProfileEditViewmodel viewmodel) {
    return GestureDetector(
      onTap: viewmodel.isLoading
          ? null
          : () => viewmodel.uploadNewProfilePicture(context),
      child: Stack(
        alignment: Alignment.center,
        children: [
          _buildProfileAvatar(context, viewmodel),
          if (viewmodel.isLoading)
            Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Widget _buildProfileAvatar(
      BuildContext context, ProfileEditViewmodel viewmodel) {
    return Stack(
      alignment: Alignment.center,
      children: [
        CircleAvatar(
          radius: 64,
          backgroundImage: viewmodel.user!.photoURL != null
              ? NetworkImage(viewmodel.user!.photoURL!)
              : null,
          child: viewmodel.user!.photoURL == null
              ? Text(viewmodel.user!.displayName?[0] ?? 'N/A')
              : null,
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: Icon(
            Icons.add_photo_alternate,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
      ],
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(AppLocalizations.of(context)!.edit_profile),
      leading: IconButton(
        onPressed: () => context.go('/profile'),
        icon: const Icon(Icons.arrow_back),
      ),
    );
  }
}
