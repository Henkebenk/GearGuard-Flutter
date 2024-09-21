// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:gearguard/view_models/settings_viewmodel.dart';

// class SettingsDropdown extends StatelessWidget {
//   final IconData iconData;
//   final String label;

//   const SettingsDropdown({
//     super.key,
//     required this.iconData,
//     required this.label,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<SettingsViewModel>(
//       builder: (context, viewModel, child) {
//         return Padding(
//           padding: EdgeInsets.all(8.0),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Row(
//                 children: [
//                   Icon(
//                     iconData,
//                     color: Theme.of(context).colorScheme.secondary,
//                   ),
//                   SizedBox(width: 8),
//                   Text(
//                     label,
//                     style: TextStyle(
//                       color: Theme.of(context).colorScheme.onSurface,
//                     ),
//                   ),
//                 ],
//               ),
//               DropdownButtonHideUnderline(
//                 child: DropdownButton<String>(
//                   icon: Icon(
//                     Icons.keyboard_arrow_down,
//                     color: Theme.of(context).colorScheme.secondary,
//                   ),
//                   dropdownColor: Theme.of(context).colorScheme.surfaceContainer,
//                   borderRadius: BorderRadius.circular(24),
//                   value: viewModel.dropdownValue,
//                   onChanged: (String? value) {
//                     if (value != null) {
//                       viewModel.setDropdownValue(value);
//                     }
//                   },
//                   selectedItemBuilder: (BuildContext context) {
//                     return viewModel.options.map((String value) {
//                       return Align(
//                         alignment: Alignment.centerLeft,
//                         child: Text(
//                           viewModel.dropdownValue,
//                         ),
//                       );
//                     }).toList();
//                   },
//                   items: viewModel.options
//                       .map<DropdownMenuItem<String>>((String value) {
//                     return DropdownMenuItem<String>(
//                       value: value,
//                       child: Text(value),
//                     );
//                   }).toList(),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }
