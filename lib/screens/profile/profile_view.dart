import 'package:flutter/material.dart';
import 'package:gearguard/view_model/auth_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../view_model/bike_view_model.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bikeViewModel = Provider.of<BikeViewModel>(context);
    final authViewModel = Provider.of<AuthViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () {
              context.go('/profile/settings');
            },
          ),
          IconButton(
            icon: authViewModel.currentUser!.imageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(36),
                    child: Image.network(authViewModel.currentUser!.imageUrl!,
                        fit: BoxFit.cover, width: 36, height: 36))
                : Icon(Icons.person),
            onPressed: () => {authViewModel.signOut(), context.go('/welcome')},
          ),
          SizedBox(
            width: 8,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(left: 16, right: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "My bikes",
                style: TextStyle(
                  fontSize: 20,
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  int crossAxisCount = 2;

                  if (constraints.maxWidth >= 900) {
                    crossAxisCount = 4;
                  } else if (constraints.maxWidth >= 480) {
                    crossAxisCount = 3;
                  }
                  return GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: 3 / 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: bikeViewModel.bikes.length + 1,
                    itemBuilder: (context, index) {
                      return (index < bikeViewModel.bikes.length)
                          ? Card(
                              elevation: 4,
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(24),
                                      image: DecorationImage(
                                        image: NetworkImage(bikeViewModel
                                            .bikes[index].imageUrl!),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: GestureDetector(
                                onTap: () {
                                  context.go('/profile/add_bike');
                                  // bikeViewModel.addBike(
                                  //     "Trek", "Fuel EX 5", 140, "fuelex5");
                                },
                                child: const Card(
                                  elevation: 4,
                                  child: Icon(Icons.add),
                                ),
                              ),
                            );
                    },
                  );
                },
              ),
              SizedBox(
                height: 64,
              ),
              Center(
                child: ElevatedButton(
                  onPressed: bikeViewModel.fetchUserBikes,
                  child: Text("Fetch user bikes"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
