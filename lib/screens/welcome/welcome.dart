import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gearguard'),
      ),
      body:Center(
        child: Column(
          children: [
            Text("Welcome to GearGuard"),
            ElevatedButton(onPressed: () => context.go('/welcome/login'), child: Text('Login')),
            ElevatedButton(onPressed: () => context.go('/welcome/register'), child: Text('Register')),
          ],
        ),
      ),
    );
  }
}
