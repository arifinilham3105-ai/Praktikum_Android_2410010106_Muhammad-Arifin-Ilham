
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/dashboard/presentation/placeholder_screen.dart';
import '../../features/onboarding/presentation/welcome_screen.dart';
import '../../features/onboarding/presentation/create_profile_screen.dart';
import '../../features/onboarding/presentation/pin_setup_screen.dart';
import '../../features/onboarding/presentation/pin_unlock_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/profile/presentation/auth_provider.dart';
import '../../features/profile/presentation/auth_state.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/workspace/presentation/create_workspace_screen.dart';

class Routes {
  Routes._();

  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String createProfile = '/profile/create';
  static const String pinSetup = '/pin-setup';
  static const String pinUnlock = '/pin-unlock';
  static const String createWorkspace = '/workspace/create';

  static const String home = '/home';
  static const String transactions = '/transactions';
  static const String budget = '/budget';
  static const String reports = '/reports';
  static const String profile = '/profile';
}

// Router yang reaktif terhadap perubahan auth state.
final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);

  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refreshNotifier,

    // Redirect berdasarkan status autentikasi.
    redirect: (context, state) {
      final authAsync = ref.read(authStateProvider);
      final location = state.matchedLocation;

      // Sedang loading bootstrap.
      if (authAsync.isLoading) {
        return location == Routes.splash
            ? null
            : Routes.splash;
      }

      // Jika terjadi error.
      if (authAsync.hasError) {
        return location == Routes.splash
            ? null
            : Routes.splash;
      }

      final auth = authAsync.requireValue;

      return switch (auth) {
        AuthLoading() => Routes.splash,

      // Onboarding.
      // PIN Setup sekarang diizinkan.
        AuthNeedsOnboarding() =>
        _allowed(
          location,
          const [
            Routes.welcome,
            Routes.createProfile,
            Routes.pinSetup,
          ],
        )
            ? null
            : Routes.welcome,

      // Pengaturan PIN.
        AuthNeedsPin() =>
        _allowed(
          location,
          const [
            Routes.pinSetup,
            Routes.pinUnlock,
          ],
        )
            ? null
            : Routes.pinUnlock,

      // Pembuatan workspace.
        AuthNeedsWorkspace() =>
        _allowed(
          location,
          const [
            Routes.createWorkspace,
          ],
        )
            ? null
            : Routes.createWorkspace,

      // Pengguna sudah siap masuk aplikasi.
        AuthReady() =>
        _allowed(
          location,
          [
            ..._mainAppRoutes,
            Routes.createWorkspace,
          ],
        )
            ? null
            : Routes.home,
      };
    },

    routes: [
      // =====================================
      // SPLASH SCREEN
      // =====================================
      GoRoute(
        path: Routes.splash,
        builder: (_, __) => const SplashScreen(),
      ),

      // =====================================
      // WELCOME SCREEN
      // =====================================
      GoRoute(
        path: Routes.welcome,
        builder: (_, __) => const WelcomeScreen(),
      ),

      // =====================================
      // CREATE PROFILE
      // =====================================
      GoRoute(
        path: Routes.createProfile,
        builder: (_, __) => const CreateProfileScreen(),
      ),

      // =====================================
      // PIN SETUP
      // =====================================
      GoRoute(
        path: Routes.pinSetup,
        builder: (_, state) {
          return PinSetupScreen(
            displayName:
            state.uri.queryParameters['name'] ?? '',
            pin:
            state.uri.queryParameters['pin'] ?? '',
          );
        },
      ),

      // =====================================
      // PIN UNLOCK
      // =====================================
      GoRoute(
        path: Routes.pinUnlock,
        builder: (_, __) => const PinUnlockScreen(),
      ),

      // =====================================
      // CREATE WORKSPACE
      // =====================================
      GoRoute(
        path: Routes.createWorkspace,
        builder: (_, __) => const CreateWorkspaceScreen(),
      ),

      // =====================================
      // MAIN APP - 5 TAB
      // =====================================
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(
            navigationShell: navigationShell,
          );
        },

        branches: [
          // 1. HOME
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (_, __) {
                  return const PlaceholderScreen(
                    title: 'Home',
                    icon: Icons.home,
                  );
                },
              ),
            ],
          ),

          // 2. TRANSAKSI
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.transactions,
                builder: (_, __) {
                  return const PlaceholderScreen(
                    title: 'Transaksi',
                    icon: Icons.receipt_long,
                  );
                },
              ),
            ],
          ),

          // 3. ANGGARAN
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.budget,
                builder: (_, __) {
                  return const PlaceholderScreen(
                    title: 'Anggaran',
                    icon: Icons.pie_chart,
                  );
                },
              ),
            ],
          ),

          // 4. LAPORAN
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.reports,
                builder: (_, __) {
                  return const PlaceholderScreen(
                    title: 'Laporan',
                    icon: Icons.bar_chart,
                  );
                },
              ),
            ],
          ),

          // 5. PROFIL
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.profile,
                builder: (_, __) {
                  return const ProfileScreen();
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

// =====================================
// DAFTAR HALAMAN UTAMA
// =====================================
const _mainAppRoutes = <String>[
  Routes.home,
  Routes.transactions,
  Routes.budget,
  Routes.reports,
  Routes.profile,
];

// Memeriksa apakah halaman diizinkan.
bool _allowed(
    String location,
    List<String> allowed,
    ) {
  return allowed.contains(location);
}

// =====================================
// RIVERPOD → GOROUTER REFRESH
// =====================================
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen(
      authStateProvider,
          (_, __) {
        notifyListeners();
      },
    );
  }
}

// =====================================
// MAIN APP SHELL
// =====================================
class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,

      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,

        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation:
            index == navigationShell.currentIndex,
          );
        },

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
