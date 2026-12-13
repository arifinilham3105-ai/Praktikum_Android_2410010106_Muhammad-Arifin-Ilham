
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

// Import tabel
import 'tables/app_profiles.dart';
import 'tables/workspaces.dart';
import 'tables/categories.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    AppProfiles,
    Workspaces,
    Categories,
  ],
)
class AppDatabase extends _$AppDatabase {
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

  // Constructor untuk testing
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();

      await customStatement(
        'PRAGMA foreign_keys = ON',
      );
    },
    onUpgrade: (m, from, to) async {
      // Migrasi database
    },
    beforeOpen: (details) async {
      await customStatement(
        'PRAGMA foreign_keys = ON',
      );
    },
  );
}
