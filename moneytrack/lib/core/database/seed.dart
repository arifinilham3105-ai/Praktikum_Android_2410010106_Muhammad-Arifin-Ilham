import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'app_database.dart';

const defaultCategories = <({String name, String type, String icon})>[
  // Expense
  (name: 'Makan & Minum', type: 'expense', icon: 'restaurant'),
  (name: 'Transportasi', type: 'expense', icon: 'directions_car'),
  (name: 'Belanja', type: 'expense', icon: 'shopping_bag'),
  (name: 'Tagihan', type: 'expense', icon: 'receipt_long'),
  (name: 'Hiburan', type: 'expense', icon: 'movie'),
  (name: 'Kesehatan', type: 'expense', icon: 'local_hospital'),
  (name: 'Pendidikan', type: 'expense', icon: 'school'),
  (name: 'Lain-lain', type: 'expense', icon: 'more_horiz'),

  // Income
  (name: 'Gaji', type: 'income', icon: 'payments'),
  (name: 'Bonus', type: 'income', icon: 'redeem'),
  (name: 'Investasi', type: 'income', icon: 'trending_up'),
  (name: 'Hadiah', type: 'income', icon: 'card_giftcard'),
  (name: 'Lain-lain', type: 'income', icon: 'more_horiz'),
];

Future<int> seedDefaultCategories(AppDatabase db, String workspaceId) async {
  const uuid = Uuid();

  for (final cat in defaultCategories) {
    await db
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: uuid.v4(),
            workspaceId: workspaceId,
            name: cat.name,
            type: cat.type,
            icon: Value(cat.icon),
            color: Value(_defaultColorFor(cat.name)),
            isSystem: const Value(true),
          ),
        );
  }

  return defaultCategories.length;
}

int _defaultColorFor(String name) {
  const colors = <int>[
    0xFFEF4444,
    0xFFF97316,
    0xFFF59E0B,
    0xFF22C55E,
    0xFF14B8A6,
    0xFF0EA5E9,
    0xFF3B82F6,
    0xFF8B5CF6,
    0xFFEC4899,
    0xFF64748B,
  ];

  return colors[name.hashCode.abs() % colors.length];
}

Future<bool> hasCategories(AppDatabase db, String workspaceId) async {
  final count =
      await (db.selectOnly(db.categories)
            ..addColumns([db.categories.id.count()])
            ..where(db.categories.workspaceId.equals(workspaceId)))
          .map((row) => row.read(db.categories.id.count()))
          .getSingle();

  return (count ?? 0) > 0;
}

Future<int> ensureCategoriesSeeded(AppDatabase db, String workspaceId) async {
  if (await hasCategories(db, workspaceId)) {
    return 0;
  }

  return seedDefaultCategories(db, workspaceId);
}
