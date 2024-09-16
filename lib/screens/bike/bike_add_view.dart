import 'package:flutter/material.dart';
import 'package:gearguard/view_model/bike_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class BikeAddView extends StatelessWidget {
  const BikeAddView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<BikeViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add bike'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (viewModel.imageFile != null)
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                image: DecorationImage(
                  image: FileImage(viewModel.imageFile!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: viewModel.pickImage,
            child: const Text('Pick Image'),
          ),
          TextFormField(
            decoration: const InputDecoration(
              border: UnderlineInputBorder(),
              labelText: 'Brand',
            ),
            onChanged: (value) => viewModel.updateCurrentBike(brand: value),
          ),
          TextFormField(
            decoration: const InputDecoration(
              border: UnderlineInputBorder(),
              labelText: 'Model',
            ),
            onChanged: (value) => viewModel.updateCurrentBike(model: value),
          ),
          TextFormField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              border: UnderlineInputBorder(),
              labelText: 'year model',
            ),
            // TODO: Validate input
            onChanged: (value) => viewModel.updateCurrentBike(year: int.tryParse(value)),
          ),
          TextFormField(
            decoration: const InputDecoration(
              border: UnderlineInputBorder(),
              labelText: 'Bike type',
            ),
            onChanged: (value) => viewModel.updateCurrentBike(type: value),
          ),
          TextFormField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              border: UnderlineInputBorder(),
              labelText: 'Mileage in km',
            ),
            // TODO: Validate input
            onChanged: (value) => viewModel.updateCurrentBike(mileage: int.tryParse(value)),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              await viewModel.saveBike();
              // context.pop;
            },
            child: const Text('Save Bike'),
          ),
        ],
      ),
    );
  }
}