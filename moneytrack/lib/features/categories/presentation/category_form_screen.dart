
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../profile/presentation/auth_provider.dart';
import '../data/category_repository.dart';
import '../domain/category_colors.dart';
import '../domain/category_icons.dart';
import '../domain/category_kind.dart';
import 'category_provider.dart';

class CategoryFormScreen extends ConsumerStatefulWidget {
  final String? categoryId;
  final String? initialType;

  const CategoryFormScreen({
    super.key,
    this.categoryId,
    this.initialType,
  });

  @override
  ConsumerState<CategoryFormScreen> createState() =>
      _CategoryFormScreenState();
}

class _CategoryFormScreenState
    extends ConsumerState<CategoryFormScreen> {

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();

  String _type = CategoryKind.expense;
  String _icon = 'category';

  int _color =
  CategoryColors.palette.first.toARGB32();

  bool _loading = false;
  bool _initialized = false;

  bool get _isEdit => widget.categoryId != null;

  @override
  void initState() {
    super.initState();

    if (widget.initialType == CategoryKind.income ||
        widget.initialType == CategoryKind.expense) {
      _type = widget.initialType!;
    }

    if (_isEdit) {
      _loadExisting();
    } else {
      _initialized = true;
    }
  }

  // ==========================================================
  // LOAD EXISTING CATEGORY
  // ==========================================================

  Future<void> _loadExisting() async {
    try {
      final category = await ref
          .read(categoryRepositoryProvider)
          .findById(widget.categoryId!);

      if (!mounted) return;

      if (category == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kategori tidak ditemukan'),
          ),
        );

        context.go(Routes.categories);
        return;
      }

      setState(() {
        _nameCtrl.text = category.name;
        _type = category.type;
        _icon = category.icon ?? 'category';
        _color = category.color ??
            CategoryColors.palette.first.toARGB32();

        _initialized = true;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil kategori: $error'),
        ),
      );

      context.go(Routes.categories);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  // ==========================================================
  // PICK ICON
  // ==========================================================

  Future<void> _pickIcon() async {
    final searchController = TextEditingController();

    try {
      final selectedIcon =
      await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,

        builder: (sheetContext) {
          return StatefulBuilder(
            builder: (context, setModalState) {
              final keyword = searchController.text
                  .trim()
                  .toLowerCase();

              final filteredIcons = CategoryIcons.names
                  .where(
                    (name) => name.toLowerCase().contains(keyword),
              )
                  .toList();

              return SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    8,
                    20,
                    MediaQuery.of(context).viewInsets.bottom + 20,
                  ),
                  child: SizedBox(
                    height:
                    MediaQuery.of(context).size.height * 0.68,
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pilih Ikon Kategori',
                          style: Theme.of(context)
                              .textTheme.titleLarge,
                        ),

                        const SizedBox(height: 16),

                        TextField(
                          controller: searchController,
                          autofocus: true,
                          onChanged: (_) {
                            setModalState(() {});
                          },
                          decoration: InputDecoration(
                            hintText: 'Cari nama ikon...',
                            prefixIcon:
                            const Icon(Icons.search),
                            suffixIcon: IconButton(
                              onPressed: () {
                                searchController.clear();
                                setModalState(() {});
                              },
                              icon: const Icon(Icons.close),
                            ),
                            border: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(12),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        Expanded(
                          child: filteredIcons.isEmpty
                              ? const Center(
                            child: Text(
                              'Ikon tidak ditemukan',
                            ),
                          )
                              : GridView.builder(
                            itemCount: filteredIcons.length,
                            gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 0.95,
                            ),
                            itemBuilder: (context, index) {
                              final name =
                              filteredIcons[index];

                              final selected = name == _icon;

                              return InkWell(
                                borderRadius:
                                BorderRadius.circular(12),
                                onTap: () {
                                  Navigator.of(
                                    sheetContext,
                                  ).pop(name);
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? Color(_color)
                                        .withValues(
                                      alpha: 0.15,
                                    )
                                        : Theme.of(context)
                                        .colorScheme
                                        .surfaceContainerHighest,
                                    borderRadius:
                                    BorderRadius.circular(12),
                                    border: selected
                                        ? Border.all(
                                      color: Color(_color),
                                      width: 2,
                                    )
                                        : null,
                                  ),
                                  child: Column(
                                    mainAxisAlignment:
                                    MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        CategoryIcons.fromName(
                                          name,
                                        ),
                                        size: 27,
                                        color: selected
                                            ? Color(_color)
                                            : null,
                                      ),
                                      const SizedBox(height: 6),
                                      Padding(
                                        padding:
                                        const EdgeInsets
                                            .symmetric(
                                          horizontal: 3,
                                        ),
                                        child: Text(
                                          name,
                                          textAlign:
                                          TextAlign.center,
                                          maxLines: 2,
                                          overflow:
                                          TextOverflow.ellipsis,
                                          style:
                                          const TextStyle(
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      );

      if (selectedIcon != null && mounted) {
        setState(() {
          _icon = selectedIcon;
        });
      }
    } finally {
      searchController.dispose();
    }
  }

  // ==========================================================
  // SAVE CATEGORY
  // ==========================================================

  Future<void> _submit() async {
    if (_loading) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      final repository =
      ref.read(categoryRepositoryProvider);

      final cleanName = _nameCtrl.text.trim();

      if (_isEdit) {
        await repository.update(
          id: widget.categoryId!,
          name: cleanName,
          icon: _icon,
          color: _color,
        );
      } else {
        final workspace =
            ref.read(sessionProvider).activeWorkspace;

        if (workspace == null) {
          throw CategoryException(
            'Tidak ada workspace aktif',
          );
        }

        await repository.create(
          workspaceId: workspace.id,
          name: cleanName,
          type: _type,
          icon: _icon,
          color: _color,
        );
      }

      // Refresh daftar kategori.
      ref.invalidate(
        categoriesProvider(_type),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdit
                ? 'Kategori berhasil diperbarui'
                : 'Kategori berhasil ditambahkan',
          ),
        ),
      );

      // Kembali menggunakan GoRouter.go().
      context.go(Routes.categories);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menyimpan kategori: $error',
          ),
        ),
      );

      setState(() {
        _loading = false;
      });
    }
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final selectedColor = Color(_color);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit Kategori' : 'Kategori Baru',
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.go(Routes.categories);
          },
        ),
      ),

      body: !_initialized
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // PREVIEW ICON

              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: selectedColor.withValues(
                      alpha: 0.15,
                    ),
                    borderRadius:
                    BorderRadius.circular(20),
                  ),
                  child: Icon(
                    CategoryIcons.fromName(_icon),
                    size: 40,
                    color: selectedColor,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // CATEGORY NAME

              TextFormField(
                controller: _nameCtrl,
                autofocus: !_isEdit,
                textCapitalization:
                TextCapitalization.words,
                maxLength: 32,
                decoration: const InputDecoration(
                  labelText: 'Nama Kategori',
                  prefixIcon:
                  Icon(Icons.label_outline),
                ),
                validator: (value) {
                  if ((value?.trim() ?? '').isEmpty) {
                    return 'Nama wajib diisi';
                  }
                  return null;
                },
              ),

              // CATEGORY TYPE

              if (!_isEdit) ...[
                const SizedBox(height: 12),

                Text(
                  'Tipe',
                  style: Theme.of(context)
                      .textTheme.labelLarge,
                ),

                const SizedBox(height: 8),

                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment<String>(
                      value: CategoryKind.expense,
                      label: Text('Pengeluaran'),
                      icon: Icon(Icons.arrow_downward),
                    ),
                    ButtonSegment<String>(
                      value: CategoryKind.income,
                      label: Text('Pemasukan'),
                      icon: Icon(Icons.arrow_upward),
                    ),
                  ],
                  selected: {_type},
                  onSelectionChanged: (selection) {
                    setState(() {
                      _type = selection.first;
                    });
                  },
                ),
              ],

              const SizedBox(height: 20),

              // CATEGORY COLOR

              Text(
                'Warna',
                style: Theme.of(context)
                    .textTheme.labelLarge,
              ),

              const SizedBox(height: 8),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                CategoryColors.palette.map((color) {
                  final selected =
                      color.toARGB32() == _color;

                  return InkWell(
                    borderRadius:
                    BorderRadius.circular(20),
                    onTap: () {
                      setState(() {
                        _color = color.toARGB32();
                      });
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: selected
                            ? Border.all(
                          color: Colors.black,
                          width: 2.5,
                        )
                            : null,
                      ),
                      child: selected
                          ? const Icon(
                        Icons.check,
                        size: 20,
                        color: Colors.white,
                      )
                          : null,
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // CATEGORY ICON

              Text(
                'Ikon',
                style: Theme.of(context)
                    .textTheme.labelLarge,
              ),

              const SizedBox(height: 8),

              Card(
                child: ListTile(
                  onTap: _loading ? null : _pickIcon,
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: selectedColor.withValues(
                        alpha: 0.15,
                      ),
                      borderRadius:
                      BorderRadius.circular(10),
                    ),
                    child: Icon(
                      CategoryIcons.fromName(_icon),
                      color: selectedColor,
                    ),
                  ),
                  title: const Text('Pilih Ikon'),
                  subtitle: Text(_icon),
                  trailing:
                  const Icon(Icons.chevron_right),
                ),
              ),

              const SizedBox(height: 28),

              // SAVE BUTTON

              FilledButton(
                onPressed:
                _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child:
                  CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : Text(
                  _isEdit
                      ? 'Simpan'
                      : 'Buat Kategori',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
