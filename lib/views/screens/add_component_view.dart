import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gearguard/view_models/add_component_viewmodel.dart';
import 'package:gearguard/views/widgets/category_dropdown.dart';
import 'package:gearguard/views/widgets/custom_snack_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class AddComponentView extends StatelessWidget {
  final String bikeId;

  AddComponentView({required this.bikeId});

  @override
  Widget build(BuildContext context) {
    return Consumer<AddComponentViewmodel>(
      builder: (context, viewmodel, _) {
        viewmodel.getCurrentBike(bikeId);

        return Scaffold(
          appBar: _buildAppBar(context, viewmodel),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: _buildAddComponentContent(context, viewmodel),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAddComponentContent(
      BuildContext context, AddComponentViewmodel viewmodel) {
    return Column(
      children: [
        _buildAddPictureButton(viewmodel, context),
        SizedBox(height: 32),
        _buildComponentDataForm(viewmodel, context),
      ],
    );
  }

  Form _buildComponentDataForm(viewmodel, BuildContext context) {
    return Form(
      key: viewmodel.formKey,
      child: Column(
        children: [
          _buildBrandField(viewmodel, context),
          SizedBox(
            height: 16,
          ),
          _buildModelField(viewmodel, context),
          SizedBox(
            height: 16,
          ),
          _buildCategoryField(viewmodel, context),
          SizedBox(
            height: 16,
          ),
          _buildMileageField(viewmodel, context),
          SizedBox(
            height: 16,
          ),
          _buildServiceIntervalField(viewmodel, context),
          SizedBox(
            height: 16,
          ),
          _buildAddComponentButton(context, viewmodel),
        ],
      ),
    );
  }

  Center _buildAddComponentButton(
      BuildContext context, AddComponentViewmodel viewmodel) {
    return Center(
      child: ElevatedButton(
        onPressed: () => _handleAddComponent(context, viewmodel),
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(
            horizontal: 32,
            vertical: 12,
          ),
        ),
        child: const Text('Save component'),
      ),
    );
  }

  TextFormField _buildBrandField(
      AddComponentViewmodel viewmodel, BuildContext context) {
    return TextFormField(
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(24),
          ),
        ),
        labelText: 'Brand',
        prefixIcon: Icon(Icons.abc),
      ),
      validator: (value) => viewmodel.validateBrand(context, value),
      onChanged: viewmodel.setBrand,
    );
  }

  TextFormField _buildMileageField(
      AddComponentViewmodel viewmodel, BuildContext context) {
    return TextFormField(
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
      validator: (value) => viewmodel.validateMileage(context,
          value != null && value.isNotEmpty ? int.tryParse(value) : null),
      onChanged: (value) => viewmodel.setMileage(int.tryParse(value) ?? 0),
    );
  }

  TextFormField _buildServiceIntervalField(
      AddComponentViewmodel viewmodel, BuildContext context) {
    return TextFormField(
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(24),
          ),
        ),
        labelText: 'Approximated service interval(km)',
        prefixIcon: Icon(Icons.build_circle),
      ),
      validator: (value) => viewmodel.validateServiceInterval(context,
          value != null && value.isNotEmpty ? int.tryParse(value) : null),
      onChanged: (value) =>
          viewmodel.setServiceInterval(int.tryParse(value) ?? 0),
    );
  }

  Widget _buildCategoryField(
      AddComponentViewmodel viewmodel, BuildContext context) {
    return CategoryDropdown();
    // TextFormField(
    //   decoration: InputDecoration(
    //     border: OutlineInputBorder(
    //       borderRadius: BorderRadius.all(
    //         Radius.circular(24),
    //       ),
    //     ),
    //     labelText: 'Type',
    //     prefixIcon: Icon(Icons.category),
    //   ),
    //   validator: (value) => viewmodel.validateCategory(context, value),
    //   onChanged: viewmodel.setCategory,
    // );
  }

  TextFormField _buildModelField(
      AddComponentViewmodel viewmodel, BuildContext context) {
    return TextFormField(
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(24),
          ),
        ),
        labelText: 'Model',
        prefixIcon: Icon(Icons.abc),
      ),
      validator: (value) => viewmodel.validateModel(context, value),
      onChanged: viewmodel.setModel,
    );
  }

  GestureDetector _buildAddPictureButton(
      AddComponentViewmodel viewmodel, BuildContext context) {
    return GestureDetector(
      onTap: viewmodel.isLoading
          ? null
          : () => _handleAddComponentPicture(context, viewmodel),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              AspectRatio(
                aspectRatio: 5 / 4,
                child: (viewmodel.croppedImage == null ||
                        viewmodel.croppedImage!.path.isEmpty)
                    ? _buildNoImageCard()
                    : _buildUploadedImageCard(viewmodel),
              )
            ],
          ),
          if (viewmodel.isLoading) CircularProgressIndicator(),
        ],
      ),
    );
  }

  Card _buildUploadedImageCard(AddComponentViewmodel viewmodel) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.0),
      ),
      elevation: 4,
      semanticContainer: true,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: Image.file(
        File(viewmodel.croppedImage!.path),
        fit: BoxFit.cover,
      ),
    );
  }

  Card _buildNoImageCard() {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.0),
      ),
      elevation: 4,
      semanticContainer: true,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: Icon(
        Icons.add_photo_alternate,
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, AddComponentViewmodel viewmodel) {
    return AppBar(
      title: const Text('Add component'),
      leading: IconButton(
        onPressed: () {
          var currentBikeId = viewmodel.currentBikeId;
          context.go('/bike/$currentBikeId');
        },
        icon: const Icon(Icons.arrow_back),
      ),
    );
  }

  Future<void> _handleAddComponentPicture(
      BuildContext context, AddComponentViewmodel viewmodel) async {
    print("TRYING TO ADD PIC");
    try {
      await viewmodel.uploadComponentPicture(context);
      if (context.mounted) {
        CustomSnackBar.show(
          context: context,
          message: "Succesfully uploaded picture!",
          icon: Icons.check_circle,
        );
      }
    } catch (error) {
      if (context.mounted) {
        CustomSnackBar.show(
          context: context,
          message: "Failed to upload picture",
          icon: Icons.error,
        );
      }
    }
  }

  Future<void> _handleAddComponent(
      BuildContext context, AddComponentViewmodel viewmodel) async {
    if (viewmodel.formKey.currentState!.validate()) {
      try {
        await viewmodel.addComponent();
        if (context.mounted) {
          CustomSnackBar.show(
            context: context,
            message: "Succesfully added component",
            icon: Icons.check_circle,
          );
          var currentBikeId = viewmodel.currentBikeId;
          context.go('/bike/$currentBikeId');
        }
      } catch (error) {
        if (context.mounted) {
          CustomSnackBar.show(
            context: context,
            message: "Failed to add component",
            icon: Icons.error,
          );
          context.go('/profile');
        }
      }
    }
  }
}

// ══╡ EXCEPTION CAUGHT BY FOUNDATION LIBRARY ╞════════════════════════════════════════════════════════
// The following assertion was thrown while dispatching notifications for AddComponentViewmodel:
// setState() or markNeedsBuild() called during build.
// This _InheritedProviderScope<AddComponentViewmodel?> widget cannot be marked as needing to build
// because the framework is already in the process of building widgets. A widget can be marked as
// needing to be built during the build phase only if one of its ancestors is currently building. This
// exception is allowed because the framework builds parent widgets before children, which means a
// dirty descendant will always be built. Otherwise, the framework might not visit this widget during
// this build phase.
// The widget on which setState() or markNeedsBuild() was called was:
//   _InheritedProviderScope<AddComponentViewmodel?>
// The widget which was currently being built when the offending call was made was:
//   Consumer<AddComponentViewmodel>

// When the exception was thrown, this was the stack:
// #0      Element.markNeedsBuild.<anonymous closure> (package:flutter/src/widgets/framework.dart:5177:9)
// #1      Element.markNeedsBuild (package:flutter/src/widgets/framework.dart:5189:6)
// #2      _InheritedProviderScopeElement.markNeedsNotifyDependents (package:provider/src/inherited_provider.dart:577:5)
// #3      ChangeNotifier.notifyListeners (package:flutter/src/foundation/change_notifier.dart:437:24)
// #4      AddComponentViewmodel.getCurrentBike (package:gearguard/view_models/add_component_viewmodel.dart:65:5)
// #5      AddComponentView.build.<anonymous closure> (package:gearguard/views/screens/add_component_view.dart:18:19)
// #6      Consumer.buildWithChild (package:provider/src/consumer.dart:179:19)
// #7      SingleChildStatelessWidget.build (package:nested/nested.dart:259:41)
// #8      StatelessElement.build (package:flutter/src/widgets/framework.dart:5687:49)
// #9      SingleChildStatelessElement.build (package:nested/nested.dart:279:18)
// #10     ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5617:15)
// #11     Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #12     ComponentElement._firstBuild (package:flutter/src/widgets/framework.dart:5599:5)
// #13     ComponentElement.mount (package:flutter/src/widgets/framework.dart:5593:5)
// #14     SingleChildWidgetElementMixin.mount (package:nested/nested.dart:222:11)
// ...     Normal element mounting (234 frames)
// #248    Element.inflateWidget (package:flutter/src/widgets/framework.dart:4468:16)
// #249    MultiChildRenderObjectElement.inflateWidget (package:flutter/src/widgets/framework.dart:7035:36)
// #250    Element.updateChild (package:flutter/src/widgets/framework.dart:3963:18)
// #251    Element.updateChildren (package:flutter/src/widgets/framework.dart:4150:32)
// #252    MultiChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:7060:17)
// #253    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #254    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #255    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #256    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #257    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #258    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #259    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #260    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #261    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #262    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #263    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #264    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #265    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #266    _InheritedNotifierElement.update (package:flutter/src/widgets/inherited_notifier.dart:105:11)
// #267    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #268    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #269    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #270    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #271    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #272    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #273    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #274    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #275    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #276    _InheritedNotifierElement.update (package:flutter/src/widgets/inherited_notifier.dart:105:11)
// #277    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #278    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #279    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #280    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #281    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #282    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #283    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #284    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #285    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #286    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #287    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #288    SingleChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:6907:14)
// #289    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #290    SingleChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:6907:14)
// #291    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #292    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #293    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #294    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #295    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #296    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #297    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #298    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #299    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #300    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #301    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #302    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #303    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #304    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #305    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #306    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #307    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #308    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #309    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #310    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #311    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #312    _InheritedNotifierElement.update (package:flutter/src/widgets/inherited_notifier.dart:105:11)
// #313    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #314    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #315    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #316    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #317    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #318    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #319    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #320    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #321    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #322    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #323    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #324    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #325    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #326    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #327    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #328    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #329    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #330    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #331    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #332    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #333    SingleChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:6907:14)
// #334    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #335    SingleChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:6907:14)
// #336    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #337    SingleChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:6907:14)
// #338    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #339    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #340    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #341    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #342    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #343    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #344    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #345    StatelessElement.update (package:flutter/src/widgets/framework.dart:5693:5)
// #346    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #347    Element.updateChildren (package:flutter/src/widgets/framework.dart:4090:32)
// #348    MultiChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:7060:17)
// #349    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #350    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #351    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #352    StatelessElement.update (package:flutter/src/widgets/framework.dart:5693:5)
// #353    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #354    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #355    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #356    StatelessElement.update (package:flutter/src/widgets/framework.dart:5693:5)
// #357    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #358    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #359    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #360    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #361    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #362    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #363    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #364    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #365    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #366    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #367    SingleChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:6907:14)
// #368    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #369    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #370    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #371    StatelessElement.update (package:flutter/src/widgets/framework.dart:5693:5)
// #372    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #373    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #374    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #375    StatelessElement.update (package:flutter/src/widgets/framework.dart:5693:5)
// #376    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #377    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #378    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #379    StatelessElement.update (package:flutter/src/widgets/framework.dart:5693:5)
// #380    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #381    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #382    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #383    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #384    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #385    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #386    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #387    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #388    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #389    Element.updateChildren (package:flutter/src/widgets/framework.dart:4090:32)
// #390    MultiChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:7060:17)
// #391    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #392    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #393    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #394    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #395    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #396    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #397    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #398    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #399    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #400    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #401    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #402    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #403    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #404    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #405    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #406    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #407    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #408    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #409    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #410    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #411    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #412    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #413    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #414    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #415    SingleChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:6907:14)
// #416    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #417    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #418    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #419    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #420    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #421    SingleChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:6907:14)
// #422    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #423    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #424    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #425    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #426    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #427    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #428    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #429    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #430    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #431    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #432    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #433    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #434    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #435    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #436    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #437    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #438    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #439    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #440    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #441    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #442    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #443    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #444    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #445    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #446    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #447    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #448    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #449    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #450    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #451    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #452    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #453    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #454    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #455    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #456    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #457    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #458    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #459    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #460    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #461    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #462    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #463    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #464    SingleChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:6907:14)
// #465    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #466    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #467    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #468    StatelessElement.update (package:flutter/src/widgets/framework.dart:5693:5)
// #469    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #470    SingleChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:6907:14)
// #471    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #472    SingleChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:6907:14)
// #473    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #474    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #475    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #476    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #477    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #478    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #479    SingleChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:6907:14)
// #480    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #481    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #482    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #483    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #484    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #485    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #486    SingleChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:6907:14)
// #487    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #488    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #489    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #490    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #491    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #492    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #493    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #494    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #495    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #496    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #497    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #498    SingleChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:6907:14)
// #499    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #500    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #501    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #502    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #503    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #504    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #505    SingleChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:6907:14)
// #506    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #507    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #508    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #509    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #510    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #511    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #512    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #513    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #514    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #515    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #516    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #517    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #518    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #519    StatelessElement.update (package:flutter/src/widgets/framework.dart:5693:5)
// #520    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #521    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #522    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #523    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #524    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #525    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #526    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #527    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #528    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #529    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #530    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #531    SingleChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:6907:14)
// #532    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #533    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #534    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #535    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #536    _InheritedNotifierElement.update (package:flutter/src/widgets/inherited_notifier.dart:105:11)
// #537    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #538    SingleChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:6907:14)
// #539    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #540    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #541    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #542    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #543    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #544    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #545    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #546    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #547    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #548    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #549    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #550    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #551    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #552    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #553    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #554    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #555    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #556    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #557    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #558    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #559    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #560    StatelessElement.update (package:flutter/src/widgets/framework.dart:5693:5)
// #561    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #562    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #563    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #564    StatelessElement.update (package:flutter/src/widgets/framework.dart:5693:5)
// #565    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #566    SingleChildRenderObjectElement.update (package:flutter/src/widgets/framework.dart:6907:14)
// #567    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #568    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #569    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #570    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #571    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #572    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #573    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #574    ProxyElement.update (package:flutter/src/widgets/framework.dart:5946:5)
// #575    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #576    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #577    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #578    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #579    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #580    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #581    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #582    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #583    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #584    StatefulElement.update (package:flutter/src/widgets/framework.dart:5803:5)
// #585    Element.updateChild (package:flutter/src/widgets/framework.dart:3941:15)
// #586    ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5642:16)
// #587    StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5780:11)
// #588    Element.rebuild (package:flutter/src/widgets/framework.dart:5333:7)
// #589    BuildScope._tryRebuild (package:flutter/src/widgets/framework.dart:2693:15)
// #590    BuildScope._flushDirtyElements (package:flutter/src/widgets/framework.dart:2752:11)
// #591    BuildOwner.buildScope (package:flutter/src/widgets/framework.dart:3048:18)
// #592    WidgetsBinding.drawFrame (package:flutter/src/widgets/binding.dart:1162:21)
// #593    RendererBinding._handlePersistentFrameCallback (package:flutter/src/rendering/binding.dart:468:5)
// #594    SchedulerBinding._invokeFrameCallback (package:flutter/src/scheduler/binding.dart:1397:15)
// #595    SchedulerBinding.handleDrawFrame (package:flutter/src/scheduler/binding.dart:1318:9)
// #596    SchedulerBinding._handleDrawFrame (package:flutter/src/scheduler/binding.dart:1176:5)
// #597    _invoke (dart:ui/hooks.dart:312:13)
// #598    PlatformDispatcher._drawFrame (dart:ui/platform_dispatcher.dart:419:5)
// #599    _drawFrame (dart:ui/hooks.dart:283:31)

// The AddComponentViewmodel sending notification was:
//   Instance of 'AddComponentViewmodel'
// ════════════════════════════════════════════════════════════════════════════════════════════════════
