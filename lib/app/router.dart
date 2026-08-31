import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/applications/presentation/screens/application_create_screen.dart';
import '../features/applications/presentation/screens/application_details_screen.dart';
import '../features/applications/presentation/screens/applications_list_screen.dart';
import '../features/auth/application/providers/auth_provider.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/countries/presentation/screens/countries_list_screen.dart';
import '../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../features/drivers/presentation/screens/driver_details_screen.dart';
import '../features/drivers/presentation/screens/drivers_list_screen.dart';
import '../features/license_classes/presentation/screens/license_classes_list_screen.dart';
import '../features/licenses/presentation/screens/license_details_screen.dart';
import '../features/licenses/presentation/screens/license_issue_screen.dart';
import '../features/licenses/presentation/screens/licenses_list_screen.dart';
import '../features/people/presentation/screens/people_list_screen.dart';
import '../features/people/presentation/screens/person_details_screen.dart';
import '../features/people/presentation/screens/person_form_screen.dart';
import '../features/users/presentation/screens/change_password_screen.dart';
import '../features/users/presentation/screens/user_details_screen.dart';
import '../features/users/presentation/screens/user_form_screen.dart';
import '../features/users/presentation/screens/users_list_screen.dart';

/// All app routes. Every screen is reachable by name/path per the SOP's
/// execution plan (section 8, step 7). Screens are wrapped in a shared
/// fade-through transition ([_page]) for a consistent, calm navigation feel.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: _AuthRefreshNotifier(ref),
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final isLoggedIn = authState.valueOrNull != null;
      final isLoading = authState.isLoading;
      final goingToSplash = state.matchedLocation == '/splash';
      final goingToLogin = state.matchedLocation == '/login';

      if (isLoading) {
        return goingToSplash ? null : '/splash';
      }
      if (!isLoggedIn) {
        return goingToLogin ? null : '/login';
      }
      // Logged in: never let the user sit on splash/login.
      if (goingToSplash || goingToLogin) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(
          path: '/splash',
          pageBuilder: (c, s) => _page(s, const SplashScreen())),
      GoRoute(
          path: '/login', pageBuilder: (c, s) => _page(s, const LoginScreen())),

      GoRoute(
          path: '/dashboard',
          pageBuilder: (c, s) => _page(s, const DashboardScreen())),

      // People
      GoRoute(
          path: '/people',
          pageBuilder: (c, s) => _page(s, const PeopleListScreen())),
      GoRoute(
          path: '/people/new',
          pageBuilder: (c, s) => _page(s, const PersonFormScreen())),
      GoRoute(
        path: '/people/:id',
        pageBuilder: (c, s) => _page(
            s, PersonDetailsScreen(personId: int.parse(s.pathParameters['id']!))),
      ),
      GoRoute(
        path: '/people/:id/edit',
        pageBuilder: (c, s) => _page(
            s, PersonFormScreen(personId: int.parse(s.pathParameters['id']!))),
      ),

      // Applications
      GoRoute(
          path: '/applications',
          pageBuilder: (c, s) => _page(s, const ApplicationsListScreen())),
      GoRoute(
          path: '/applications/new',
          pageBuilder: (c, s) => _page(s, const ApplicationCreateScreen())),
      GoRoute(
        path: '/applications/:id',
        pageBuilder: (c, s) => _page(
            s,
            ApplicationDetailsScreen(
                applicationId: int.parse(s.pathParameters['id']!))),
      ),

      // Licenses
      GoRoute(
          path: '/licenses',
          pageBuilder: (c, s) => _page(s, const LicensesListScreen())),
      GoRoute(
        path: '/licenses/:id',
        pageBuilder: (c, s) => _page(s,
            LicenseDetailsScreen(licenseId: int.parse(s.pathParameters['id']!))),
      ),
      GoRoute(
        path: '/licenses/issue/:applicationId',
        pageBuilder: (c, s) => _page(
            s,
            LicenseIssueScreen(
                applicationId: int.parse(s.pathParameters['applicationId']!))),
      ),

      // Drivers
      GoRoute(
          path: '/drivers',
          pageBuilder: (c, s) => _page(s, const DriversListScreen())),
      GoRoute(
        path: '/drivers/:id',
        pageBuilder: (c, s) => _page(
            s, DriverDetailsScreen(driverId: int.parse(s.pathParameters['id']!))),
      ),

      // License classes / Countries (simple reference lists)
      GoRoute(
          path: '/license-classes',
          pageBuilder: (c, s) => _page(s, const LicenseClassesListScreen())),
      GoRoute(
          path: '/countries',
          pageBuilder: (c, s) => _page(s, const CountriesListScreen())),

      // Users
      GoRoute(
          path: '/users',
          pageBuilder: (c, s) => _page(s, const UsersListScreen())),
      GoRoute(
          path: '/users/new',
          pageBuilder: (c, s) => _page(s, const UserFormScreen())),
      GoRoute(
        path: '/users/:id',
        pageBuilder: (c, s) =>
            _page(s, UserDetailsScreen(userId: int.parse(s.pathParameters['id']!))),
      ),
      GoRoute(
        path: '/users/:id/edit',
        pageBuilder: (c, s) =>
            _page(s, UserFormScreen(userId: int.parse(s.pathParameters['id']!))),
      ),
      GoRoute(
        path: '/users/:id/change-password',
        pageBuilder: (c, s) => _page(
            s, ChangePasswordScreen(userId: int.parse(s.pathParameters['id']!))),
      ),
    ],
  );
});

/// Shared page transition: a gentle fade with a small upward slide. Direction
/// neutral, so it reads correctly under RTL.
CustomTransitionPage<void> _page(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved =
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
                  begin: const Offset(0, 0.02), end: Offset.zero)
              .animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Bridges Riverpod's authProvider changes into GoRouter's refreshListenable
/// so the redirect logic re-evaluates automatically on login/logout.
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Ref ref) {
    ref.listen(authProvider, (_, __) => notifyListeners());
  }
}
