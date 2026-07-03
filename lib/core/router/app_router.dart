import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hunarlink/features/auth/presentation/screens/splash_screen.dart';
import 'package:hunarlink/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:hunarlink/features/auth/presentation/screens/login_screen.dart';
import 'package:hunarlink/features/customer/presentation/screens/home_screen.dart';
import 'package:hunarlink/features/worker/presentation/screens/worker_dashboard_screen.dart';
import 'package:hunarlink/features/auth/presentation/screens/signup_screen.dart';
import 'package:hunarlink/features/worker/presentation/screens/worker_profile_setup_screen.dart';
import 'package:hunarlink/features/customer/presentation/screens/book_worker_screen.dart';
import 'package:hunarlink/features/customer/presentation/screens/customer_main_screen.dart';
import 'package:hunarlink/features/worker/presentation/screens/worker_main_screen.dart';
import 'package:hunarlink/features/customer/presentation/screens/search_screen.dart';
import 'package:hunarlink/features/customer/presentation/screens/track_booking_screen.dart';


final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/',        builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/onboard', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/login',   builder: (_, __) => const LoginScreen()),
     // Replace /home and /worker routes:
GoRoute(path: '/home',   builder: (_, __) => const CustomerMainScreen()),
GoRoute(path: '/worker', builder: (_, __) => const WorkerMainScreen()),

      GoRoute(path: '/signup', builder: (_, __) => const SignupScreen()),
      GoRoute(path: '/worker-setup', builder: (_, __) => const WorkerProfileSetupScreen()),
      GoRoute(path: '/book-worker',builder: (context, state) {
    final extra = state.extra as Map<String, dynamic>;
    return BookWorkerScreen(
      workerId: extra['workerId'],
      workerName: extra['workerName'],
      workerSkill: extra['workerSkill'],
      trustScore: extra['trustScore'],
    );
  },
),
GoRoute(
  path: '/search',
  builder: (_, __) => const SearchScreen(),
),
GoRoute(
  path: '/track-booking',
  builder: (context, state) => TrackBookingScreen(
    bookingId: state.extra as String,
  ),
),
    ],
  );
});