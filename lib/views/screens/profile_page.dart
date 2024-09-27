import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:gearguard/view_models/bike_view_model.dart';
import 'package:gearguard/views/widgets/bike_card_small.dart';
import 'package:gearguard/views/widgets/text_divider.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final bikeViewModel = Provider.of<BikeViewModel>(context, listen: false);
    final authService = Provider.of<AuthService>(context, listen: false);
    final Stream<QuerySnapshot> bikeStream = FirebaseFirestore.instance
        .collection('users')
        .doc(authService.currentUser?.uid)
        .collection('bikes')
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        // title: Text(AppLocalizations.of(context)!.profile),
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
      body: SafeArea(
        child: SingleChildScrollView(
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
                            Row(
                              children: [
                                (user.photoURL != null)
                                    ? CircleAvatar(
                                        radius: 42,
                                        backgroundImage:
                                            CachedNetworkImageProvider(
                                                user.photoURL!),
                                      )
                                    : CircleAvatar(
                                        radius: 42,
                                        child: Text(
                                          user.displayName?[0] ?? 'N/A',
                                          style: TextStyle(
                                            fontSize: 24,
                                          ),
                                        ),
                                      ),
                                SizedBox(
                                  width: 16,
                                ),
                                Flexible(
                                  child: Text(
                                    user.displayName ?? 'N/A',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 32,
                            ),
                            TextDivider(
                              text: AppLocalizations.of(context)!.bikes,
                              leftDiv: false,
                            ),
                            SizedBox(
                              height: 8,
                            ),
                            StreamBuilder<QuerySnapshot>(
                              stream: bikeStream,
                              builder: (BuildContext context,
                                  AsyncSnapshot<QuerySnapshot> snapshot) {
                                if (snapshot.hasError) {
                                  return Text('Something went wrong');
                                }

                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return CircularProgressIndicator();
                                }

                                List bikeList = snapshot.data!.docs;

                                return GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    childAspectRatio: 5 / 4,
                                    crossAxisSpacing: 8,
                                    mainAxisSpacing: 8,
                                  ),
                                  itemCount: bikeList.length + 1,
                                  itemBuilder: (context, index) {
                                    if (index != bikeList.length) {
                                      var bike = BikeModel.fromMap(
                                          bikeList[index].data()
                                              as Map<String, dynamic>);
                                      return GestureDetector(
                                        onTap: () {
                                          var currentBikeId =
                                              bike.bikeId;
                                          bikeViewModel
                                              .setCurrentBike(currentBikeId);
                                          context.go('/bike/$currentBikeId');
                                        },
                                        child: BikeCardSmall(bike: bike),
                                      );
                                    } else {
                                      return GestureDetector(
                                        onTap: () => context.go('/add-bike'),
                                        child: Card(
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(24.0),
                                          ),
                                          elevation: 3,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .surfaceContainer,
                                          child: Icon(
                                            Icons.add_circle_outline,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .secondary,
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                );
                              },
                            ),
                            SizedBox(
                              height: 32,
                            ),
                            TextDivider(
                              text: AppLocalizations.of(context)!
                                  .maintenance_history,
                              leftDiv: false,
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
