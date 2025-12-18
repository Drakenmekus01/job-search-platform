// File: client/widgets/worker_card.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../worker_profile_view.dart';
import '../worker_profile_limited.dart';
import '../../services/client_service.dart';

class WorkerCard extends StatefulWidget {
  final Map<String, dynamic> worker;
  final String clientId;
  final ClientService service;
  final bool isSubscribed;

  const WorkerCard({
    super.key,
    required this.worker,
    required this.clientId,
    required this.service,
    this.isSubscribed = false,
  });

  @override
  State<WorkerCard> createState() => _WorkerCardState();
}

class _WorkerCardState extends State<WorkerCard> {
  bool _loading = false;

  Future<void> _subscribe() async {
    if (_loading || widget.isSubscribed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isSubscribed
                ? 'Already subscribed!'
                : 'Processing payment...',
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: widget.isSubscribed
              ? Colors.orange.shade600
              : Colors.blueGrey,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Subscribe & Pay'),
        content: const Text(
          'Pay ₱100 to subscribe and view this worker\'s private information?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Pay'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _loading = true);

    try {
      await widget.service.subscribeToWorker(
        clientId: widget.clientId,
        workerId: widget.worker['uid'] ?? '',
        paid: true,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Subscription successful!'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.green.shade600,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red.shade600,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _getWorkerFullName(Map<String, dynamic> worker) {
    final firstName = worker['firstName'] ?? '';
    final middleName = worker['middleName'] ?? '';
    final lastName = worker['lastName'] ?? '';
    return '$firstName $middleName $lastName'.trim();
  }

  @override
  Widget build(BuildContext context) {
    final worker = widget.worker;
    final theme = Theme.of(context);
    final name = _getWorkerFullName(worker);
    final services = List<Map<String, dynamic>>.from(worker['services'] ?? []);
    final skills = List<String>.from(worker['skills'] ?? []);

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('subscriptions')
          .where('client_id', isEqualTo: widget.clientId)
          .where('worker_id', isEqualTo: worker['uid'])
          .where('status', isEqualTo: 'active')
          .limit(1)
          .snapshots(),
      builder: (context, snapshot) {
        final isSubscribed = snapshot.hasData && snapshot.data!.docs.isNotEmpty;

        return Card(
          color: theme.cardColor,
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              final workerId = worker['uid'] ?? '';
              if (isSubscribed) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WorkerProfileView(
                      workerId: workerId,
                      clientId: widget.clientId,
                    ),
                  ),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WorkerProfileLimited(
                      workerId: workerId,
                      clientId: widget.clientId,
                    ),
                  ),
                );
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // --- Left: Worker info ---
                  Expanded(
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.grey.shade300,
                          child: Icon(
                            Icons.person,
                            size: 32,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name.isNotEmpty ? name : 'Unnamed Worker',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              if (services.isNotEmpty)
                                Text(
                                  'Services: ${services.map((s) => s['title']).join(', ')}',
                                  style: theme.textTheme.bodySmall,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              if (skills.isNotEmpty)
                                Text(
                                  'Skills: ${skills.join(', ')}',
                                  style: theme.textTheme.bodySmall,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              if (isSubscribed)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Row(
                                    children: const [
                                      Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                        size: 16,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Subscribed',
                                        style: TextStyle(
                                          color: Colors.green,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // --- Right: Subscribe button / loader ---
                  if (_loading)
                    const SizedBox(
                      width: 36,
                      height: 36,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else if (!isSubscribed)
                    ElevatedButton(
                      onPressed: _subscribe,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(100, 40),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Subscribe'),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
