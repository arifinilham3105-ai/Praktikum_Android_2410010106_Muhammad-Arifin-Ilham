import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/database/seed.dart';

class WorkspaceException implements Exception {
  final String message;

  WorkspaceException(this.message);

  @override
  String toString() => message;
}

class WorkspaceRepository {
  final AppDatabase _db;

  WorkspaceRepository(this._db);

  Future<Workspace> createWorkspace({
    required String name,
    required String type,
    required String ownerProfileId,
  }) async {
    final cleanName = name.trim();

    if (cleanName.isEmpty) {
      throw WorkspaceException('Nama workspace tidak boleh kosong');
    }

    if (cleanName.length > 64) {
      throw WorkspaceException('Nama workspace maksimal 64 karakter');
    }

    if (type != 'personal' && type != 'family') {
      throw WorkspaceException('Tipe workspace tidak valid');
    }

    final id = const Uuid().v4();
    final now = DateTime.now();

    await _db.transaction(() async {
      await _db
          .into(_db.workspaces)
          .insert(
            WorkspacesCompanion.insert(
              id: id,
              name: cleanName,
              type: type,
              ownerProfileId: ownerProfileId,
              createdAt: now,
            ),
          );

      await _db
          .into(_db.workspaceMembers)
          .insert(
            WorkspaceMembersCompanion.insert(
              workspaceId: id,
              profileId: ownerProfileId,
              role: 'owner',
              joinedAt: now,
            ),
          );

      await seedDefaultCategories(_db, id);
    });

    return (_db.select(
      _db.workspaces,
    )..where((table) => table.id.equals(id))).getSingle();
  }

  Future<List<Workspace>> forProfile(String profileId) async {
    final query =
        _db.select(_db.workspaces).join([
            innerJoin(
              _db.workspaceMembers,
              _db.workspaceMembers.workspaceId.equalsExp(_db.workspaces.id),
            ),
          ])
          ..where(
            _db.workspaceMembers.profileId.equals(profileId) &
                _db.workspaceMembers.status.equals('active'),
          )
          ..orderBy([OrderingTerm.asc(_db.workspaces.createdAt)]);

    final rows = await query.get();

    return rows.map((row) => row.readTable(_db.workspaces)).toList();
  }

  Future<String?> roleOf(String workspaceId, String profileId) async {
    final row =
        await (_db.select(_db.workspaceMembers)..where(
              (table) =>
                  table.workspaceId.equals(workspaceId) &
                  table.profileId.equals(profileId),
            ))
            .getSingleOrNull();

    return row?.role;
  }
}

final workspaceRepositoryProvider = Provider<WorkspaceRepository>((ref) {
  return WorkspaceRepository(ref.read(appDatabaseProvider));
});
