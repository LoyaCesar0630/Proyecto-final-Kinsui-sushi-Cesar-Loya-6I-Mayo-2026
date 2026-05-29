import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  Future<bool> login(String email, String password) async {
    try {
      UserCredential res = await _auth.signInWithEmailAndPassword(email: email, password: password);
      await _fetchUserData(res.user!.uid);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> register(String name, String email, String password, String phone) async {
  try {
    UserCredential res = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    await _db.collection('users').doc(res.user!.uid).set({
      'name': name,
      'email': email,
      'phone': phone,
      'favoriteRoll': 'Ninguno',
      'isAdmin': false,
    });
    await _fetchUserData(res.user!.uid);
    return true;
  } catch (e) {
    return false;
  }
}

Future<void> updateProfile(String name, String phone, String favoriteRoll) async {
  if (_currentUser != null) {
    await _db.collection('users').doc(_currentUser!.uid).update({
      'name': name,
      'phone': phone,
      'favoriteRoll': favoriteRoll,
    });
    _currentUser = UserModel(
      uid: _currentUser!.uid,
      name: name,
      email: _currentUser!.email,
      phone: phone,
      favoriteRoll: favoriteRoll,
      isAdmin: _currentUser!.isAdmin,
    );
    notifyListeners();
  }
}

  Future<void> _fetchUserData(String uid) async {
    DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      _currentUser = UserModel.fromFirestore(doc.data() as Map<String, dynamic>, uid);
      notifyListeners();
    }
  }


  Future<void> logout() async {
    await _auth.signOut();
    _currentUser = null;
    notifyListeners();
  }
}