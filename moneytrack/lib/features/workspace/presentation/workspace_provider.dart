
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../profile/presentation/auth_provider.dart';
import '../data/workspace_repository.dart';

final profileWorkspacesProvider =
FutureProvider<List<Workspace>>((ref) async {
  final session = ref.watch(sessionProvider);
  final profile = session.activeProfile;

  if (profile == null) {
    return <Workspace>[];
  }

  final repository = ref.read(workspaceRepositoryProvider);

  return await repository.forProfile(profile.id);
});
