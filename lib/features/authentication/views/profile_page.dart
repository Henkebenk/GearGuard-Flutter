import 'package:flutter/material.dart';
import 'package:gearguard/features/bike_management/view_models/bike_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:gearguard/services/auth_service.dart';

class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () {
              context.go('/edit');
            },
          ),
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () {
              context.go('/settings');
            },
          ),
        ],
        
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              Consumer<AuthService>(
                builder: (context, authService, child) {
                  final user = authService.currentUser;
                  if (user == null) {
                    return Center(child: Text('No user logged in'));
                  }
                  return Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Column(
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
                              ],
                            ),
                            SizedBox(height: 16),
                            Text(
                              user.displayName ?? 'N/A',
                              style: TextStyle(fontSize: 16),
                            ),
                            Consumer<BikeViewModel>(
                              builder: (context, bikeViewModel, child) {
                                final bikes = bikeViewModel.bikes;
                                return Column(
                                  children: [
                                    for (var bike in bikes)
                                      Card(child: Text(bike.brand)),
                                  ],
                                );
                              },
                            ),
                            Card(
                              elevation: 4,
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text("Bikes will go here"),
                              ),
                            )
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
              // Card(
              //   elevation: 4,
              //   child: Padding(
              //     padding: const EdgeInsets.all(8.0),
              //     child: Text("Bikes will go here"),
              //   ),
              // )
            ],
          ),
        ),
      ),
    );
  }
}
