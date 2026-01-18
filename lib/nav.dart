import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:turf_time/screens/become_owner_screen.dart';
import 'package:turf_time/screens/splash_screen.dart';
import 'package:turf_time/screens/auth/login_screen.dart';
import 'package:turf_time/screens/auth/signup_screen.dart';
import 'package:turf_time/screens/user/turf_booking_screen.dart';
import 'package:turf_time/screens/user/turf_detais_screen.dart';
import 'package:turf_time/screens/user/user_home_screen.dart';
import 'package:turf_time/screens/setup_screen.dart';
import 'package:turf_time/screens/admin/admin_dashboard_screen.dart';
import 'package:turf_time/screens/owner/owner_dashboard_screen.dart';
import 'package:turf_time/screens/web_only_screen.dart';
import 'package:turf_time/screens/mobile_redirect_screen.dart';

import 'models/turf_model.dart';



class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        pageBuilder: (context, state) => NoTransitionPage(
          child: const SplashScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.setup,
        name: 'setup',
        pageBuilder: (context, state) => NoTransitionPage(
          child: const SetupScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        pageBuilder: (context, state) => MaterialPage(
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.signup,
        name: 'signup',
        pageBuilder: (context, state) => MaterialPage(
          child: const SignupScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.userHome,
        name: 'userHome',
        pageBuilder: (context, state) => NoTransitionPage(
          child: const UserHomeScreen(),
        ),
      ),
      GoRoute(
        path: '/turf-details',
        builder: (context, state) {
          final turf = state.extra as TurfModel;
          return TurfDetailsScreen(turf: turf);
        },
      ),
      GoRoute(
        path: '/book-turf',
        builder: (context, state) {
          final turf = state.extra as TurfModel;
          return TurfBookingScreen(turf: turf);
        },
      ),
      GoRoute(
        path: AppRoutes.ownerDashboard,
        name: 'ownerDashboard',
        pageBuilder: (context, state) => NoTransitionPage(
          child: const OwnerDashboardScreen(),
        ),
      ),

      GoRoute(
        path: '/become-owner',
        builder: (context, state) => const BecomeOwnerScreen(),
      ),


      GoRoute(
        path: AppRoutes.adminDashboard,
        name: 'adminDashboard',
        pageBuilder: (context, state) => NoTransitionPage(
          child: const AdminDashboardScreen(),
        ),
      ),

      // Platform-specific routes
      GoRoute(
        path: '/web-only',
        name: 'webOnly',
        pageBuilder: (context, state) => NoTransitionPage(
          child: const WebOnlyScreen(),
        ),
      ),
      GoRoute(
        path: '/mobile-redirect',
        name: 'mobileRedirect',
        pageBuilder: (context, state) => NoTransitionPage(
          child: const MobileRedirectScreen(),
        ),
      ),
    ],
  );
}

class AppRoutes {
  static const String splash = '/';
  static const String setup = '/setup';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String userHome = '/user/home';
  static const String ownerDashboard = '/owner/dashboard';
  static const String adminDashboard = '/admin/dashboard';
}
