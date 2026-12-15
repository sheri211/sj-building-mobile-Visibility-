import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sj_building/main.dart';

void main() {
  testWidgets('renders the Persian SJ Building dashboard', (tester) async {
    await tester.pumpWidget(const SJBuildingApp());
    expect(find.text('SJ BUILDING'), findsOneWidget);
    expect(find.text('مدیریت هوشمند ساختمان'), findsOneWidget);
    expect(find.text('وضعیت زنده سامانه'), findsOneWidget);
    expect(find.text('نسخه آزمایشی'), findsNothing);
    expect(find.text('خانه'), findsOneWidget);
  });

  testWidgets('advanced catalogue is reachable and clearly marked as roadmap', (tester) async {
    await tester.pumpWidget(const SJBuildingApp());
    await tester.tap(find.text('پیشرفته'));
    await tester.pumpAndSettle();
    expect(find.text('امکانات پیشرفته SJ'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('مرکز تجهیزات IoT'), 350, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(find.text('مرکز تجهیزات IoT'), findsOneWidget);
    expect(find.text('در نقشه توسعه'), findsWidgets);
  });

  testWidgets('bottom navigation opens finance section', (tester) async {
    await tester.pumpWidget(const SJBuildingApp());
    await tester.tap(find.text('مالی'));
    await tester.pumpAndSettle();
    expect(find.text('دفتر مالی ساختمان'), findsOneWidget);
  });
}
