import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change Password'),
        leading: IconButton(
            onPressed: () {
              context.go('/profile');
            },
            icon: const Icon(Icons.arrow_back),
          ),
        ),
      body: Center(
        child: Text("Change Password"),
      )
    );
  }
}