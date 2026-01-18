import 'package:flutter/foundation.dart' show kIsWeb;

/// Platform detection utilities for multi-platform support
class PlatformUtils {
  /// Returns true if running on web platform
  static bool get isWeb => kIsWeb;

  /// Returns true if running on mobile platform (Android/iOS)
  static bool get isMobile => !kIsWeb;

  /// Returns the appropriate initial route based on platform
  /// Web: Admin/Owner portal
  /// Mobile: User app
  static String getInitialRoute({bool isAuthenticated = false}) {
    if (isWeb) {
      return isAuthenticated ? '/admin/dashboard' : '/login';
    } else {
      return isAuthenticated ? '/user/home' : '/login';
    }
  }

  /// Returns the appropriate home route based on platform and user role
  static String getHomeRoute(String role) {
    if (isWeb) {
      // Web platform: Only admin and owner roles allowed
      switch (role) {
        case 'admin':
          return '/admin/dashboard';
        case 'owner':
          return '/owner/dashboard';
        default:
          return '/web-only'; // Redirect regular users to info screen
      }
    } else {
      // Mobile platform: Primarily for users
      switch (role) {
        case 'user':
          return '/user/home';
        case 'admin':
        case 'owner':
          return '/mobile-redirect'; // Optionally redirect admins to web
        default:
          return '/user/home';
      }
    }
  }
}
