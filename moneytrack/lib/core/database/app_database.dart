
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/app_profiles.dart';
import 'tables/workspaces.dart';
import 'workspace_members.dart';
import 'tables/accounts.dart';
import 'tables/categories.dart';
import 'tables/tags.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    AppProfiles,
    Workspaces,
    WorkspaceMembers,
    Accounts,
    Categories,
    Tags,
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

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();

      await customStatement(
        'PRAGMA foreign_keys = ON',
      );
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(workspaceMembers);
      }

      if (from < 3) {
        await m.createTable(accounts);
        await m.createTable(tags);
      }

      if (from < 4) {
        await m.addColumn(
          categories,
          categories.sortOrder,
        );

        await m.addColumn(
          categories,
          categories.color,
        );
      }
    },
    beforeOpen: (details) async {
      await customStatement(
        'PRAGMA foreign_keys = ON',
      );
    },
  );
}
