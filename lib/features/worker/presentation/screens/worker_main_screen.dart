import 'package:flutter/material.dart';
import 'package:hunarlink/core/constants/app_colors.dart';
import 'package:hunarlink/features/worker/presentation/screens/worker_dashboard_screen.dart';
import 'package:hunarlink/features/worker/presentation/screens/job_management_screen.dart';
import 'package:hunarlink/features/worker/presentation/screens/earnings_screen.dart';
import 'package:hunarlink/features/worker/presentation/screens/worker_profile_screen.dart';
import 'package:hunarlink/features/customer/presentation/screens/home_screen.dart';
import 'package:hunarlink/features/customer/presentation/screens/my_bookings_screen.dart';
import 'package:hunarlink/features/customer/presentation/screens/customer_profile_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WorkerMainScreen extends StatefulWidget {
  const WorkerMainScreen({super.key});

  @override
  State<WorkerMainScreen> createState() => _WorkerMainScreenState();
}

class _WorkerMainScreenState extends State<WorkerMainScreen> {
  int _currentIndex = 0;
  bool _isCustomerMode = false;

  // Worker tabs — 4 real screens
  final List<_TabConfig> _workerTabs = const [
    _TabConfig(icon: Icons.dashboard_rounded, label: 'Dashboard'),
    _TabConfig(icon: Icons.work_rounded, label: 'Jobs'),
    _TabConfig(icon: Icons.payments_rounded, label: 'Earnings'),
    _TabConfig(icon: Icons.person_rounded, label: 'Profile'),
  ];

  // Customer tabs — 3 real screens
  final List<_TabConfig> _customerTabs = const [
    _TabConfig(icon: Icons.home_rounded, label: 'Home'),
    _TabConfig(icon: Icons.calendar_month_rounded, label: 'Bookings'),
    _TabConfig(icon: Icons.person_rounded, label: 'Profile'),
  ];

  // Real-time active authenticated worker user ID get karne ke liye helper property
  String get _currentUid => FirebaseAuth.instance.currentUser?.uid ?? '';

  // Dynamic evaluation: This injects the active worker's uid into the EarningsScreen
  List<Widget> get _workerScreens => [
        const WorkerDashboardScreen(),
        const JobManagementScreen(),
        EarningsScreen(workerUid: _currentUid), // FIXED: Now passes required workerUid argument
        const WorkerProfileScreen(),
      ];

  List<Widget> get _customerScreens => const [
        HomeScreen(),
        MyBookingsScreen(),
        CustomerProfileScreen(),
      ];

  void _switchMode() {
    setState(() {
      _isCustomerMode = !_isCustomerMode;
      _currentIndex = 0;
    });
  }

 @override
Widget build(BuildContext context) {
  final screens = _isCustomerMode ? _customerScreens : _workerScreens;
  final tabs = _isCustomerMode ? _customerTabs : _workerTabs;
  final activeColor = AppColors.primary;

  return PopScope(
    canPop: false,
    onPopInvoked: (didPop) {
      if (_currentIndex != 0) {
        setState(() => _currentIndex = 0);
      }
    },
    child: Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                ...List.generate(tabs.length, (i) {
                  final active = _currentIndex == i;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _currentIndex = i),
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: active
                                  ? activeColor.withOpacity(0.12)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              tabs[i].icon,
                              size: 22,
                              color: active
                                  ? activeColor
                                  : AppColors.textLight,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tabs[i].label,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: active
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: active
                                  ? activeColor
                                  : AppColors.textLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                // Divider
                Container(
                  width: 1,
                  height: 40,
                  color: AppColors.border,
                ),

                // Mode switcher tab
                Expanded(
                  child: GestureDetector(
                    onTap: _switchMode,
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: _isCustomerMode
                                ? AppColors.charcoal.withOpacity(0.12)
                                : AppColors.primary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            _isCustomerMode
                                ? Icons.construction_rounded
                                : Icons.person_search_rounded,
                            size: 22,
                            color: _isCustomerMode
                                ? AppColors.charcoal
                                : AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _isCustomerMode ? 'Worker' : 'Hire',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: _isCustomerMode
                                ? AppColors.charcoal
                                : AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
}

class _TabConfig {
  final IconData icon;
  final String label;
  const _TabConfig({required this.icon, required this.label});
}