
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/database/app_database.dart';
import '../../profile/presentation/auth_provider.dart';
import 'workspace_provider.dart';

class WorkspaceSwitcher extends ConsumerWidget {
  const WorkspaceSwitcher({super.key});

  static const String _addWorkspace = 'add_workspace';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final active = session.activeWorkspace;

    if (active == null) {
      return const SizedBox.shrink();
    }

    final workspacesAsync = ref.watch(profileWorkspacesProvider);

    return PopupMenuButton<Object>(
      tooltip: 'Ganti Workspace',
      position: PopupMenuPosition.under,

      onSelected: (value) async {
        // Menu tambah workspace
        if (value == _addWorkspace) {
          context.push(Routes.createWorkspace);
          return;
        }

        // Pilih workspace yang sudah ada
        if (value is Workspace) {
          try {
            await ref
                .read(authStateProvider.notifier)
                .switchWorkspace(value);

            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Berhasil berpindah ke ${value.name}',
                  ),
                ),
              );
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Gagal mengganti workspace: $e',
                  ),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        }
      },

      itemBuilder: (context) {
        return workspacesAsync.when(
          data: (List<Workspace> list) {
            final items = <PopupMenuEntry<Object>>[];

            for (final ws in list) {
              items.add(
                PopupMenuItem<Object>(
                  value: ws,
                  child: Row(
                    children: [
                      Icon(
                        ws.type == 'family'
                            ? Icons.family_restroom
                            : Icons.person_outline,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          ws.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (ws.id == active.id) ...[
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 18,
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }

            if (list.isEmpty) {
              items.add(
                const PopupMenuItem<Object>(
                  enabled: false,
                  child: Text('Belum ada workspace'),
                ),
              );
            }

            items.add(
              const PopupMenuDivider(),
            );

            items.add(
              const PopupMenuItem<Object>(
                value: _addWorkspace,
                child: Row(
                  children: [
                    Icon(Icons.add),
                    SizedBox(width: 10),
                    Text('Tambah Workspace'),
                  ],
                ),
              ),
            );

            return items;
          },

          loading: () => <PopupMenuEntry<Object>>[
            const PopupMenuItem<Object>(
              enabled: false,
              child: Row(
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text('Memuat workspace...'),
                ],
              ),
            ),
          ],

          error: (error, stack) => <PopupMenuEntry<Object>>[
            PopupMenuItem<Object>(
              enabled: false,
              child: Text('Gagal memuat: $error'),
            ),
          ],
        );
      },

      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              active.type == 'family'
                  ? Icons.family_restroom
                  : Icons.person_outline,
              size: 20,
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 130,
              ),
              child: Text(
                active.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
