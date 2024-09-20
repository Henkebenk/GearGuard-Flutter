import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:gearguard/features/authentication/models/user_model.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  UserModel? _userModel;
  bool isLoading = true;

  AuthService() {
    _auth.authStateChanges().listen((User? user) {
      _updateUserModel(user);
      isLoading = false;
      notifyListeners();
    });
  }

  UserModel? get currentUser => _userModel;

  void _updateUserModel(User? user) {
    _userModel = user != null ? UserModel.fromFirebaseUser(user) : null;
  }

  Future<void> refreshUserData() async {
    User? freshUser = _auth.currentUser;
    if (freshUser != null) {
      await freshUser.reload();
      freshUser = _auth.currentUser; // Get the updated user
      _updateUserModel(freshUser);
      notifyListeners();
    }
  }

  Future<UserModel?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _updateUserModel(result.user);
      notifyListeners();
      return _userModel;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<UserModel?> signInWithGoogle() async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      // Obtain the auth details from the request
      final GoogleSignInAuthentication? googleAuth =
          await googleUser?.authentication;
      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth?.accessToken,
        idToken: googleAuth?.idToken,
      );
      // Once signed in, return the UserModel
      final UserCredential userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      _updateUserModel(userCredential.user);
      notifyListeners();
      return _userModel;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<bool> signInWithFacebook() async {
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
        return true;
      } else {
        print(result.status);
        print(result.message);
        return false;
      }
    } catch (e) {
      print(e.toString());
      return false;
    }
  }

  Future<UserModel?> register(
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
      return _userModel;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<void> updateUserPhoto(String url) async {
  try {
    User? user = _auth.currentUser;
    if (user != null) {
      await user.updatePhotoURL(url);
      await user.reload();
      
      _updateUserModel(_auth.currentUser);
      
      notifyListeners();
      print("User photo URL updated successfully");
    } else {
      print("No user is currently signed in");
    }
  } catch (e) {
    print("Error updating user photo: $e");
    rethrow;
  }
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
    notifyListeners();
  }
}
