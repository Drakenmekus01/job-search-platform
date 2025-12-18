// File: auth/auth_service.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ✅ Register user (worker or client)
  Future<UserModel> register({
    required String firstName,
    required String middleName,
    required String lastName,
    required String email,
    required String password,
    required String role, // 'client' or 'worker'
  }) async {
    // Create user in Firebase Authentication
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Build user model
    final user = UserModel(
      uid: cred.user!.uid,
      firstName: firstName,
      middleName: middleName,
      lastName: lastName,
      email: email,
      role: role,
    );

    // Save user data to 'users' collection
    await _firestore.collection('users').doc(user.uid).set(user.toMap());

    // If role is worker, create a corresponding document in 'workers' collection
    if (role == 'worker') {
      await _firestore.collection('workers').doc(user.uid).set({
        'name': user.fullName,
        'email': user.email,
        'phone': '',
        'age': null,
        'address': '',
        'skills': [],
        'projects': [],
        'services': [],
      });
    }

    // Optionally, if role is client, you can create a 'clients' doc as well
    // if needed in the future:
    // else if (role == 'client') {
    //   await _firestore.collection('clients').doc(user.uid).set({
    //     'name': user.fullName,
    //     'email': user.email,
    //     // other client-specific fields
    //   });
    // }

    return user;
  }

  // ✅ Login user (fetch data from Firestore)
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final doc = await _firestore.collection('users').doc(cred.user!.uid).get();

    if (!doc.exists) {
      throw Exception("User data not found in Firestore.");
    }

    return UserModel.fromMap(doc.data()!);
  }

  // ✅ Logout user
  Future<void> logout() async {
    await _auth.signOut();
  }
}
