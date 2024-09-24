import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:gearguard/view_models/bike_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:provider/provider.dart';

class AddBikePage extends StatefulWidget {
  const AddBikePage({super.key});

  @override
  State<AddBikePage> createState() => _AddBikePageState();
}

class _AddBikePageState extends State<AddBikePage> {
  final _formKey = GlobalKey<FormState>();
  CroppedFile? _croppedImage;
  bool _isLoading = false;
  String _brand = '';
  String _model = '';
  int _year = 0;
  String _type = '';
  int _mileage = 0;

  void onImageTapped() async {
    setState(() => _isLoading = true);

    try {
      final bikeViewModel = Provider.of<BikeViewModel>(context, listen: false);
      _croppedImage = await bikeViewModel.loadBikePicture(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error uploading bike picture: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _saveBike() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final bikeViewModel = Provider.of<BikeViewModel>(context, listen: false);


      try {
        String? imageUrl = await bikeViewModel.uploadBikePicture(_croppedImage!);
        if(imageUrl != null){
          await bikeViewModel.addBike(_brand, _model, _year, _type, _mileage, imageUrl);
        }
        

        if (mounted) {
          context.go('/profile');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Succesfully added new bike!'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch(error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to add new bike: $error'),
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
        title: const Text('Add bike'),
        leading: IconButton(
          onPressed: () {
            context.go('/profile');
          },
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Consumer<AuthService>(
                builder: (context, authService, child) {
                  // final user = authService.currentUser;
                  // if (user == null) {
                  //   return Center(child: Text('No user logged in'));
                  // }
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: _isLoading ? null : onImageTapped,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    AspectRatio(
                                      aspectRatio: 3 / 2,
                                      child: (_croppedImage == null || _croppedImage!.path.isEmpty)
                                          ? Card(
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(24.0),
                                              ),
                                              elevation: 4,
                                              semanticContainer: true,
                                              clipBehavior:
                                                  Clip.antiAliasWithSaveLayer,
                                              child: Icon(
                                                Icons.add_photo_alternate,
                                              ),
                                            )
                                          : Card(
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(24.0),
                                              ),
                                              elevation: 4,
                                              semanticContainer: true,
                                              clipBehavior:
                                                  Clip.antiAliasWithSaveLayer,
                                              child: Image.file(
                                                File(_croppedImage!.path),
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                    )
                                  ],
                                ),
                                if (_isLoading) CircularProgressIndicator(),
                              ],
                            ),
                          ),
                          SizedBox(height: 32),
                          ElevatedButton(
                            onPressed: null,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  'assets/icons/strava.svg',
                                  semanticsLabel: 'Strava icon',
                                  width: 24,
                                  height: 24,
                                ),
                                SizedBox(width: 8),
                                Text("Import bike data"),
                              ],
                            ),
                          ),
                          SizedBox(height: 16),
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
                                    labelText: 'Brand',
                                    prefixIcon: Icon(Icons.abc),
                                  ),
                                  validator: (value) => value!.isEmpty
                                      ? "Brand can't be empty"
                                      : null,
                                  onSaved: (value) => _brand = value!,
                                ),
                                SizedBox(
                                  height: 16,
                                ),
                                TextFormField(
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(24),
                                      ),
                                    ),
                                    labelText: 'Model',
                                    prefixIcon: Icon(Icons.abc),
                                  ),
                                  validator: (value) => value!.isEmpty
                                      ? "Model can't be empty"
                                      : null,
                                  onSaved: (value) => _model = value!,
                                ),
                                SizedBox(
                                  height: 16,
                                ),
                                TextFormField(
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(24),
                                      ),
                                    ),
                                    labelText: 'Year model',
                                    prefixIcon: Icon(Icons.date_range),
                                  ),
                                  validator: (value) => value!.isEmpty
                                      ? "Year model must be a valid year"
                                      : null,
                                  onSaved: (value) => _year = int.parse(value!),
                                ),
                                SizedBox(
                                  height: 16,
                                ),
                                TextFormField(
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(24),
                                      ),
                                    ),
                                    labelText: 'Type',
                                    prefixIcon: Icon(Icons.pedal_bike),
                                  ),
                                  validator: (value) => value!.isEmpty
                                      ? "Model can't be empty"
                                      : null,
                                  onSaved: (value) => _type = value!,
                                ),
                                SizedBox(
                                  height: 16,
                                ),
                                TextFormField(
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(24),
                                      ),
                                    ),
                                    labelText: 'Mileage (km)',
                                    prefixIcon: Icon(Icons.pin),
                                  ),
                                  validator: (value) => value!.isEmpty
                                      ? "Year model must be a valid year"
                                      : null,
                                  onSaved: (value) => _mileage = int.parse(value!),
                                ),
                                SizedBox(
                                  height: 16,
                                ),
                                Center(
                                  child: ElevatedButton(
                                    onPressed: _saveBike,
                                    style: ElevatedButton.styleFrom(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 32,
                                        vertical: 12,
                                      ),
                                    ),
                                    child: const Text('Save bike'),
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
      ),
    );
  }
}
