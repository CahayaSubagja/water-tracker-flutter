import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:water_tracker/main.dart';
import 'package:water_tracker/models/drink_entry.dart';
import 'package:water_tracker/services/drink_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Storage saves and reads drink data', () async {
    final storage = DrinkStorage();
    final time = DateTime(2026, 12, 9, 8, 30);
    await storage.save([DrinkEntry(amount: 300, time: time)]);
    final drinks = await storage.load();
    expect(drinks.length, 1);
    expect(drinks.first.amount, 300);
    expect(drinks.first.time, time);
    await storage.save([]);
    expect(await storage.load(), isEmpty);
  });

  testWidgets('Navigation, form, CRUD and saved history', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(430, 900);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const WaterTrackerApp());
    await tester.pumpAndSettle();
    expect(find.text('Daily Water Tracker'), findsOneWidget);

    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();
    expect(find.text('Weekly Recap'), findsOneWidget);
    await tester.tap(find.text('Monthly'));
    await tester.pumpAndSettle();
    expect(find.text('Monthly Recap'), findsOneWidget);
    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();

    // Invalid input must not be saved.
    await tester.tap(find.text('Drink'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('amountField')), '0');
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a positive amount'), findsOneWidget);

    // CREATE and READ.
    await tester.enterText(find.byKey(const Key('amountField')), '300');
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.text('300 ml / 2000 ml'), findsOneWidget);
    expect(find.text('300 ml'), findsOneWidget);
    expect((await DrinkStorage().load()).single.amount, 300);

    // UPDATE.
    await tester.tap(find.byTooltip('Edit drink'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextFormField>(find.byKey(const Key('amountField'))).controller!.text, '300');
    await tester.enterText(find.byKey(const Key('amountField')), '500');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('500 ml / 2000 ml'), findsOneWidget);
    expect((await DrinkStorage().load()).single.amount, 500);

    // Rebuild the whole app to check that it loads stored history.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await tester.pumpWidget(const WaterTrackerApp());
    await tester.pumpAndSettle();
    expect(find.text('500 ml'), findsOneWidget);

    // DELETE, including confirmation.
    await tester.tap(find.byTooltip('Delete drink'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('500 ml'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete drink'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('0 ml / 2000 ml'), findsOneWidget);
    expect(find.text('500 ml'), findsNothing);
    expect(await DrinkStorage().load(), isEmpty);
  });
}
