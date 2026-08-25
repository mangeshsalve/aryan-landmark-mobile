import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/application/auth_state.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/customers/data/models/customer.dart';
import '../../features/customers/presentation/create_customer_screen.dart';
import '../../features/customers/presentation/customer_detail_screen.dart';
import '../../features/customers/presentation/customers_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/inquiries/data/models/inquiry.dart';
import '../../features/inquiries/presentation/create_inquiry_screen.dart';
import '../../features/inquiries/presentation/edit_inquiry_screen.dart';
import '../../features/inquiries/presentation/inquiries_screen.dart';
import '../../features/inquiries/presentation/inquiry_detail_screen.dart';
import '../../features/inquiries/presentation/inquiry_matches_screen.dart';
import '../../features/properties/data/models/property.dart';
import '../../features/properties/presentation/create_property_screen.dart';
import '../../features/properties/presentation/edit_property_screen.dart';
import '../../features/properties/presentation/properties_screen.dart';
import '../../features/properties/presentation/property_detail_screen.dart';
import '../../features/public_properties/presentation/public_properties_screen.dart';
import '../../features/shell/presentation/app_shell.dart';
import '../../features/shell/presentation/profile_screen.dart';
import 'route_paths.dart';

/// Centralized, auth-aware routing (CLAUDE.md section 11). Route access is
/// decided in one place — [_redirect] — rather than scattered across
/// individual widgets.
///
/// Authenticated destinations live inside a [StatefulShellRoute] so
/// [AppShell] (branding, navigation, user menu) wraps every one of them and
/// each branch keeps its own navigation stack (CLAUDE.md Phase 3 section 6).
final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _AuthRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: RoutePaths.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) => _redirect(ref, state),
    routes: [
      GoRoute(path: RoutePaths.splash, builder: (context, state) => const SplashScreen()),
      GoRoute(path: RoutePaths.login, builder: (context, state) => const LoginScreen()),
      // Unauthenticated, reachable from the login screen without signing
      // in — see the `_redirect` exemption below.
      GoRoute(path: RoutePaths.publicProperties, builder: (context, state) => const PublicPropertiesScreen()),
      // Pushed on top of the shell rather than a shell branch, so it gets
      // a normal back arrow instead of occupying a nav-bar/rail slot.
      GoRoute(path: RoutePaths.profile, builder: (context, state) => const ProfileScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: RoutePaths.dashboard, builder: (context, state) => const DashboardScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.customers,
                builder: (context, state) => const CustomersScreen(),
                routes: [
                  // Static segment listed before ':id' so it isn't captured
                  // as a customer id.
                  GoRoute(path: 'create', builder: (context, state) => const CreateCustomerScreen()),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => CustomerDetailScreen(
                      customerId: state.pathParameters['id']!,
                      initialCustomer: state.extra as Customer?,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.properties,
                builder: (context, state) => const PropertiesScreen(),
                routes: [
                  // Static segment listed before ':id' so it isn't captured
                  // as a property id.
                  GoRoute(path: 'create', builder: (context, state) => const CreatePropertyScreen()),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => PropertyDetailScreen(
                      propertyId: state.pathParameters['id']!,
                      initialProperty: state.extra as Property?,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) => EditPropertyScreen(propertyId: state.pathParameters['id']!),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.inquiries,
                builder: (context, state) => const InquiriesScreen(),
                routes: [
                  // Static segment listed before ':id' so it isn't captured
                  // as an inquiry id.
                  GoRoute(path: 'create', builder: (context, state) => const CreateInquiryScreen()),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => InquiryDetailScreen(
                      inquiryId: state.pathParameters['id']!,
                      initialInquiry: state.extra as Inquiry?,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) => EditInquiryScreen(inquiryId: state.pathParameters['id']!),
                      ),
                      GoRoute(
                        path: 'matches',
                        builder: (context, state) => InquiryMatchesScreen(inquiryId: state.pathParameters['id']!),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

String? _redirect(Ref ref, GoRouterState state) {
  final authState = ref.read(authControllerProvider);
  final location = state.matchedLocation;

  if (authState.status == AuthStatus.initial) {
    return location == RoutePaths.splash ? null : RoutePaths.splash;
  }

  if (!authState.isAuthenticated) {
    final isPublicRoute = location == RoutePaths.login || location == RoutePaths.publicProperties;
    return isPublicRoute ? null : RoutePaths.login;
  }

  // Authenticated: keep the user out of splash/login.
  if (location == RoutePaths.splash || location == RoutePaths.login) {
    return RoutePaths.dashboard;
  }
  return null;
}

/// Bridges Riverpod's [authControllerProvider] to GoRouter's
/// [Listenable]-based refresh mechanism so navigation re-evaluates
/// `redirect` whenever auth state changes.
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Ref ref) {
    ref.listen<AuthState>(authControllerProvider, (previous, next) => notifyListeners());
  }
}
