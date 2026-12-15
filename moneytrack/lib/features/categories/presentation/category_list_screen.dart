
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/database/app_database.dart';
import '../../../shared/presentation/empty_state.dart';
import '../domain/category_colors.dart';
import '../domain/category_icons.dart';
import '../domain/category_kind.dart';
import 'category_provider.dart';

class CategoryListScreen extends ConsumerStatefulWidget {
  const CategoryListScreen({super.key});

  @override
  ConsumerState<CategoryListScreen> createState() =>
      _CategoryListScreenState();
}

class _CategoryListScreenState
    extends ConsumerState<CategoryListScreen>
    with SingleTickerProviderStateMixin {

  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  void _openNewCategory() {
    final type = _tab.index == 0
        ? CategoryKind.expense
        : CategoryKind.income;

    // Gunakan go(), bukan push().
    context.go(
      '${Routes.categories}/new?type=$type',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kategori'),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'Pengeluaran'),
            Tab(text: 'Pemasukan'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Kelola Tag',
            icon: const Icon(Icons.label_outline),
            onPressed: () {
              context.go(Routes.tags);
            },
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNewCategory,
        icon: const Icon(Icons.add),
        label: const Text('Kategori Baru'),
      ),

      body: TabBarView(
        controller: _tab,
        children: const [
          _CategoryTab(type: CategoryKind.expense),
          _CategoryTab(type: CategoryKind.income),
        ],
      ),
    );
  }
}

// ============================================================
// CATEGORY TAB
// ============================================================

class _CategoryTab extends ConsumerWidget {
  final String type;

  const _CategoryTab({
    required this.type,
  });

  Future<void> _saveReorder(
      BuildContext context,
      WidgetRef ref,
      List<Category> currentList,
      int oldIndex,
      int newIndex,
      ) async {
    final reordered = List<Category>.of(currentList);

    final movedItem = reordered.removeAt(oldIndex);
    reordered.insert(newIndex, movedItem);

    try {
      await ref
          .read(categoryRepositoryProvider)
          .updateSortOrder(reordered);

      ref.invalidate(categoriesProvider(type));
    } catch (error) {
      ref.invalidate(categoriesProvider(type));

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menyimpan urutan kategori: $error',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(
      categoriesProvider(type),
    );

    return categoriesAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),

      error: (error, stackTrace) => Center(
        child: Text(
          'Terjadi kesalahan: $error',
        ),
      ),

      data: (categories) {
        if (categories.isEmpty) {
          return const EmptyState(
            icon: Icons.category_outlined,
            title: 'Belum ada kategori',
            subtitle:
            'Tambahkan kategori untuk mulai mengelola transaksi.',
          );
        }

        return ReorderableListView.builder(
          padding: const EdgeInsets.fromLTRB(
            20,
            20,
            20,
            100,
          ),

          itemCount: categories.length,
          buildDefaultDragHandles: false,

          onReorderItem: (oldIndex, newIndex) {
            _saveReorder(
              context,
              ref,
              categories,
              oldIndex,
              newIndex,
            );
          },

          itemBuilder: (context, index) {
            final category = categories[index];

            return _CategoryTile(
              key: ValueKey('category-${category.id}'),
              category: category,
              index: index,
            );
          },
        );
      },
    );
  }
}

// ============================================================
// CATEGORY TILE
// ============================================================

class _CategoryTile extends StatelessWidget {
  final Category category;
  final int index;

  const _CategoryTile({
    super.key,
    required this.category,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final color = CategoryColors.fromValue(
      category.color,
    );

    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        onTap: category.isSystem
            ? null
            : () {
          // Edit kategori menggunakan go().
          context.go(
            '${Routes.categories}/${category.id}/edit',
          );
        },

        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            CategoryIcons.fromName(category.icon),
            color: color,
            size: 20,
          ),
        ),

        title: Text(category.name),

        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (category.isSystem)
              Chip(
                label: const Text(
                  'Sistem',
                  style: TextStyle(fontSize: 11),
                ),
                backgroundColor:
                theme.colorScheme.surfaceContainerHighest,
                padding: EdgeInsets.zero,
              ),

            ReorderableDragStartListener(
              index: index,
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.drag_handle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
