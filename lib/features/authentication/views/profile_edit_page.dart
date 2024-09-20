import 'package:flutter/material.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gearguard/services/firebase_service.dart';

class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({super.key});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  bool _isLoading = false;

  void onProfileTapped() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    setState(() => _isLoading = true);

    try {
      final firebaseService =
          Provider.of<FirebaseService>(context, listen: false);
      final authService = Provider.of<AuthService>(context, listen: false);

      final imageUrl = await firebaseService.uploadImage(image);
      if (imageUrl != null) {
        await authService.updateUserPhoto(imageUrl);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profile picture updated successfully'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        throw Exception('Failed to upload image');
      }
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
                                      radius: 32,
                                      backgroundImage:
                                          NetworkImage(user.photoURL!),
                                    )
                                  : CircleAvatar(
                                      radius: 32,
                                      child:
                                          Text(user.displayName?[0] ?? 'N/A'),
                                    ),
                              if (_isLoading) CircularProgressIndicator(),
                            ],
                          ),
                        ),
                        SizedBox(height: 16),
                        TextFormField(
                          decoration: InputDecoration(
                            labelText: 'Display name',
                            hintText: (user.displayName != null) ? user.displayName : 'N/A',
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
