import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hunarlink/core/constants/app_colors.dart';
import 'package:hunarlink/features/worker/data/repositories/worker_repository.dart';

class JobManagementScreen extends ConsumerStatefulWidget {
  const JobManagementScreen({super.key});

  @override
  ConsumerState<JobManagementScreen> createState() => _JobManagementScreenState();
}

class _JobManagementScreenState extends ConsumerState<JobManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late final String _uid;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _uid = FirebaseAuth.instance.currentUser!.uid;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final workerRepo = ref.watch(workerRepositoryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Orders'),
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.border.withOpacity(0.4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.textMuted,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              tabs: const [
                Tab(text: 'Incoming'),
                Tab(text: 'Active'),
                Tab(text: 'History'),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildJobStream(workerRepo, 'pending'),
          _buildJobStream(workerRepo, 'accepted'),
          _buildJobStream(workerRepo, 'completed'),
        ],
      ),
    );
  }

  Widget _buildJobStream(WorkerRepository repo, String status) {
    return StreamBuilder<QuerySnapshot>(
      stream: repo.watchJobsByStatus(_uid, status),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }

        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.folder_open_rounded, size: 40, color: AppColors.textLight.withOpacity(0.7)),
                const SizedBox(height: 8),
                Text('No $status jobs found.', style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            return _ManageJobCard(bookingId: doc.id, data: data, status: status, repo: repo, workerId: _uid);
          },
        );
      },
    );
  }
}

class _ManageJobCard extends StatelessWidget {
  final String bookingId;
  final Map<String, dynamic> data;
  final String status;
  final WorkerRepository repo;
  final String workerId;

  const _ManageJobCard({
    required this.bookingId,
    required this.data,
    required this.status,
    required this.repo,
    required this.workerId,
  });

 void _markComplete(BuildContext context) async {
    final double budget = (data['budget'] ?? 0.0).toDouble();
    try {
      // FIX: Yahan explicit named parameters specify kar diye hain
      await repo.completeJob(
        bookingId: bookingId,
        workerId: workerId,
        earning: budget,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Job marked completed successfully!'), backgroundColor: AppColors.success),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.danger),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(data['title'] ?? 'Task details', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                Text('Rs. ${data['budget'] ?? 0}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 15)),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textLight),
                const SizedBox(width: 6),
                Expanded(child: Text(data['address'] ?? '', style: const TextStyle(fontSize: 13, color: AppColors.textMuted), maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ),
            if (data['description'] != null && data['description'].toString().isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.description_outlined, size: 16, color: AppColors.textLight),
                  const SizedBox(width: 6),
                  Expanded(child: Text(data['description'], style: const TextStyle(fontSize: 13, color: AppColors.textMuted), maxLines: 2, overflow: TextOverflow.ellipsis)),
                ],
              ),
            ],
            const SizedBox(height: 16),
            if (status != 'completed') ...[
              Row(
                children: [
                  if (status == 'pending') ...[
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => repo.acceptBooking(bookingId),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 12)),
                        child: const Text('Accept'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => repo.declineBooking(bookingId),
                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.danger), padding: const EdgeInsets.symmetric(vertical: 12)),
                        child: const Text('Decline'),
                      ),
                    ),
                  ] else if (status == 'accepted') ...[
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _markComplete(context),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.success, padding: const EdgeInsets.symmetric(vertical: 12)),
                        child: const Text('Mark Complete', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ],
              )
            ] else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                    child: const Text('Completed', style: TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                  Text('Payout settled: PKR ${data['earning'] ?? data['budget']}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.success)),
                ],
              )
            ]
          ],
        ),
      ),
    );
  }
}