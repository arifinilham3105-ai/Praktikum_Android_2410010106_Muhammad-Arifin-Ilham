import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/seed.dart';

class CategoryException implements Exception {
  final String message;

  CategoryException(this.message);

  @override
  String toString() => message;
}

class CategoryRepository {
  final AppDatabase _db;

  CategoryRepository(this._db);

  Future<List<Category>> forWorkspace(
    String workspaceId, {
    String? type,
  }) async {
    await ensureCategoriesSeeded(_db, workspaceId);

    final query = _db.select(_db.categories)
      ..where((t) {
        final workspaceFilter = t.workspaceId.equals(workspaceId);

        if (type == null) {
          return workspaceFilter;
        }

        return workspaceFilter & t.type.equals(type);
      })
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.name),
      ]);

    return query.get();
  }

  Future<Category?> findById(String id) {
    return (_db.select(
      _db.categories,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> create({
    required String workspaceId,
    required String name,
    required String type,
    required String icon,
    required int color,
  }) async {
    final cleanName = name.trim();

    if (cleanName.isEmpty) {
      throw CategoryException('Nama kategori wajib diisi');
    }

    await _db
        .into(_db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: const Uuid().v4(),
            workspaceId: workspaceId,
            name: cleanName,
            type: type,
            icon: Value(icon),
            color: Value(color),
            isSystem: const Value(false),
            sortOrder: const Value(0),
          ),
        );
  }

  Future<void> update({
    required String id,
    required String name,
    required String icon,
    required int color,
  }) async {
    final existing = await findById(id);

    if (existing == null) {
      throw CategoryException('Kategori tidak ditemukan');
    }

    if (existing.isSystem) {
      throw CategoryException('Kategori sistem tidak dapat diubah');
    }

    final cleanName = name.trim();

    if (cleanName.isEmpty) {
      throw CategoryException('Nama kategori wajib diisi');
    }

    await (_db.update(_db.categories)..where((t) => t.id.equals(id))).write(
      CategoriesCompanion(
        name: Value(cleanName),
        icon: Value(icon),
        color: Value(color),
      ),
    );
  }

  Future<void> updateSortOrder(List<Category> list) async {
    await _db.batch((batch) {
      for (var i = 0; i < list.length; i++) {
        batch.update(
          _db.categories,
          CategoriesCompanion(sortOrder: Value(i)),
          where: (t) => t.id.equals(list[i].id),
        );
      }
    });
  }
}
