import 'package:flutter/material.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({super.key});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  bool _isLoading = false;

  void onProfileTapped() async {
    setState(() => _isLoading = true);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      await authService.updateUserPhoto(context);
    } catch (e) {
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
                              (user.photoURL != null)
                                  ? CircleAvatar(
                                      radius: 64,
                                      backgroundImage:
                                          NetworkImage(user.photoURL!),
                                    )
                                  : CircleAvatar(
                                      radius: 64,
                                      child:
                                          Text(user.displayName?[0] ?? 'N/A'),
                                    ),
                              if (_isLoading) CircularProgressIndicator(),
                            ],
                          ),
                        ),
                        SizedBox(height: 32),
                        TextFormField(
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(24),
                              ),
                            ),
                            labelText: 'Display name',
                            prefixIcon: Icon(Icons.person),
                          ),
                          // decoration: InputDecoration(
                          //   labelText: 'Display name',
                          //   hintText: (user.displayName != null)
                          //       ? user.displayName
                          //       : 'N/A',
                          // ),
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
