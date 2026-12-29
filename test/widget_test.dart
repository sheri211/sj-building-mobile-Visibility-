import 'dart:io';
import 'dart:ui' show ImageByteFormat, Size;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart' show GlobalKey, RepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:sj_building/main.dart';

void main() {
  testWidgets('renders the Persian SJ Building dashboard', (tester) async {
    await tester.pumpWidget(const SJBuildingApp());
    expect(find.text('SJ BUILDING'), findsOneWidget);
    expect(find.text('مدیریت هوشمند ساختمان'), findsOneWidget);
    expect(find.text('نسخه آزمایشی'), findsOneWidget);
    expect(find.text('خانه'), findsOneWidget);
  });

  testWidgets('advanced catalogue is reachable and clearly marked as roadmap', (tester) async {
    await tester.pumpWidget(const SJBuildingApp());
    await tester.tap(find.text('پیشرفته'));
    await tester.pumpAndSettle();
    expect(find.text('امکانات پیشرفته SJ'), findsOneWidget);
    expect(find.text('مرکز تجهیزات IoT'), findsOneWidget);
    expect(find.text('در نقشه توسعه'), findsWidgets);
  });

  testWidgets('bottom navigation opens finance section', (tester) async {
    await tester.pumpWidget(const SJBuildingApp());
    await tester.tap(find.text('مالی'));
    await tester.pumpAndSettle();
    expect(find.text('دفتر مالی ساختمان'), findsOneWidget);
  });
  testWidgets('main navigation stays free of layout overflow at phone, tablet and desktop widths', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    final evidenceDir = Platform.environment['UI_EVIDENCE_DIR'];
    final repaintKey = GlobalKey();

    for (final size in const [
      Size(320, 720),
      Size(360, 800),
      Size(390, 844),
      Size(768, 1024),
      Size(1440, 900),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        RepaintBoundary(key: repaintKey, child: const SJBuildingApp()),
      );
      await tester.pumpAndSettle();

      expect(find.text('SJ BUILDING'), findsOneWidget, reason: 'AppBar at $size');
      expect(tester.takeException(), isNull, reason: 'Initial screen at $size');

      for (final destination in ['خانه', 'خدمات', 'پیشرفته', 'مالی', 'حساب من']) {
        await tester.tap(find.text(destination).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$destination at $size');
      }

      if (evidenceDir != null && (size.width == 390 || size.width == 1440)) {
        await tester.tap(find.text('خانه').last);
        await tester.pumpAndSettle();
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(repaintKey),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1.0);
          final bytes = await image.toByteData(format: ImageByteFormat.png);
          final file = File('$evidenceDir/sj-building-${size.width.toInt()}.png');
          await file.parent.create(recursive: true);
          await file.writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
    }
  });

}
