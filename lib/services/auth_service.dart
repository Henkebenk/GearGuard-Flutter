import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:gearguard/models/user_model.dart';
import 'package:gearguard/repositories/user_repository.dart';
import 'package:gearguard/services/startup_service.dart';
import 'package:gearguard/services/strava_service.dart';
import 'package:gearguard/utils/crop_image_config.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

/// Manages authentication states and user-related operations
class AuthService extends ChangeNotifier {
  // Firebase instances
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Services and repositories
  final UserRepository _userRepository;
  final StravaService _stravaService;
  final StartupService _startupService;

  // State
  UserModel? _userModel;
  bool _isLoading = true;

  // Getters
  UserModel? get currentUser => _userModel;
  bool get isLoading => _isLoading;

  // Constructor
  AuthService({
    required UserRepository userRepository,
    required StravaService stravaService,
    required StartupService startupService,
  })  : _userRepository = userRepository,
        _stravaService = stravaService,
        _startupService = startupService {
    _initializeAuthStateListener();
  }

  // Listeners and Initialization
  void _initializeAuthStateListener() {
    _auth.authStateChanges().listen(_handleAuthStateChange);
  }

  Future<void> _handleAuthStateChange(User? user) async {
    _updateUserModel(user);

    if (user != null) {
      await _startupService.handleUserSignIn(_userModel!);
    }

    _isLoading = false;
    notifyListeners();
  }

  void _updateUserModel(User? user) {
    _userModel = user != null ? UserModel.fromFirebaseUser(user) : null;
  }

  // Authentication methods
  Future<void> signInWithEmail(String email, String password) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    _updateUserModel(result.user);
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    final googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) return;

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await _auth.signInWithCredential(credential);
    _updateUserModel(userCredential.user);
    notifyListeners();
  }

  Future<void> signInWithFacebook() async {
    final result = await FacebookAuth.instance.login();
    if (result.status != LoginStatus.success) return;

    final credential =
        FacebookAuthProvider.credential(result.accessToken!.tokenString);
    final userCredential = await _auth.signInWithCredential(credential);
    _updateUserModel(userCredential.user);
    notifyListeners();
  }

  Future<void> signUpWithEmail(
      String email, String password, String displayName) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await result.user?.updateDisplayName(displayName);
    await result.user?.reload();
    _updateUserModel(_auth.currentUser);
    await _userRepository.updatePublicDisplayname(
        currentUser!.uid, displayName);
    notifyListeners();
  }

  // Profile management methods
  Future<void> updateUserPhoto(CropImageConfig cropConfig) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final croppedImage = await _getProfileImage(cropConfig);
    if (croppedImage == null) return;

    final imageUrl = await _uploadProfileImage(user.uid, croppedImage);
    await _updateUserProfileImage(user, imageUrl);
  }

  Future<CroppedFile?> _getProfileImage(CropImageConfig cropConfig) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return null;

    return ImageCropper().cropImage(
      sourcePath: image.path,
      aspectRatio: CropAspectRatio(ratioX: 1, ratioY: 1),
      compressQuality: 50,
      uiSettings: [cropConfig.toAndroidSettings()],
    );
  }

  Future<String> _uploadProfileImage(
      String userId, CroppedFile croppedImage) async {
    final storageRef = _storage.ref().child('user_images').child(userId);
    final imageRef = storageRef.child(userId);
    final imageBytes = await croppedImage.readAsBytes();
    await imageRef.putData(imageBytes);
    return imageRef.getDownloadURL();
  }

  Future<void> _updateUserProfileImage(User user, String imageUrl) async {
    await user.updatePhotoURL(imageUrl);
    await _userRepository.updatePublicImageUrl(user.uid, imageUrl);
    await user.reload();
    _updateUserModel(_auth.currentUser);
    notifyListeners();
  }

  Future<void> updateDisplayName(String newDisplayName) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await user.updateDisplayName(newDisplayName);
    await user.reload();
    _updateUserModel(_auth.currentUser);
    await _userRepository.updatePublicDisplayname(user.uid, newDisplayName);
    notifyListeners();
  }

  Future<void> updatePassword(
      String currentPassword, String newPassword) async {
    final user = _auth.currentUser;
    if (user?.email == null) return;

    final cred = EmailAuthProvider.credential(
        email: user!.email!, password: currentPassword);

    await user.reauthenticateWithCredential(cred);
    await user.updatePassword(newPassword);
  }

  Future<void> forgotPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  String getUserProviderId() {
    return _auth.currentUser?.providerData[0].providerId ?? '';
  }

  Future<void> signOut() async {
    if (await FacebookAuth.instance.accessToken != null) {
      await FacebookAuth.instance.logOut();
    }
    await GoogleSignIn().signOut();
    await _auth.signOut();
    _userModel = null;
    _stravaService.clearStravaState();
    notifyListeners();
  }
}
