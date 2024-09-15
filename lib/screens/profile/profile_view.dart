import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../view_model/bike_view_model.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bikeViewModel = Provider.of<BikeViewModel>(context);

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
                                            .bikes[index]
                                            .imageUrl!), // Use NetworkImage instead of Image.network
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
              ElevatedButton(
                  onPressed: bikeViewModel.fetchBikes,
                  child: Text("Fetch bikes"))
            ],
          ),
        ),
      ),

      // GridView.count(
      //   mainAxisSpacing: 16,
      //   crossAxisSpacing: 16,
      //   crossAxisCount: 2,
      //   children: [
      //     for (var bike in bikeViewModel.bikes) BikeCard(bike),
      //     GestureDetector(
      //       onTap: () {
      //         bikeViewModel.addBike("Occano", "h5", 500, "occanoh5");
      //       },
      //       child: const Card(
      //         elevation: 4,
      //         child: Center(
      //           child: Icon(Icons.add),
      //         ),
      //       ),
      //     )
      //   ],
      //       // ),
      //     ),
      //   ),
      // ),

      // Center(
      //   child: Column(
      //     children: [
      //       for (var bike in bikeViewModel.bikes) Text(bike.brand),
      //     ],
      //   ),
    );
  }
}
