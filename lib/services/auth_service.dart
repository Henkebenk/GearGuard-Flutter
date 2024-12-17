import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:gearguard/repositories/user_repository.dart';
import 'package:gearguard/services/startup_service.dart';
import 'package:gearguard/services/strava_service.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:gearguard/models/user_model.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  UserModel? _userModel;
  UserRepository userRepository;
  final StravaService _stravaService;
  final StartupService _startupService;
  bool isLoading = true;

  AuthService({
    required this.userRepository,
    required StravaService stravaService,
    required StartupService startupService,
  })  : _stravaService = stravaService,
        _startupService = startupService {
    _auth.authStateChanges().listen((User? user) async {
      print('\x1B[32m ---------- [ User update ] ---------- \x1B[0m');
      try {
        _updateUserModel(user);

        // if (user != null) {
        //   final userDetails = await userRepository.getUser(user.uid);
        //   if (userDetails?.stravaAthleteId != null) {
        //     _stravaService.connectToStrava();
        //   }
        // }

        if (user != null) {
          await _startupService.handleUserSignIn(_userModel!);
        } else {
          await _startupService.handleUserSignOut();
        }

        isLoading = false;
        notifyListeners();
      } catch (e) {
        print('Error in auth state changes: $e');
        isLoading = false;
        notifyListeners();
      }
    });
  }

  UserModel? get currentUser => _userModel;

  void _updateUserModel(User? user) {
    if (user != null) {
      _userModel = UserModel.fromFirebaseUser(user);
    } else {
      _userModel = null;
    }
  }

  Future<void> signInWithEmail(String email, String password) async {
    UserCredential result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    _updateUserModel(result.user);
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      final GoogleSignInAuthentication? googleAuth =
          await googleUser?.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth?.accessToken,
        idToken: googleAuth?.idToken,
      );

      // Once signed in, return the UserModel
      final UserCredential userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      _updateUserModel(userCredential.user);
      notifyListeners();
    } catch (e) {
      print(e.toString());
      rethrow;
    }
  }

  Future<void> signInWithFacebook() async {
    try {
      final LoginResult result = await FacebookAuth.instance.login();
      if (result.status == LoginStatus.success) {
        final AccessToken accessToken = result.accessToken!;
        final OAuthCredential facebookAuthCredential =
            FacebookAuthProvider.credential(accessToken.tokenString);
        final UserCredential userCredential = await FirebaseAuth.instance
            .signInWithCredential(facebookAuthCredential);
        _updateUserModel(userCredential.user);
        notifyListeners();
      } else {
        print(result.status);
        print(result.message);
        throw (result.status);
      }
    } catch (e) {
      print(e.toString());
      rethrow;
    }
  }

  // Register user with email
  Future<void> signUpWithEmail(
      String email, String password, String displayName) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await result.user?.updateDisplayName(displayName);
      await result.user?.reload();
      _updateUserModel(_auth.currentUser);
      userRepository.updatePublicDisplayname(currentUser!.uid, displayName);

      notifyListeners();
    } catch (e) {
      print(e.toString());
      rethrow;
    }
  }

  // Update Profile picture
  Future<void> updateUserPhoto(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;
    if (!context.mounted) return;

    try {
      final croppedImage = await ImageCropper().cropImage(
        sourcePath: image.path,
        aspectRatio: CropAspectRatio(ratioX: 1, ratioY: 1),
        compressQuality: 50,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: "Crop image",
            toolbarColor: Theme.of(context).colorScheme.surface,
            toolbarWidgetColor: Theme.of(context).colorScheme.onSurface,
            activeControlsWidgetColor: Theme.of(context).colorScheme.primary,
            backgroundColor: Theme.of(context).colorScheme.surface,
            hideBottomControls: true,
            aspectRatioPresets: [
              CropAspectRatioPreset.square,
            ],
          ),
        ],
      );
      User? user = _auth.currentUser;

      if (user != null && croppedImage != null) {
        //Upload sent in image
        final userId = user.uid;
        final storage = FirebaseStorage.instance;
        final storageRef = storage.ref().child('user_images').child(userId);
        final imageRef = storageRef.child(userId);
        final imageBytes = await croppedImage.readAsBytes();
        await imageRef.putData(imageBytes);

        // Get url of uploaded image and update user photoUlr
        String url = await imageRef.getDownloadURL();
        await user.updatePhotoURL(url);
        await userRepository.updatePublicImageUrl(user.uid, url);

        await user.reload();
        _updateUserModel(_auth.currentUser);
        notifyListeners();
      } else {
        print("No user is currently signed in");
      }
    } catch (e) {
      print("Error updating user photo: $e");
      rethrow;
    }
  }

  Future<void> updateDisplayName(String newDisplayName) async {
    User? user = _auth.currentUser;
    await user?.updateDisplayName(newDisplayName);
    await user?.reload();
    _updateUserModel(_auth.currentUser);
    await userRepository.updatePublicDisplayname(user!.uid, newDisplayName);
    notifyListeners();
  }

  Future<void> updatePassword(
      String currentPassword, String newPassword) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) {
      throw Exception("No authenticated user found or user email is null");
    }

    final cred = EmailAuthProvider.credential(
        email: user.email!, password: currentPassword);

    await user.reauthenticateWithCredential(cred);

    await user.updatePassword(newPassword);
  }

  Future<void> forgotPassword(String email) async {
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  }

  String getUserProviderId() {
    return _auth.currentUser!.providerData[0].providerId;
  }

  Future<void> signOut() async {
    final AccessToken? facebookAccessToken =
        await FacebookAuth.instance.accessToken;
    if (facebookAccessToken != null) {
      await FacebookAuth.instance.logOut();
    }
    await GoogleSignIn().signOut();
    await _auth.signOut();
    _userModel = null;
    await _stravaService.logOut();
    notifyListeners();
  }
}
