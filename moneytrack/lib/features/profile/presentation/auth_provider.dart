
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/security/secure_storage.dart';
import '../../workspace/data/workspace_repository.dart';
import '../data/profile_repository.dart';
import 'auth_state.dart';

/// Session yang sedang digunakan aplikasi.
class SessionState {
  final AppProfile? activeProfile;
  final Workspace? activeWorkspace;

  const SessionState({
    this.activeProfile,
    this.activeWorkspace,
  });

  SessionState copyWith({
    AppProfile? activeProfile,
    Workspace? activeWorkspace,
    bool clearProfile = false,
    bool clearWorkspace = false,
  }) {
    return SessionState(
      activeProfile:
      clearProfile ? null : (activeProfile ?? this.activeProfile),
      activeWorkspace:
      clearWorkspace ? null : (activeWorkspace ?? this.activeWorkspace),
    );
  }
}

/// Provider untuk session aplikasi.
final sessionProvider =
NotifierProvider<SessionNotifier, SessionState>(
  SessionNotifier.new,
);

class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() {
    return const SessionState();
  }

  void setProfile(AppProfile? profile) {
    state = state.copyWith(
      activeProfile: profile,
      clearProfile: profile == null,
      clearWorkspace: true,
    );
  }

  void setWorkspace(Workspace workspace) {
    state = state.copyWith(
      activeWorkspace: workspace,
    );
  }

  void logout() {
    state = const SessionState();
  }
}

/// Provider autentikasi utama.
final authStateProvider =
AsyncNotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<AuthState> {
  @override
  Future<AuthState> build() async {
    // Perhatikan perubahan session.
    final session = ref.watch(sessionProvider);

    // Jika profil dan workspace sudah aktif.
    if (session.activeProfile != null &&
        session.activeWorkspace != null) {
      return AuthReady(
        session.activeProfile!,
        session.activeWorkspace!,
      );
    }

    // Jika profil sudah aktif tetapi belum memiliki workspace.
    if (session.activeProfile != null) {
      return AuthNeedsWorkspace(
        session.activeProfile!,
      );
    }

    // Periksa profil yang tersimpan.
    final storage = ref.read(secureStorageProvider);
    final profileRepo = ref.read(profileRepositoryProvider);

    final savedId = await storage.readActiveProfileId();

    if (savedId == null) {
      return const AuthNeedsOnboarding();
    }

    final profile = await profileRepo.findById(savedId);

    // Jika profil tidak ditemukan.
    if (profile == null) {
      await storage.clearActiveProfileId();
      return const AuthNeedsOnboarding();
    }

    // Profil ditemukan, tetapi pengguna harus memasukkan PIN.
    return AuthNeedsPin(profile);
  }

  /// Membuka aplikasi setelah PIN berhasil diverifikasi.
  Future<void> unlockWithProfile(AppProfile profile) async {
    final session = ref.read(sessionProvider.notifier);

    session.setProfile(profile);

    // Periksa workspace milik profil.
    final workspaceRepo = ref.read(workspaceRepositoryProvider);

    final workspaces = await workspaceRepo.forProfile(profile.id);

    if (workspaces.isNotEmpty) {
      session.setWorkspace(workspaces.first);
    }
  }

  /// Membuat profil baru dan langsung mengaktifkan session.
  Future<AppProfile> createProfileAndLogin({
    required String displayName,
    required String pin,
  }) async {
    final cleanName = displayName.trim();

    if (cleanName.isEmpty) {
      throw ArgumentError('Nama profil wajib diisi.');
    }

    if (!RegExp(r'^\d{6}$').hasMatch(pin)) {
      throw ArgumentError('PIN harus terdiri dari 6 digit angka.');
    }

    final repo = ref.read(profileRepositoryProvider);

    // Pembuatan profil dan penyimpanan PIN dilakukan repository.
    final profile = await repo.createProfile(
      displayName: cleanName,
      pin: pin,
    );

    // Simpan ID profil aktif.
    await ref
        .read(secureStorageProvider)
        .saveActiveProfileId(profile.id);

    // Aktifkan session.
    ref.read(sessionProvider.notifier).setProfile(profile);

    return profile;
  }

  /// Membuat workspace dan langsung memilihnya.
  Future<Workspace> createWorkspaceAndSelect({
    required String name,
    required String type,
  }) async {
    final profile = ref.read(sessionProvider).activeProfile;

    if (profile == null) {
      throw StateError('Tidak ada profil aktif.');
    }

    final cleanName = name.trim();

    if (cleanName.isEmpty) {
      throw ArgumentError('Nama workspace wajib diisi.');
    }

    final repo = ref.read(workspaceRepositoryProvider);

    final workspace = await repo.createWorkspace(
      name: cleanName,
      type: type,
      ownerProfileId: profile.id,
    );

    ref.read(sessionProvider.notifier).setWorkspace(workspace);

    return workspace;
  }

  /// Berpindah workspace tanpa logout.
  Future<void> switchWorkspace(Workspace workspace) async {
    ref.read(sessionProvider.notifier).setWorkspace(workspace);
  }

  /// Mengunci aplikasi.
  void lock() {
    ref.read(sessionProvider.notifier).logout();
  }

  /// Logout dan menghapus profil aktif dari penyimpanan.
  Future<void> logoutAndForget() async {
    ref.read(sessionProvider.notifier).logout();

    await ref
        .read(secureStorageProvider)
        .clearActiveProfileId();

    ref.invalidateSelf();
  }
}
