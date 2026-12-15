import 'package:material_ui/material_ui.dart';

/// Palet warna kategori dan konversi warna dari database.
class CategoryColors {
  CategoryColors._();

  static const List<Color> palette = [
    Color(0xFFEF4444),
    Color(0xFFF97316),
    Color(0xFFF59E0B),
    Color(0xFFEAB308),
    Color(0xFF84CC16),
    Color(0xFF22C55E),
    Color(0xFF10B981),
    Color(0xFF14B8A6),
    Color(0xFF06B6D4),
    Color(0xFF0EA5E9),
    Color(0xFF3B82F6),
    Color(0xFF6366F1),
    Color(0xFF8B5CF6),
    Color(0xFFA855F7),
    Color(0xFFD946EF),
    Color(0xFFEC4899),
    Color(0xFF64748B),
    Color(0xFF78716C),
  ];

  static Color fromValue(int? value) {
    return value == null
        ? const Color(0xFF64748B)
        : Color(value);
  }
}