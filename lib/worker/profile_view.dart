// File: worker/profile_view.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WorkerProfileView extends StatefulWidget {
  const WorkerProfileView({super.key});

  @override
  State<WorkerProfileView> createState() => _WorkerProfileViewState();
}

class _WorkerProfileViewState extends State<WorkerProfileView> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _loading = true;
  Map<String, dynamic> _workerData = {};

  @override
  void initState() {
    super.initState();
    _loadWorkerData();
  }

  Future<void> _loadWorkerData() async {
    setState(() => _loading = true);
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      setState(() => _loading = false);
      return;
    }

    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        _workerData = doc.data() ?? {};
      }
    } catch (e) {
      debugPrint('❌ Error loading profile: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _updateField(String field, dynamic value) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    try {
      await _firestore.collection('users').doc(uid).update({field: value});
      await _loadWorkerData();
    } catch (e) {
      debugPrint('❌ Error updating field: $e');
    }
  }

  void _editFieldDialog(String title, String field, String current) {
    final controller = TextEditingController(text: current);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Edit $title"),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: title),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await _updateField(field, controller.text.trim());
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  int _calculateAge(String? birthdate) {
    if (birthdate == null || birthdate.isEmpty) return 0;
    try {
      final birth = DateTime.parse(birthdate);
      final now = DateTime.now();
      int age = now.year - birth.year;
      if (now.month < birth.month ||
          (now.month == birth.month && now.day < birth.day)) {
        age--;
      }
      return age;
    } catch (_) {
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final worker = _workerData;
    final age = _calculateAge(worker['birthdate']);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.person, size: 22),
            SizedBox(width: 8),
            Text("Profile", style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile Header
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: Colors.blueGrey.shade100,
                  child: const Icon(
                    Icons.person_rounded,
                    size: 50,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  worker['name'] ?? 'Unnamed Worker',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  worker['role'] ?? 'Freelancer',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Contact Information
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 3,
            child: Column(
              children: [
                _infoTile(
                  icon: Icons.email,
                  label: "Email",
                  value: worker['email'] ?? 'No email provided',
                  onEdit: () =>
                      _editFieldDialog('Email', 'email', worker['email'] ?? ''),
                ),
                const Divider(height: 0),
                _infoTile(
                  icon: Icons.phone,
                  label: "Phone",
                  value: worker['phone'] ?? 'No phone number',
                  onEdit: () =>
                      _editFieldDialog('Phone', 'phone', worker['phone'] ?? ''),
                ),
                const Divider(height: 0),
                _infoTile(
                  icon: Icons.cake,
                  label: "Age",
                  value: age > 0 ? "$age years old" : 'N/A',
                  onEdit: () => _editFieldDialog(
                    'Birthdate (YYYY-MM-DD)',
                    'birthdate',
                    worker['birthdate'] ?? '',
                  ),
                ),
                const Divider(height: 0),
                _infoTile(
                  icon: Icons.location_on,
                  label: "Address",
                  value: worker['address'] ?? 'No address specified',
                  onEdit: () => _editFieldDialog(
                    'Address',
                    'address',
                    worker['address'] ?? '',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // About Section
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 3,
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text("About Me"),
              subtitle: Text(
                worker['bio'] ??
                    "Add a short description about yourself, your experience, or your specialization.",
              ),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () =>
                    _editFieldDialog('About Me', 'bio', worker['bio'] ?? ''),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onEdit,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
      trailing: IconButton(icon: const Icon(Icons.edit), onPressed: onEdit),
    );
  }
}
