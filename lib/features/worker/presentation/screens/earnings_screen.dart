import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hunarlink/core/constants/app_colors.dart';
import 'package:hunarlink/features/worker/data/models/worker_model.dart';
import 'package:hunarlink/features/worker/data/repositories/worker_repository.dart';

class EarningsScreen extends ConsumerWidget {
  // Real world use-case mein hum current login worker ki UID auth state se nikalenge.
  // Testing ke liye aap yahan apni test worker UID pass kar sakte hain.
  final String workerUid;

  const EarningsScreen({
    super.key,
    required this.workerUid,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workerRepository = ref.watch(workerRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Earnings'),
        centerTitle: true,
      ),
      body: StreamBuilder<WorkerModel?>(
        stream: workerRepository.watchWorker(workerUid),
        builder: (context, workerSnapshot) {
          if (workerSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (workerSnapshot.hasError) {
            return Center(child: Text('Error: ${workerSnapshot.error}'));
          }

          final worker = workerSnapshot.data;
          final totalEarnings = worker?.totalEarnings ?? 0.0;
          final completedJobs = worker?.completedJobs ?? 0;

          return CustomScrollView(
            slivers: [
              // Top Highlight: Total Balance Header Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  // AppTheme Card structure matching layout consistency
                  child: Card(
                    color: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TOTAL EARNINGS',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Rs. ${totalEarnings.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Divider(color: Colors.white24, height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildQuickStat(
                                  'Completed Jobs', '$completedJobs'),
                              _buildQuickStat('Avg Rating',
                                  '⭐ ${worker?.avgRating.toStringAsFixed(1) ?? '0.0'}'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Dynamic Transaction / Jobs list header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 8.0),
                  child: Text(
                    'Recent Completed History',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ),

              // Fetching and listing real-time completed booking data from Repository
              StreamBuilder<QuerySnapshot>(
                stream: workerRepository.watchJobsByStatus(
                    workerUid, 'completed'),
                builder: (context, jobsSnapshot) {
                  if (jobsSnapshot.connectionState == ConnectionState.waiting) {
                    return const SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    );
                  }

                  final docs = jobsSnapshot.data?.docs ?? [];

                  if (docs.isEmpty) {
                    return const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.account_balance_wallet_outlined,
                                size: 48, color: AppColors.textLight),
                            SizedBox(height: 8),
                            Text(
                              'No completed jobs yet.',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final jobData =
                              docs[index].data() as Map<String, dynamic>;
                          final jobTitle = jobData['title'] ?? 'Service Job';
                          final earningAmount =
                              (jobData['earning'] ?? 0.0).toDouble();

                          // Standardized local timestamp processing
                          String timeString = 'Just now';
                          if (jobData['completedAt'] is Timestamp) {
                            final DateTime date =
                                (jobData['completedAt'] as Timestamp).toDate();
                            timeString =
                                "${date.day}/${date.month}/${date.year}";
                          }

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              leading: CircleAvatar(
                                backgroundColor: AppColors.primarySoft,
                                child: const Icon(
                                  Icons.check_circle_outline,
                                  color: AppColors.primary,
                                ),
                              ),
                              title: Text(
                                jobTitle,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                ),
                              ),
                              subtitle: Text(
                                timeString,
                                style: const TextStyle(
                                    color: AppColors.textMuted, fontSize: 12),
                              ),
                              trailing: Text(
                                '+ Rs. ${earningAmount.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: docs.length,
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuickStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}