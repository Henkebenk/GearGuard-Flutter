import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:provider/provider.dart';

class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  void _logOut() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    await authService.signOut();
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
            onPressed: () {
              context.go('/profile');
            },
            icon: const Icon(Icons.arrow_back),
          ),
        ),
      body: Center(
        child: Column(
            children: [
              TextButton(
                  onPressed: () => context.go('/change-password'),
                  child: Text("Change password")),
              ElevatedButton(onPressed: _logOut, child: Text("Log out"))
            ],
          ),
      )
    );
  }
}