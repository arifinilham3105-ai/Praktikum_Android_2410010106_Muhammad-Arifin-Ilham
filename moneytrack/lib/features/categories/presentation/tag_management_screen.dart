import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/presentation/empty_state.dart';
import '../../profile/presentation/auth_provider.dart';
import '../data/tag_repository.dart';
import 'category_provider.dart';

class TagManagementScreen extends ConsumerWidget {
  const TagManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tagsAsync = ref.watch(tagsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Tag')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTagDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: tagsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (tags) {
          if (tags.isEmpty) {
            return const EmptyState(
              icon: Icons.label_outline,
              title: 'Belum ada tag',
              subtitle:
                  'Tag membantu mengelompokkan transaksi '
                  'lintas kategori.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            itemCount: tags.length,
            itemBuilder: (_, index) {
              return _TagTile(tag: tags[index]);
            },
          );
        },
      ),
    );
  }

  Future<void> _showTagDialog(
    BuildContext context,
    WidgetRef ref, {
    Tag? existing,
  }) async {
    final controller = TextEditingController(text: existing?.name ?? '');

    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(existing == null ? 'Tag Baru' : 'Edit Tag'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 32,
          decoration: const InputDecoration(labelText: 'Nama tag'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final value = controller.text.trim();

              if (value.isEmpty) return;

              Navigator.pop(context, value);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (result == null) return;

    try {
      final repository = ref.read(tagRepositoryProvider);

      if (existing == null) {
        final workspace = ref.read(sessionProvider).activeWorkspace;

        if (workspace == null) {
          throw Exception('Tidak ada workspace aktif');
        }

        await repository.create(workspaceId: workspace.id, name: result);
      } else {
        await repository.update(id: existing.id, name: result);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}

class _TagTile extends ConsumerWidget {
  final Tag tag;

  const _TagTile({required this.tag});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.label_outline),
        title: Text(tag.name),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                const TagManagementScreen()._showTagDialog(
                  context,
                  ref,
                  existing: tag,
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                try {
                  await ref.read(tagRepositoryProvider).delete(tag.id);
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text('Error: $e')));
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
