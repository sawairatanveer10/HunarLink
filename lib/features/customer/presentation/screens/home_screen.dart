import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hunarlink/features/auth/data/repositories/auth_repository.dart';
import 'package:hunarlink/core/constants/app_colors.dart';


class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TopBar(ref: ref),
              _SearchBar(),
              _Banner(),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Text(
                  'Our Services',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              _CategoriesGrid(),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Text(
                  'Top Rated Workers',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              _WorkersList(
                workersStream: FirebaseFirestore.instance
                    .collection('workers')
                    .where('isAvailable', isEqualTo: true)
                    .snapshots(),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Top Bar ──
class _TopBar extends StatelessWidget {
  final WidgetRef ref;
  const _TopBar({required this.ref});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(Icons.location_on_rounded,
                      color: AppColors.primary, size: 16),
                  SizedBox(width: 4),
                  Text(
                    'Gujrat, Punjab',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Find a Service 👋',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          Row(
            children: [
              // Notification bell
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(Icons.notifications_outlined,
                    color: AppColors.textDark, size: 20),
              ),
              const SizedBox(width: 10),
              // Profile / Logout
              GestureDetector(
                onTap: () async {
                  await ref.read(authRepositoryProvider).signOut();
                  if (context.mounted) context.go('/login');
                },
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.person_rounded,
                      color: Colors.white, size: 22),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Search Bar ──
class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: GestureDetector(
        onTap: () => context.go('/search'),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: const TextField(
            enabled: false,
            decoration: InputDecoration(
              hintText: 'Search for a service...',
              hintStyle: TextStyle(color: Color(0xFFCBD5E1), fontSize: 15),
              prefixIcon: Icon(Icons.search_rounded, color: AppColors.textLight),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Banner ──
class _Banner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.primary],
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Trusted Workers\nNear You!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Book Now',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.handshake_rounded,
              size: 80,
              color: Colors.white24,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Categories Grid ──
class _CategoriesGrid extends StatelessWidget {
  final List<_Category> categories = const [
    _Category(icon: Icons.plumbing_rounded,
        label: 'Plumber', color: Color(0xFF3B82F6)),
    _Category(icon: Icons.electrical_services_rounded,
        label: 'Electrician', color: AppColors.warning),
    _Category(icon: Icons.carpenter_rounded,
        label: 'Carpenter', color: Color(0xFF8B5CF6)),
    _Category(icon: Icons.format_paint_rounded,
        label: 'Painter', color: Color(0xFFEC4899)),
    _Category(icon: Icons.ac_unit_rounded,
        label: 'AC Repair', color: Color(0xFF06B6D4)),
    _Category(icon: Icons.cleaning_services_rounded,
        label: 'Cleaner', color: AppColors.success),
    _Category(icon: Icons.build_rounded,
        label: 'Mason', color: AppColors.danger),
    _Category(icon: Icons.more_horiz_rounded,
        label: 'More', color: AppColors.textMuted),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: categories.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.85,
        ),
        itemBuilder: (context, index) {
          final cat = categories[index];
          return GestureDetector(
            onTap: () {},
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: cat.color.withAlpha(31),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(cat.icon, color: cat.color, size: 26),
                ),
                const SizedBox(height: 6),
                Text(
                  cat.label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDark,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Category {
  final IconData icon;
  final String label;
  final Color color;
  const _Category(
      {required this.icon, required this.label, required this.color});
}

// ── Workers List ──
class _WorkersList extends StatelessWidget {
  final Stream<QuerySnapshot<Map<String, dynamic>>> workersStream;

  const _WorkersList({required this.workersStream});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: workersStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Text(
              'No workers are available yet.',
              style: TextStyle(color: AppColors.textMuted),
            ),
          );
        }

        final workers = snapshot.data!.docs
            .map((doc) => _parseWorkerFromFirestoreData(doc.id, doc.data()))
            .toList();

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: workers.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final worker = workers[index];
            return _WorkerCard(worker: worker);
          },
        );
      },
    );
  }
}

class _WorkerCard extends StatelessWidget {
  final _Worker worker;
  const _WorkerCard({required this.worker});

  Color get _trustColor {
    if (worker.trust >= 80) return AppColors.success;
    if (worker.trust >= 50) return AppColors.warning;
    return AppColors.danger;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          const BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0x1A2563EB),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.person_rounded,
                color: AppColors.primary, size: 28),
          ),
          const SizedBox(width: 14),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  worker.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  worker.skill,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        color: AppColors.warning, size: 14),
                    const SizedBox(width: 3),
                    Text(
                      '${worker.rating}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${worker.jobs} jobs',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Trust Score + Book Button
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _trustColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(Icons.verified_rounded,
                        color: _trustColor, size: 12),
                    const SizedBox(width: 3),
                    Text(
                      '${worker.trust}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _trustColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // ✅ Fixed Book button navigation
              GestureDetector(
                onTap: () => context.go('/book-worker', extra: {
                  'workerId': worker.id,
                  'workerName': worker.name,
                  'workerSkill': worker.skill,
                  'trustScore': worker.trust,
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Book',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Worker {
  final String id;
  final String name;
  final String skill;
  final double rating;
  final int jobs;
  final int trust;
  const _Worker({
    required this.id,
    required this.name,
    required this.skill,
    required this.rating,
    required this.jobs,
    required this.trust,
  });
}

_Worker _parseWorkerFromFirestoreData(String id, Map<String, dynamic> data) {
  final skills = data['skills'];
  final skillLabel = skills is List
      ? skills.whereType<String>().join(', ')
      : (data['skill'] ?? 'Service Provider').toString();

  return _Worker(
    id: id,
    name: (data['name'] ?? 'Worker').toString(),
    skill: skillLabel.isEmpty ? 'Service Provider' : skillLabel,
    rating: (data['avgRating'] ?? 0.0).toDouble(),
    jobs: (data['totalJobs'] ?? 0).toInt(),
    trust: (data['trustScore'] ?? 0).toInt(),
  );
}