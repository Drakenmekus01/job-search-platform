// File: worker/manage_services.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ManageServicesPage extends StatefulWidget {
  final String? workerId;

  const ManageServicesPage({super.key, this.workerId});

  @override
  State<ManageServicesPage> createState() => _ManageServicesPageState();
}

class _ManageServicesPageState extends State<ManageServicesPage>
    with SingleTickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  late TabController _tabController;

  String get _currentWorkerId =>
      widget.workerId ?? _auth.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  Future<void> _updateWorkerData(String field, dynamic value) async {
    if (_currentWorkerId.isEmpty) return;
    await _firestore.collection('workers').doc(_currentWorkerId).set({
      field: value,
    }, SetOptions(merge: true));
  }

  // ---------- SERVICE SECTION ----------
  void _addServiceDialog(List<Map<String, dynamic>> services) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Service"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            TextField(
              controller: priceCtrl,
              decoration: const InputDecoration(labelText: "Price"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleCtrl.text.isEmpty) return;
              services.add({
                "title": titleCtrl.text.trim(),
                "desc": descCtrl.text.trim(),
                "price": double.tryParse(priceCtrl.text) ?? 0,
              });
              await _updateWorkerData('services', services);
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  void _editServiceDialog(List<Map<String, dynamic>> services, int index) {
    final s = services[index];
    final titleCtrl = TextEditingController(text: s['title']);
    final descCtrl = TextEditingController(text: s['desc']);
    final priceCtrl = TextEditingController(text: s['price'].toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Service"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            TextField(
              controller: priceCtrl,
              decoration: const InputDecoration(labelText: "Price"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              services[index] = {
                "title": titleCtrl.text.trim(),
                "desc": descCtrl.text.trim(),
                "price": double.tryParse(priceCtrl.text) ?? 0,
              };
              await _updateWorkerData('services', services);
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteService(
    List<Map<String, dynamic>> services,
    int index,
  ) async {
    services.removeAt(index);
    await _updateWorkerData('services', services);
  }

  // ---------- SKILLS SECTION ----------
  void _addSkillDialog(List<String> skills) {
    final skillCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Skill"),
        content: TextField(
          controller: skillCtrl,
          decoration: const InputDecoration(labelText: "Skill Name"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (skillCtrl.text.isEmpty) return;
              skills.add(skillCtrl.text.trim());
              await _updateWorkerData('skills', skills);
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteSkill(List<String> skills, int index) async {
    skills.removeAt(index);
    await _updateWorkerData('skills', skills);
  }

  // ---------- PROJECTS SECTION ----------
  void _addProjectDialog(List<Map<String, dynamic>> projects) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final linkCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Project"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: "Project Title"),
            ),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            TextField(
              controller: linkCtrl,
              decoration: const InputDecoration(labelText: "Link (optional)"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleCtrl.text.isEmpty) return;
              projects.add({
                "title": titleCtrl.text.trim(),
                "desc": descCtrl.text.trim(),
                "link": linkCtrl.text.trim(),
              });
              await _updateWorkerData('projects', projects);
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  void _editProjectDialog(List<Map<String, dynamic>> projects, int index) {
    final p = projects[index];
    final titleCtrl = TextEditingController(text: p['title']);
    final descCtrl = TextEditingController(text: p['desc']);
    final linkCtrl = TextEditingController(text: p['link']);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Project"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: "Project Title"),
            ),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            TextField(
              controller: linkCtrl,
              decoration: const InputDecoration(labelText: "Link"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              projects[index] = {
                "title": titleCtrl.text.trim(),
                "desc": descCtrl.text.trim(),
                "link": linkCtrl.text.trim(),
              };
              await _updateWorkerData('projects', projects);
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProject(
    List<Map<String, dynamic>> projects,
    int index,
  ) async {
    projects.removeAt(index);
    await _updateWorkerData('projects', projects);
  }

  @override
  Widget build(BuildContext context) {
    if (_currentWorkerId.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("Worker not authenticated.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Portfolio"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Services"),
            Tab(text: "Skills"),
            Tab(text: "Projects"),
          ],
        ),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _firestore
            .collection('workers')
            .doc(_currentWorkerId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data?.data() ?? {};
          final services = List<Map<String, dynamic>>.from(
            data['services'] ?? [],
          );
          final skills = List<String>.from(data['skills'] ?? []);
          final projects = List<Map<String, dynamic>>.from(
            data['projects'] ?? [],
          );

          return TabBarView(
            controller: _tabController,
            children: [
              // SERVICES TAB
              _buildServicesTab(services),
              // SKILLS TAB
              _buildSkillsTab(skills),
              // PROJECTS TAB
              _buildProjectsTab(projects),
            ],
          );
        },
      ),
    );
  }

  Widget _buildServicesTab(List<Map<String, dynamic>> services) {
    return Scaffold(
      body: services.isEmpty
          ? const Center(child: Text("No services added yet"))
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: services.length,
              itemBuilder: (context, index) {
                final s = services[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    title: Text(s['title']),
                    subtitle: Text(s['desc']),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text("₱${(s['price'] ?? 0).toStringAsFixed(2)}"),
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _editServiceDialog(services, index),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteService(services, index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addServiceDialog(services),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSkillsTab(List<String> skills) {
    return Scaffold(
      body: skills.isEmpty
          ? const Center(child: Text("No skills added yet"))
          : ListView.builder(
              itemCount: skills.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 10,
                  ),
                  child: ListTile(
                    title: Text(skills[index]),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteSkill(skills, index),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addSkillDialog(skills),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildProjectsTab(List<Map<String, dynamic>> projects) {
    return Scaffold(
      body: projects.isEmpty
          ? const Center(child: Text("No projects added yet"))
          : ListView.builder(
              itemCount: projects.length,
              itemBuilder: (context, index) {
                final p = projects[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 10,
                  ),
                  child: ListTile(
                    title: Text(p['title']),
                    subtitle: Text(p['desc']),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if ((p['link'] ?? '').isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.link, color: Colors.green),
                            onPressed: () {},
                          ),
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _editProjectDialog(projects, index),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteProject(projects, index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addProjectDialog(projects),
        child: const Icon(Icons.add),
      ),
    );
  }
}
