import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gearguard/model/user_model.dart';

class AuthViewModel extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  User? _user;
  MyUser? _currentUser;
  String? userImageUrl;
  bool _isInitializing = true;

  AuthViewModel() {
    _initializeAuthState();
  }

  Future<void> _initializeAuthState() async {
    _auth.authStateChanges().listen((User? user) async {
      _user = user;
      if (_user != null) {
        await _loadCurrentUser();
      }
      _isInitializing = false;
      print("AUTH STATE INITIALIZED-------------------------------");
      notifyListeners();
    });
  }

  User? get user => _user;
  MyUser? get currentUser => _currentUser;
  bool get isSignedIn => _user != null;
  bool get isInitializing => _isInitializing;

  Future<void> signOut() async {
    await _auth.signOut();
    notifyListeners();
  }

  bool isLoggedIn() {
    return _user != null;
  }

  Future<void> register(email, password, displayName) async {
    await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    final user = _auth.currentUser;
    final userId = user!.uid;
    final createdAt = user.metadata.creationTime;

    final newUser = MyUser(
      email: email,
      displayName: displayName,
      createdAt: createdAt!,
      lastLogin: createdAt,
    );

    await _firestore.collection('users').doc(userId).set(newUser.toMap());
    notifyListeners();
  }

  Future<void> logIn(email, password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
    notifyListeners();
  }


  Future<void> _loadCurrentUser() async {
    if (_user != null) {
      final userId = _user!.uid;
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        _currentUser = MyUser.fromMap(doc.data()!);
      }
    }
  }
}
