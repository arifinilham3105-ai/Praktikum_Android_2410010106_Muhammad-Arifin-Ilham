
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// Provider singleton untuk AppDatabase.
///
/// Database akan hidup selama aplikasi aktif.
/// Ketika ProviderScope dihancurkan, database
/// akan ditutup secara otomatis.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();

  ref.onDispose(() {
    database.close();
  });

  return database;
});
