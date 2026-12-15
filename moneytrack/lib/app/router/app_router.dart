
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// ============================================================
// DASHBOARD
// ============================================================

import '../../features/dashboard/presentation/placeholder_screen.dart';

// ============================================================
// ONBOARDING
// ============================================================

import '../../features/onboarding/presentation/welcome_screen.dart';
import '../../features/onboarding/presentation/create_profile_screen.dart';
import '../../features/onboarding/presentation/pin_setup_screen.dart';
import '../../features/onboarding/presentation/pin_unlock_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';

// ============================================================
// PROFILE & AUTHENTICATION
// ============================================================

import '../../features/profile/presentation/auth_provider.dart';
import '../../features/profile/presentation/auth_state.dart';
import '../../features/profile/presentation/profile_screen.dart';

// ============================================================
// WORKSPACE
// ============================================================

import '../../features/workspace/presentation/create_workspace_screen.dart';

// ============================================================
// ACCOUNTS
// ============================================================

import '../../features/accounts/presentation/account_form_screen.dart';
import '../../features/accounts/presentation/account_list_screen.dart';

// ============================================================
// CATEGORIES
// ============================================================

import '../../features/categories/presentation/category_form_screen.dart';
import '../../features/categories/presentation/category_list_screen.dart';
import '../../features/categories/presentation/tag_management_screen.dart';

// ============================================================
// ROUTE CONSTANTS
// ============================================================

class Routes {
  Routes._();

  // Authentication
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String createProfile = '/profile/create';
  static const String pinSetup = '/pin-setup';
  static const String pinUnlock = '/pin-unlock';

  // Workspace
  static const String createWorkspace = '/workspace/create';

  // Main application
  static const String home = '/home';
  static const String transactions = '/transactions';
  static const String budget = '/budget';
  static const String reports = '/reports';
  static const String profile = '/profile';

  // Accounts
  static const String accounts = '/accounts';
  static const String accountNew = '/accounts/new';

  // Categories
  static const String categories = '/categories';
  static const String categoryNew = '/categories/new';

  // Tags
  static const String tags = '/tags';
}

// ============================================================
// NAVIGATOR GLOBAL KEYS
// Setiap Navigator harus memiliki GlobalKey berbeda.
// ============================================================

final GlobalKey<NavigatorState> _rootNavigatorKey =
GlobalKey<NavigatorState>(
  debugLabel: 'moneytrack-root',
);

final GlobalKey<NavigatorState> _homeNavigatorKey =
GlobalKey<NavigatorState>(
  debugLabel: 'moneytrack-home',
);

final GlobalKey<NavigatorState> _transactionNavigatorKey =
GlobalKey<NavigatorState>(
  debugLabel: 'moneytrack-transactions',
);

final GlobalKey<NavigatorState> _budgetNavigatorKey =
GlobalKey<NavigatorState>(
  debugLabel: 'moneytrack-budget',
);

final GlobalKey<NavigatorState> _reportNavigatorKey =
GlobalKey<NavigatorState>(
  debugLabel: 'moneytrack-reports',
);

final GlobalKey<NavigatorState> _profileNavigatorKey =
GlobalKey<NavigatorState>(
  debugLabel: 'moneytrack-profile',
);

// ============================================================
// MAIN APPLICATION ROUTES
// ============================================================

const List<String> _mainAppRoutes = [
  Routes.home,
  Routes.transactions,
  Routes.budget,
  Routes.reports,
  Routes.profile,
  Routes.accounts,
  Routes.categories,
  Routes.tags,
];

// ============================================================
// CHECK MAIN APP ROUTE
// Mengizinkan route utama dan route turunannya.
// Contoh: /categories/new
// ============================================================

bool _isMainAppLocation(String location) {
  return _mainAppRoutes.any((route) {
    return location == route ||
        location.startsWith('$route/');
  });
}

// ============================================================
// ONBOARDING LOCATION CHECK
// ============================================================

bool _isOnboardingLocation(String location) {
  return location == Routes.welcome ||
      location == Routes.createProfile ||
      location == Routes.pinSetup;
}

// ============================================================
// PIN LOCATION CHECK
// ============================================================

bool _isPinLocation(String location) {
  return location == Routes.pinSetup ||
      location == Routes.pinUnlock;
}

// ============================================================
// ROUTER REFRESH NOTIFIER
// ============================================================

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen(authStateProvider, (previous, next) {
      notifyListeners();
    });
  }
}

// ============================================================
// ROUTER PROVIDER
// ============================================================

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: Routes.splash,
    refreshListenable: refreshNotifier,
    debugLogDiagnostics: true,

    // ========================================================
    // AUTHENTICATION REDIRECT
    // ========================================================

    redirect: (context, state) {
      final authAsync = ref.read(authStateProvider);
      final location = state.matchedLocation;

      // ------------------------------------------------------
      // AUTH LOADING OR ERROR
      // ------------------------------------------------------

      if (authAsync.isLoading || authAsync.hasError) {
        if (location == Routes.splash) {
          return null;
        }

        return Routes.splash;
      }

      final auth = authAsync.requireValue;

      // ------------------------------------------------------
      // AUTH LOADING
      // ------------------------------------------------------

      if (auth is AuthLoading) {
        if (location == Routes.splash) {
          return null;
        }

        return Routes.splash;
      }

      // ------------------------------------------------------
      // ONBOARDING
      // ------------------------------------------------------

      if (auth is AuthNeedsOnboarding) {
        if (_isOnboardingLocation(location)) {
          return null;
        }

        return Routes.welcome;
      }

      // ------------------------------------------------------
      // PIN AUTHENTICATION
      // ------------------------------------------------------

      if (auth is AuthNeedsPin) {
        if (_isPinLocation(location)) {
          return null;
        }

        return Routes.pinUnlock;
      }

      // ------------------------------------------------------
      // WORKSPACE
      // ------------------------------------------------------

      if (auth is AuthNeedsWorkspace) {
        if (location == Routes.createWorkspace) {
          return null;
        }

        return Routes.createWorkspace;
      }

      // ------------------------------------------------------
      // AUTH READY
      // ------------------------------------------------------

      if (auth is AuthReady) {
        if (_isMainAppLocation(location)) {
          return null;
        }

        return Routes.home;
      }

      // ------------------------------------------------------
      // FALLBACK
      // ------------------------------------------------------

      return Routes.splash;
    },

    // ========================================================
    // ROUTES CONFIGURATION
    // ========================================================

    routes: [

      // ======================================================
      // SPLASH
      // ======================================================

      GoRoute(
        path: Routes.splash,
        builder: (context, state) {
          return const SplashScreen();
        },
      ),

      // ======================================================
      // WELCOME
      // ======================================================

      GoRoute(
        path: Routes.welcome,
        builder: (context, state) {
          return const WelcomeScreen();
        },
      ),

      // ======================================================
      // CREATE PROFILE
      // ======================================================

      GoRoute(
        path: Routes.createProfile,
        builder: (context, state) {
          return const CreateProfileScreen();
        },
      ),

      // ======================================================
      // PIN SETUP
      // ======================================================

      GoRoute(
        path: Routes.pinSetup,
        builder: (context, state) {
          return PinSetupScreen(
            displayName:
            state.uri.queryParameters['name'] ?? '',
            pin:
            state.uri.queryParameters['pin'] ?? '',
          );
        },
      ),

      // ======================================================
      // PIN UNLOCK
      // ======================================================

      GoRoute(
        path: Routes.pinUnlock,
        builder: (context, state) {
          return const PinUnlockScreen();
        },
      ),

      // ======================================================
      // CREATE WORKSPACE
      // ======================================================

      GoRoute(
        path: Routes.createWorkspace,
        builder: (context, state) {
          return const CreateWorkspaceScreen();
        },
      ),

      // ======================================================
      // ACCOUNTS
      // ======================================================

      GoRoute(
        path: Routes.accounts,
        builder: (context, state) {
          return const AccountListScreen();
        },
        routes: [

          // Add account

          GoRoute(
            path: 'new',
            builder: (context, state) {
              return const AccountFormScreen();
            },
          ),

          // Edit account

          GoRoute(
            path: ':id/edit',
            builder: (context, state) {
              return AccountFormScreen(
                accountId: state.pathParameters['id'],
              );
            },
          ),
        ],
      ),

      // ======================================================
      // CATEGORIES
      // ======================================================

      GoRoute(
        path: Routes.categories,
        builder: (context, state) {
          return const CategoryListScreen();
        },
        routes: [

          // Add category

          GoRoute(
            path: 'new',
            builder: (context, state) {
              return CategoryFormScreen(
                initialType:
                state.uri.queryParameters['type'],
              );
            },
          ),

          // Edit category

          GoRoute(
            path: ':id/edit',
            builder: (context, state) {
              return CategoryFormScreen(
                categoryId: state.pathParameters['id'],
              );
            },
          ),
        ],
      ),

      // ======================================================
      // TAG MANAGEMENT
      // ======================================================

      GoRoute(
        path: Routes.tags,
        builder: (context, state) {
          return const TagManagementScreen();
        },
      ),

      // ======================================================
      // MAIN APPLICATION
      // ======================================================

      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(
            navigationShell: navigationShell,
          );
        },

        branches: [

          // --------------------------------------------------
          // 1. HOME
          // --------------------------------------------------

          StatefulShellBranch(
            navigatorKey: _homeNavigatorKey,
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, state) {
                  return const PlaceholderScreen(
                    title: 'Home',
                    icon: Icons.home,
                  );
                },
              ),
            ],
          ),

          // --------------------------------------------------
          // 2. TRANSAKSI
          // --------------------------------------------------

          StatefulShellBranch(
            navigatorKey: _transactionNavigatorKey,
            routes: [
              GoRoute(
                path: Routes.transactions,
                builder: (context, state) {
                  return const PlaceholderScreen(
                    title: 'Transaksi',
                    icon: Icons.receipt_long,
                  );
                },
              ),
            ],
          ),

          // --------------------------------------------------
          // 3. ANGGARAN
          // --------------------------------------------------

          StatefulShellBranch(
            navigatorKey: _budgetNavigatorKey,
            routes: [
              GoRoute(
                path: Routes.budget,
                builder: (context, state) {
                  return const PlaceholderScreen(
                    title: 'Anggaran',
                    icon: Icons.pie_chart,
                  );
                },
              ),
            ],
          ),

          // --------------------------------------------------
          // 4. LAPORAN
          // --------------------------------------------------

          StatefulShellBranch(
            navigatorKey: _reportNavigatorKey,
            routes: [
              GoRoute(
                path: Routes.reports,
                builder: (context, state) {
                  return const PlaceholderScreen(
                    title: 'Laporan',
                    icon: Icons.bar_chart,
                  );
                },
              ),
            ],
          ),

          // --------------------------------------------------
          // 5. PROFIL
          // --------------------------------------------------

          StatefulShellBranch(
            navigatorKey: _profileNavigatorKey,
            routes: [
              GoRoute(
                path: Routes.profile,
                builder: (context, state) {
                  return const ProfileScreen();
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );

  // ========================================================
  // DISPOSE
  // ========================================================

  ref.onDispose(() {
    router.dispose();
    refreshNotifier.dispose();
  });

  return router;
});

// ============================================================
// APP SHELL
// ============================================================

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({
    super.key,
    required this.navigationShell,
  });

  // ==========================================================
  // NAVIGATION HANDLER
  // ==========================================================

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation:
      index == navigationShell.currentIndex,
    );
  }

  // ==========================================================
  // BUILD UI
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,

      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onDestinationSelected,

        destinations: const [

          // HOME

          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),

          // TRANSAKSI

          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transaksi',
          ),

          // ANGGARAN

          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Anggaran',
          ),

          // LAPORAN

          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Laporan',
          ),

          // PROFIL

          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
