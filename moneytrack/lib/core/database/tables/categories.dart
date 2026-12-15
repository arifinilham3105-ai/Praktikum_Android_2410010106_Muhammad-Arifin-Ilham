
import 'package:drift/drift.dart';
import 'workspaces.dart';

class Categories extends Table {
  TextColumn get id => text()();

  TextColumn get workspaceId =>
      text().references(Workspaces, #id)();

  TextColumn get name => text()();

  TextColumn get type => text()();

  TextColumn get icon => text().nullable()();

  IntColumn get color => integer().nullable()();

  BoolColumn get isSystem =>
      boolean().withDefault(const Constant(false))();

  IntColumn get sortOrder =>
      integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
