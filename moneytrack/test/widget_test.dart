
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';

import 'package:moneytrack/app/app.dart';
import 'package:moneytrack/core/database/app_database.dart';
import 'package:moneytrack/core/database/database_provider.dart';

void main() {
  testWidgets(
    'MoneyTrack app dapat ditampilkan',
        (WidgetTester tester) async {
      // Membuat database sementara untuk testing.
      final testDatabase = AppDatabase.forTesting(
        NativeDatabase.memory(),
      );

      // Menutup database setelah testing selesai.
      addTearDown(() async {
        await testDatabase.close();
      });

      // Menampilkan aplikasi dengan database testing.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(
              testDatabase,
            ),
          ],
          child: const MoneyTrackApp(),
        ),
      );

      // Menjalankan proses build.
      await tester.pump();

      // Memastikan aplikasi berhasil ditampilkan.
      expect(
        find.byType(MoneyTrackApp),
        findsOneWidget,
      );

      // Membersihkan widget.
      await tester.pumpWidget(
        const SizedBox.shrink(),
      );

      await tester.pump();
    },
  );
}
