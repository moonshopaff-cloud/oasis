/// Router guards for authentication and authorization
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Guard to check if user is authenticated
class AuthGuard {
  const AuthGuard();

  /// Redirect to login if not authenticated
  static String? redirectIfUnauthenticated({
    required bool isAuthenticated,
    required String currentPath,
    List<String> publicPaths = const [
      '/login',
      '/register',
      '/reset-password',
      '/verify-email',
      '/legal',
      '/legal/terms',
      '/legal/privacy',
    ],
  }) {
    if (!isAuthenticated && !publicPaths.contains(currentPath)) {
      return '/login';
    }
    return null;
  }

  /// Redirect authenticated users away from auth pages
  static String? redirectIfAuthenticated({
    required bool isAuthenticated,
    required String currentPath,
    String defaultRoute = '/dashboard',
  }) {
    const authPages = ['/login', '/register', '/reset-password'];
    if (isAuthenticated && authPages.contains(currentPath)) {
      return defaultRoute;
    }
    return null;
  }
}

/// Guard to check user role
class RoleGuard {
  const RoleGuard();

  static bool hasRole(String? userRole, List<String> allowedRoles) {
    if (userRole == null) return false;
    return allowedRoles.contains(userRole);
  }

  static String? redirectIfUnauthorized({
    required String? userRole,
    required List<String> allowedRoles,
    String forbiddenRoute = '/403',
  }) {
    if (userRole == null || !allowedRoles.contains(userRole)) {
      return forbiddenRoute;
    }
    return null;
  }
}

/// Guard to check plan/subscription
class PlanGuard {
  const PlanGuard();

  static bool hasPlan(String? userPlan, List<String> allowedPlans) {
    if (userPlan == null) return false;
    return allowedPlans.contains(userPlan);
  }

  static String? redirectIfInsufficientPlan({
    required String? userPlan,
    required List<String> allowedPlans,
    String upgradeRoute = '/billing/upgrade',
  }) {
    if (userPlan == null || !allowedPlans.contains(userPlan)) {
      return upgradeRoute;
    }
    return null;
  }
}

/// Guard to check feature access
class FeatureGuard {
  const FeatureGuard();

  static bool hasFeature(List<String> activeFeatures, String requiredFeature) {
    return activeFeatures.contains(requiredFeature);
  }

  static String? redirectIfFeatureDisabled({
    required List<String> activeFeatures,
    required String requiredFeature,
    String deniedRoute = '/features-unavailable',
  }) {
    if (!activeFeatures.contains(requiredFeature)) {
      return deniedRoute;
    }
    return null;
  }
}
