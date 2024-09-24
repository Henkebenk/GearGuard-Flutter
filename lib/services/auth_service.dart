import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:gearguard/models/user_model.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  UserModel? _userModel;
  bool isLoading = true;

  AuthService() {
    _auth.authStateChanges().listen((User? user) {
      print(
          '--------------------------------------------------------------------User update-------------------------------------------------------------');
      _updateUserModel(user);
      isLoading = false;
      notifyListeners();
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
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _updateUserModel(result.user);
      notifyListeners();
    } catch (e) {
      print(e.toString());
      rethrow;
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      print('Starting Google Sign In process...');

      print('Attempting silent sign in...');
      GoogleSignInAccount? googleUser = await _googleSignIn.signInSilently();

      if (googleUser == null) {
        print('Silent sign in failed. Attempting regular sign in...');
        googleUser = await _googleSignIn.signIn();
      }

      if (googleUser == null) {
        print('Google Sign In was canceled by the user');
        return;
      }

      print('Google Sign In successful. User: ${googleUser.email}');
      print('Attempting to get auth details...');
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      print(
          'Auth details obtained. Access Token: ${googleAuth.accessToken != null}');
      print('Auth details obtained. ID Token: ${googleAuth.idToken != null}');

      print('Creating Firebase credential...');
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      print('Attempting to sign in to Firebase...');
      final UserCredential userCredential =
          await _auth.signInWithCredential(credential);

      print('Firebase sign in successful. User: ${userCredential.user?.email}');
      _updateUserModel(userCredential.user);
      notifyListeners();
    } on PlatformException catch (e) {
      print('PlatformException during Google Sign In:');
      print('  Code: ${e.code}');
      print('  Message: ${e.message}');
      print('  Details: ${e.details}');
      rethrow;
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException during Google Sign In:');
      print('  Code: ${e.code}');
      print('  Message: ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected error during Google Sign In: ${e.toString()}');
      if (e is Error) {
        print('Stacktrace: ${e.stackTrace}');
      }
      rethrow;
    }
  }
  // Future<void> signInWithGoogle() async {
  //   try {
  //     final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
  //     final GoogleSignInAuthentication? googleAuth =
  //         await googleUser?.authentication;

  //     final credential = GoogleAuthProvider.credential(
  //       accessToken: googleAuth?.accessToken,
  //       idToken: googleAuth?.idToken,
  //     );
  //     // Once signed in, return the UserModel
  //     final UserCredential userCredential =
  //         await FirebaseAuth.instance.signInWithCredential(credential);
  //     _updateUserModel(userCredential.user);
  //     notifyListeners();
  //   } catch (e) {
  //     print(e.toString());
  //     rethrow;
  //   }
  // }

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
  Future<void> registerWithEmail(
      String email, String password, String displayName) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await result.user?.updateDisplayName(displayName);
      await result.user?.reload();
      _updateUserModel(_auth.currentUser);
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

        // Get url of uploaded image and update user photoUrl
        String url = await imageRef.getDownloadURL();
        await user.updatePhotoURL(url);

        // Reload firebaseUser object and update local model
        await user.reload();
        _updateUserModel(_auth.currentUser);
      } else {
        print("No user is currently signed in");
      }
    } catch (e) {
      print("Error updating user photo: $e");
      rethrow;
    }
  }

  Future<void> updateDisplayName(String newDisplayName) async {
    try {
      User? user = _auth.currentUser;
      await user?.updateDisplayName(newDisplayName);
      await user?.reload();
      _updateUserModel(_auth.currentUser);
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }

  Future<void> updatePassword(
      String currentPassword, String newPassword) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final cred = EmailAuthProvider.credential(
          email: user!.email!, password: currentPassword);

      user.reauthenticateWithCredential(cred).then((value) {
        user.updatePassword(newPassword).then((_) {
          print("Succesfully changed password");
        }).catchError((error) {
          print("Error while changing password: $error");
        });
      }).catchError((error) {
        print("Error while changing password: $error");
      });

      await user.updatePassword(newPassword);
    } catch (e) {
      print("Error when updating user password");
      rethrow;
    }
  }

  Future<void> forgotPassword(String email) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
    } catch (error) {
      print(error);
      rethrow;
    }
  }

  // Sign out current user from facebook, google or email
  Future<void> signOut() async {
    final AccessToken? facebookAccessToken =
        await FacebookAuth.instance.accessToken;
    if (facebookAccessToken != null) {
      await FacebookAuth.instance.logOut();
    }
    await GoogleSignIn().signOut();
    await _auth.signOut();
    _userModel = null;
    notifyListeners();
  }
}
