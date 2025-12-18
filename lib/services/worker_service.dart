// File: lib/services/worker_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class WorkerService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Fetch worker dashboard data including stats, name, and email
  static Future<Map<String, dynamic>> fetchWorkerDashboardData() async {
    final user = _auth.currentUser;
    if (user == null) return {};

    final workerId = user.uid;
    final workerEmail = user.email ?? '';

    try {
      // --- Worker Info ---
      final userDoc = await _firestore.collection('users').doc(workerId).get();
      final userData = userDoc.data() ?? {};
      final firstName = userData['firstName'] ?? '';
      final lastName = userData['lastName'] ?? '';
      final name = '$firstName $lastName'.trim().isEmpty
          ? 'Worker'
          : '$firstName $lastName'.trim();

      // --- Profile Visits ---
      final visitSnapshot = await _firestore
          .collection('visits')
          .where('worker_id', isEqualTo: workerId)
          .get();
      final profileViews = visitSnapshot.docs.length;

      // --- Subscribers (active only) ---
      final subSnapshot = await _firestore
          .collection('subscriptions')
          .where('worker_id', isEqualTo: workerId)
          .where('status', isEqualTo: 'active')
          .get();
      final subscribers = subSnapshot.docs.length;

      // --- Active Services ---
      final serviceSnapshot = await _firestore
          .collection('users')
          .doc(workerId)
          .collection('services')
          .where('status', isEqualTo: 'active')
          .get();
      final activeServices = serviceSnapshot.docs.length;

      return {
        'uid': workerId,
        'email': workerEmail,
        'name': name,
        'profileViews': profileViews,
        'subscribers': subscribers,
        'activeServices': activeServices,
      };
    } catch (e) {
      debugPrint('Error fetching worker dashboard data: $e');
      return {};
    }
  }

  /// Logout the current worker
  static Future<void> logout(BuildContext context) async {
    await _auth.signOut();
    if (context.mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  /// Toggle between light and dark theme (visual only, no Firestore writes)
  static Future<void> toggleTheme(BuildContext context) async {
    final currentBrightness = Theme.of(context).brightness;
    final newMode = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;

    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          newMode == ThemeMode.dark
              ? 'Switched to Dark Mode'
              : 'Switched to Light Mode',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}
