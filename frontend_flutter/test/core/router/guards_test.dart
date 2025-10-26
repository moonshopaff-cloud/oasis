import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/core/router/guards.dart';

void main() {
  group('AuthGuard', () {
    test('redirects anonymous users to login', () {
      expect(
        AuthGuard.redirectIfUnauthenticated(
          isAuthenticated: false,
          currentPath: '/dashboard',
        ),
        '/login',
      );
    });

    test('redirects authenticated users away from auth pages', () {
      expect(
        AuthGuard.redirectIfAuthenticated(
          isAuthenticated: true,
          currentPath: '/login',
        ),
        '/dashboard',
      );
    });
  });

  group('RoleGuard', () {
    test('grants access when role matches', () {
      expect(RoleGuard.hasRole('admin', ['admin', 'owner']), isTrue);
      expect(
        RoleGuard.redirectIfUnauthorized(
          userRole: 'viewer',
          allowedRoles: const ['admin'],
        ),
        '/403',
      );
    });
  });

  group('PlanGuard', () {
    test('redirects when plan is missing', () {
      expect(
        PlanGuard.redirectIfInsufficientPlan(
          userPlan: 'starter',
          allowedPlans: const ['pro'],
        ),
        '/billing/upgrade',
      );
    });
  });

  group('FeatureGuard', () {
    test('denies missing feature access', () {
      expect(
        FeatureGuard.redirectIfFeatureDisabled(
          activeFeatures: const ['clients', 'inventory'],
          requiredFeature: 'accounting',
        ),
        '/features-unavailable',
      );
    });
  });
}
