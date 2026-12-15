
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../profile/presentation/auth_provider.dart';
import '../data/category_repository.dart';
import '../data/tag_repository.dart';

final categoryRepositoryProvider =
Provider<CategoryRepository>((ref) {
  return CategoryRepository(
    ref.watch(appDatabaseProvider),
  );
});

final categoriesProvider =
FutureProvider.family<List<Category>, String>(
      (ref, type) async {
    final workspace =
        ref.watch(sessionProvider).activeWorkspace;

    if (workspace == null) {
      return [];
    }

    final repository =
    ref.watch(categoryRepositoryProvider);

    return repository.forWorkspace(
      workspace.id,
      type: type,
    );
  },
);

final tagsProvider =
StreamProvider.autoDispose<List<Tag>>((ref) {
  final workspace =
  ref.watch(
    sessionProvider.select(
          (state) => state.activeWorkspace,
    ),
  );

  if (workspace == null) {
    return Stream.value([]);
  }

  return ref
      .watch(tagRepositoryProvider)
      .watchByWorkspace(workspace.id);
});
