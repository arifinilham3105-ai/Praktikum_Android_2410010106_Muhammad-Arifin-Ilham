import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../workspace/data/workspace_repository.dart';
import '../../categories/data/category_repository.dart';

class DbSmokeTestScreen extends ConsumerStatefulWidget {
  const DbSmokeTestScreen({super.key});

  @override
  ConsumerState<DbSmokeTestScreen> createState() => _DbSmokeTestScreenState();
}

class _DbSmokeTestScreenState extends ConsumerState<DbSmokeTestScreen> {
  String _log = 'Tekan tombol untuk mulai test...';
  bool _isRunning = false;

  Future<void> _runTest() async {
    if (_isRunning) return;

    setState(() {
      _isRunning = true;
      _log = 'Sedang menjalankan pengujian...';
    });

    final db = ref.read(appDatabaseProvider);
    final buffer = StringBuffer();

    final profileId = const Uuid().v4();
    String? workspaceId;

    try {
      buffer.writeln('1. Database berhasil dibuka ✓');

      // Membuat profile pengujian.
      await db
          .into(db.appProfiles)
          .insert(
            AppProfilesCompanion.insert(
              id: profileId,
              displayName: 'Test User',
              createdAt: DateTime.now(),
            ),
          );

      buffer.writeln('2. Insert profile berhasil ✓');

      // Membuat workspace melalui repository.
      final workspaceRepository = WorkspaceRepository(db);

      final workspace = await workspaceRepository.createWorkspace(
        name: 'Workspace Test',
        type: 'personal',
        ownerProfileId: profileId,
      );

      workspaceId = workspace.id;

      buffer.writeln('3. Insert workspace berhasil ✓');

      // Mengambil kategori melalui CategoryRepository.
      final categoryRepository = CategoryRepository(db);

      final categories = await categoryRepository.forWorkspace(workspace.id);

      buffer.writeln('4. Jumlah kategori: ${categories.length}');

      if (categories.length == 13) {
        buffer.writeln('5. Seed 13 kategori berhasil ✓');
      } else {
        buffer.writeln(
          '5. GAGAL: kategori seharusnya 13, '
          'tetapi ditemukan ${categories.length}',
        );
      }

      // Menguji query profile dan workspace.
      final profiles = await db.select(db.appProfiles).get();

      final workspaces = await workspaceRepository.forProfile(profileId);

      buffer.writeln(
        '6. Query berhasil: '
        '${profiles.length} profile, '
        '${workspaces.length} workspace',
      );

      // Menguji reactive stream.
      final streamProfiles = await db.select(db.appProfiles).watch().first;

      buffer.writeln(
        '7. Reactive stream berhasil: '
        '${streamProfiles.length} baris',
      );

      if (categories.length == 13) {
        buffer.writeln('\nSEMUA TEST BERHASIL ✓');
      } else {
        buffer.writeln('\nTEST SELESAI, ADA HASIL YANG PERLU DIPERIKSA');
      }
    } catch (e, stackTrace) {
      buffer.writeln('\nERROR: $e');
      buffer.writeln(stackTrace.toString().split('\n').take(4).join('\n'));
    } finally {
      // Hapus hanya data yang dibuat oleh pengujian ini.
      try {
        if (workspaceId != null) {
          await (db.delete(
            db.categories,
          )..where((table) => table.workspaceId.equals(workspaceId!))).go();

          await (db.delete(
            db.workspaceMembers,
          )..where((table) => table.workspaceId.equals(workspaceId!))).go();

          await (db.delete(
            db.workspaces,
          )..where((table) => table.id.equals(workspaceId!))).go();
        }

        await (db.delete(
          db.appProfiles,
        )..where((table) => table.id.equals(profileId))).go();

        buffer.writeln('8. Cleanup data pengujian selesai ✓');
      } catch (e) {
        buffer.writeln('Cleanup gagal: $e');
      }

      if (mounted) {
        setState(() {
          _log = buffer.toString();
          _isRunning = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DB Smoke Test')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Pengujian database, profile, workspace, '
              'dan 13 kategori bawaan.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _isRunning ? null : _runTest,
              icon: const Icon(Icons.play_arrow),
              label: Text(_isRunning ? 'Sedang Menguji...' : 'Jalankan Test'),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _log,
                    style: const TextStyle(
                      color: Color(0xFF22D3EE),
                      fontFamily: 'monospace',
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
