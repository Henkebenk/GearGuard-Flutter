import 'package:flutter/material.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ProfileEditView extends StatefulWidget {
  const ProfileEditView({super.key});

  @override
  State<ProfileEditView> createState() => _ProfileEditViewState();
}

class _ProfileEditViewState extends State<ProfileEditView> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String _newDisplayName = '';

  void onProfileTapped() async {
    setState(() => _isLoading = true);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      await authService.updateUserPhoto(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating profile picture: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _saveChanges() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final authService = Provider.of<AuthService>(context, listen: false);

      try {
        await authService.updateDisplayName(_newDisplayName);
        if (mounted) {
          context.go('/profile');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Succesfully updated display name!'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to update password: $error'),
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
        title: const Text('Edit profile'),
        leading: IconButton(
          onPressed: () {
            context.go('/profile');
          },
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Consumer<AuthService>(
              builder: (context, authService, child) {
                final user = authService.currentUser;
                if (user == null) {
                  return Center(child: Text('No user logged in'));
                }
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: _isLoading ? null : onProfileTapped,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  (user.photoURL != null)
                                      ? CircleAvatar(
                                          radius: 64,
                                          backgroundImage:
                                              NetworkImage(user.photoURL!),
                                        )
                                      : CircleAvatar(
                                          radius: 64,
                                          child: Text(
                                              user.displayName?[0] ?? 'N/A'),
                                        ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Icon(Icons.add_photo_alternate, color: Theme.of(context).colorScheme.secondary,),
                                  )
                                ],
                              ),
                              if (_isLoading) CircularProgressIndicator(),
                            ],
                          ),
                        ),
                        SizedBox(height: 32),
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              TextFormField(
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(24),
                                    ),
                                  ),
                                  labelText: user.displayName,
                                  hintText: 'New Display name',
                                  prefixIcon: Icon(Icons.person),
                                ),
                                validator: (value) => value!.isEmpty
                                    ? 'Display name can\'t be empty'
                                    : null,
                                onSaved: (value) => _newDisplayName = value!,
                              ),
                              SizedBox(
                                height: 16,
                              ),
                              Center(
                                child: ElevatedButton(
                                  onPressed: _saveChanges,
                                  style: ElevatedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 32,
                                      vertical: 12,
                                    ),
                                  ),
                                  child: const Text('Save changes'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
