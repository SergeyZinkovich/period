import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:period/app.dart';
import 'package:period/core/database/app_database.dart';
import 'package:period/core/providers/current_date_provider.dart';
import 'package:period/core/providers/database_provider.dart';
import 'package:period/core/providers/shared_preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          currentDateProvider.overrideWith((ref) => CurrentDateNotifier(enableTimer: false)),
        ],
        child: const PeriodApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Period'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
    await db.close();
  });
}
