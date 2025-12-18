// File: client/worker_profile_view.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/client_service.dart';

class WorkerProfileView extends StatefulWidget {
  final String workerId;
  final String clientId;

  const WorkerProfileView({
    super.key,
    required this.workerId,
    required this.clientId,
  });

  @override
  State<WorkerProfileView> createState() => _WorkerProfileViewState();
}

class _WorkerProfileViewState extends State<WorkerProfileView> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ClientService _service = ClientService();

  bool _loading = true;
  bool _subscribed = false;
  Map<String, dynamic> _userData = {};
  Map<String, dynamic> _workerData = {};

  @override
  void initState() {
    super.initState();
    _loadWorkerProfile();
  }

  Future<void> _loadWorkerProfile() async {
    setState(() => _loading = true);

    try {
      final userDoc = await _firestore
          .collection('users')
          .doc(widget.workerId)
          .get();
      final workerDoc = await _firestore
          .collection('workers')
          .doc(widget.workerId)
          .get();

      final isSubscribed = await _service.hasSubscribed(
        widget.clientId,
        widget.workerId,
      );

      setState(() {
        _userData = userDoc.data() ?? {};
        _workerData = workerDoc.data() ?? {};
        _subscribed = isSubscribed;
        _loading = false;
      });
    } catch (e) {
      debugPrint("❌ Error loading profile: $e");
      setState(() => _loading = false);
    }
  }

  Future<void> _subscribeWorker() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Subscribe & Pay"),
        content: const Text("Pay ₱100 to unlock full worker profile?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Pay ₱100"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await _service.subscribeToWorker(
      clientId: widget.clientId,
      workerId: widget.workerId,
      paid: true,
    );

    await _loadWorkerProfile();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Subscription successful! Full profile unlocked."),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final user = _userData;
    final worker = _workerData;
    final skills = List<String>.from(worker['skills'] ?? []);
    final projects = List<Map<String, dynamic>>.from(worker['projects'] ?? []);
    final services = List<Map<String, dynamic>>.from(worker['services'] ?? []);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Worker Profile"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- Avatar + Name ---
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 35,
                    child: Icon(Icons.person, size: 40),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      user['name'] ??
                          "${user['firstName'] ?? ''} ${user['lastName'] ?? ''}",
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // --- Basic Info (visible only if subscribed) ---
          if (_subscribed)
            _buildInfoCard("Basic Information", [
              _buildInfoTile("Email", user['email']),
              _buildInfoTile("Phone", user['phone']),
              _buildInfoTile("Address", user['address']),
              _buildInfoTile("Birthdate", user['birthdate']),
              _buildInfoTile("Bio", user['bio']),
            ])
          else
            _buildLockedCard(),

          const SizedBox(height: 12),

          // --- Portfolio Section ---
          _buildInfoCard("Portfolio", [
            const SizedBox(height: 8),
            _buildSubSection(
              "Skills",
              skills.isEmpty
                  ? [const Text("No skills listed")]
                  : skills.map((s) => Chip(label: Text(s))).toList(),
            ),
            const SizedBox(height: 8),
            _buildSubSection(
              "Services",
              services.isEmpty
                  ? [const Text("No services added")]
                  : services.map((s) {
                      return ListTile(
                        leading: const Icon(Icons.build),
                        title: Text(s['title'] ?? 'Untitled'),
                        subtitle: Text(s['desc'] ?? ''),
                        trailing: Text(
                          s['price'] != null ? "₱${s['price']}" : '',
                        ),
                      );
                    }).toList(),
            ),
            const SizedBox(height: 8),
            _buildSubSection(
              "Projects",
              projects.isEmpty
                  ? [const Text("No projects available")]
                  : projects.map((p) {
                      return ListTile(
                        leading: const Icon(Icons.folder),
                        title: Text(p['title'] ?? 'Untitled Project'),
                        subtitle: Text(p['desc'] ?? ''),
                        trailing:
                            (p['link'] != null &&
                                p['link'].toString().isNotEmpty)
                            ? IconButton(
                                icon: const Icon(Icons.link),
                                onPressed: () {},
                              )
                            : null,
                      );
                    }).toList(),
            ),
          ]),

          const SizedBox(height: 20),

          if (!_subscribed)
            Center(
              child: ElevatedButton.icon(
                onPressed: _subscribeWorker,
                icon: const Icon(Icons.lock_open),
                label: const Text("Subscribe for ₱100"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- Reusable Components ---
  Widget _buildInfoCard(String title, List<Widget> children) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildSubSection(String label, List<Widget> content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.blue,
          ),
        ),
        const SizedBox(height: 6),
        ...content,
      ],
    );
  }

  Widget _buildInfoTile(String label, dynamic value) {
    return ListTile(
      dense: true,
      title: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
      subtitle: Text(
        value?.toString().isNotEmpty == true
            ? value.toString()
            : "Not provided",
      ),
    );
  }

  Widget _buildLockedCard() {
    return Card(
      color: Colors.orange.shade100,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: const ListTile(
        leading: Icon(Icons.lock_outline, color: Colors.orange),
        title: Text(
          'Profile details are locked',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          'Subscribe to unlock personal info like contact details.',
        ),
      ),
    );
  }
}
