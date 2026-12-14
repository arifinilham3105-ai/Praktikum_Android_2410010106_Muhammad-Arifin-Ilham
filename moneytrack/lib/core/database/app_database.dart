
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/app_profiles.dart';
import 'tables/workspaces.dart';
import 'tables/categories.dart';
import 'workspace_members.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    AppProfiles,
    Workspaces,
    Categories,
    WorkspaceMembers,
  ],
)
class AppDatabase extends _$AppDatabase {
  // Database utama untuk aplikasi.
  AppDatabase()
      : super(
    driftDatabase(
      name: 'moneytrack',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    ),
  );

  // Database khusus testing.
  // Menggunakan executor yang diberikan dari luar.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();

      await customStatement(
        'PRAGMA foreign_keys = ON',
      );
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.createTable(workspaceMembers);
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement(
        'PRAGMA foreign_keys = ON',
      );
    },
  );
}
