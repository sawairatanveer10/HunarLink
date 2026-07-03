import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// IMPORTANT: In imports ko apne project name (e.g., package:your_app_name/...) ke mutabiq rename kar lein agar different hain:
import 'package:hunarlink/core/constants/app_colors.dart';
import 'package:hunarlink/features/worker/data/models/worker_model.dart';
import 'package:hunarlink/features/worker/data/repositories/worker_repository.dart';

class WorkerDashboardScreen extends ConsumerWidget {
  const WorkerDashboardScreen({super.key});

  Color _getTrustColor(int score) {
    if (score >= 80) return AppColors.trustHigh;
    if (score >= 50) return AppColors.trustMid;
    return AppColors.trustLow;
  }

  String _getTrustLabel(int score) {
    if (score >= 80) return 'Excellent';
    if (score >= 50) return 'Good';
    return 'Action Needed';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final workerRepo = ref.watch(workerRepositoryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: StreamBuilder<WorkerModel?>(
        stream: workerRepo.watchWorker(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}', style: const TextStyle(color: AppColors.danger)),
            );
          }

          final worker = snapshot.data;
          if (worker == null) return const _NoProfileView();

          final trustColor = _getTrustColor(worker.trustScore);
          final trustLabel = _getTrustLabel(worker.trustScore);

          return CustomScrollView(
            slivers: [
              // Premium Integrated Header Block
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Assalam-o-Alaikum, 👋',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  worker.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            // Real-time Availability Switcher
                    // Find this and replace
Container(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  decoration: BoxDecoration(
    color: Colors.white.withOpacity(0.15),
    borderRadius: BorderRadius.circular(20),
  ),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8, height: 8,
        decoration: BoxDecoration(
          color: worker.isAvailable ? AppColors.success : AppColors.danger,
          shape: BoxShape.circle,
        ),
      ),
      const SizedBox(width: 6),
      Text(
        worker.isAvailable ? 'Online' : 'Offline', // ← shorter text
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(width: 6),
      Transform.scale(
        scale: 0.7,
        child: Switch(
          value: worker.isAvailable,
          activeColor: Colors.white,
          activeTrackColor: AppColors.primaryLight,
          onChanged: (val) {
            FirebaseFirestore.instance
                .collection('workers')
                .doc(uid)
                .update({'isAvailable': val});
          },
        ),
      ),
    ],
  ),
),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Trust Score & Meta Row
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    )
                                  ]
                                ),
                                child: Row(
                                  children: [
                                    Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        SizedBox(
                                          width: 50,
                                          height: 50,
                                          child: CircularProgressIndicator(
                                            value: worker.trustScore / 100,
                                            backgroundColor: AppColors.border,
                                            color: trustColor,
                                            strokeWidth: 5,
                                          ),
                                        ),
                                        Text(
                                          '${worker.trustScore}',
                                          style: TextStyle(
                                            color: trustColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        )
                                      ],
                                    ),
                                    const SizedBox(width: 16),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'AI Trust Score',
                                          style: TextStyle(
                                            color: AppColors.textDark,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          trustLabel,
                                          style: TextStyle(
                                            color: trustColor,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ),

              // Stat Grid Section
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    _buildStatCard('Completed Jobs', '${worker.completedJobs}', Icons.assignment_turned_in_rounded, AppColors.success),
                    _buildStatCard('Total Earnings', 'Rs. ${worker.totalEarnings.toStringAsFixed(0)}', Icons.account_balance_wallet_rounded, AppColors.primary),
                    _buildStatCard('Rating Metric', '⭐ ${worker.avgRating.toStringAsFixed(1)}', Icons.star_rounded, AppColors.warning),
                    _buildStatCard('Cancel Rate', '${worker.cancelRate.toStringAsFixed(0)}%', Icons.cancel_rounded, AppColors.danger),
                  ],
                ),
              ),

              // Realtime Incoming Pending Requests Queue
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Text(
                    'Incoming Job Requests',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                  ),
                ),
              ),

              StreamBuilder<QuerySnapshot>(
                stream: workerRepo.watchJobsByStatus(uid, 'pending'),
                builder: (context, jobSnapshot) {
                  if (jobSnapshot.connectionState == ConnectionState.waiting) {
                    return const SliverToBoxAdapter(
                      child: Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator(color: AppColors.primary))),
                    );
                  }

                  final docs = jobSnapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: Text(
                            'No new requests. Stay active to receive jobs!',
                            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                          ),
                        ),
                      ),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final doc = docs[index];
                          final data = doc.data() as Map<String, dynamic>;
                          return _IncomingJobCard(bookingId: doc.id, data: data, repo: workerRepo);
                        },
                        childCount: docs.length,
                      ),
                    ),
                  );
                },
              )
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w500)),
                Icon(icon, color: color.withOpacity(0.8), size: 18),
              ],
            ),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          ],
        ),
      ),
    );
  }
}

class _IncomingJobCard extends StatelessWidget {
  final String bookingId;
  final Map<String, dynamic> data;
  final WorkerRepository repo;

  const _IncomingJobCard({required this.bookingId, required this.data, required this.repo});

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
                Text(data['title'] ?? 'Service Request', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                Text('PKR ${data['budget'] ?? 0}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 15)),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                const Icon(Icons.location_on, size: 14, color: AppColors.textLight),
                const SizedBox(width: 6),
                Expanded(child: Text(data['address'] ?? '', style: const TextStyle(color: AppColors.textMuted, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => repo.acceptBooking(bookingId),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary, 
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Accept', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => repo.declineBooking(bookingId),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger, 
                      side: const BorderSide(color: AppColors.danger), 
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Decline', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class _NoProfileView extends StatelessWidget {
  const _NoProfileView();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 36, 
              backgroundColor: AppColors.primarySoft, 
              child: const Icon(Icons.person_off_rounded, size: 36, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            const Text('Profile Setup Incomplete', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 6),
            const Text('Please complete your profile configuration from settings to activate dashboard functions.', style: TextStyle(color: AppColors.textMuted, fontSize: 13), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}