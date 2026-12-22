import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pagination_helper_example/main.dart';

/// A flat, print-inspired masthead designed for a narrow README column.
class MastheadPainter extends CustomPainter {
  static const paper = Color(0xFFF4F5F1);
  static const ink = Color(0xFF172E35);
  static const teal = Color(0xFF087F73);
  static const rule = Color(0xFFC8D1CC);

  void label(Canvas canvas, String text, Offset at, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at);
  }

  void sheet(Canvas canvas, Offset origin, String page, bool active) {
    final frame = RRect.fromRectAndRadius(
      Rect.fromLTWH(origin.dx, origin.dy, 292, 198),
      const Radius.circular(10),
    );
    final paint = Paint()
      ..color = active ? Colors.white : const Color(0xFFE4EAE5);
    canvas.drawRRect(frame, paint);
    paint
      ..color = rule
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(frame, paint);
    paint.style = PaintingStyle.fill;
    label(
      canvas,
      page,
      origin + const Offset(18, 12),
      const TextStyle(
        fontFamily: 'Roboto',
        fontSize: 30,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
    );
    for (var i = 0; i < 2; i++) {
      final y = origin.dy + 55 + i * 64;
      paint.color = active ? teal : const Color(0xFF95AAA2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(origin.dx + 18, y, 46, 46),
          const Radius.circular(5),
        ),
        paint,
      );
      paint.color = active ? const Color(0xFF66857E) : const Color(0xFFB0BDB7);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(origin.dx + 79, y + 6, 160.0 - i * 24, 7),
          const Radius.circular(3),
        ),
        paint,
      );
      paint.color = rule;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(origin.dx + 79, y + 22, 94, 5),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 1200, size.height / 400);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 1200, 400),
      Paint()..color = paper,
    );
    final line = Paint()
      ..color = rule
      ..strokeWidth = 2;
    canvas.drawLine(const Offset(724, 46), const Offset(724, 354), line);
    canvas.drawRect(const Rect.fromLTWH(48, 59, 42, 5), Paint()..color = teal);
    label(
      canvas,
      'FLUTTER PACKAGE',
      const Offset(48, 81),
      const TextStyle(
        fontFamily: 'Roboto',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: 2.2,
        color: teal,
      ),
    );
    label(
      canvas,
      'Pagination Helper',
      const Offset(44, 119),
      const TextStyle(
        fontFamily: 'Roboto',
        fontSize: 82,
        fontWeight: FontWeight.w700,
        letterSpacing: -2.5,
        color: ink,
      ),
    );
    label(
      canvas,
      'Infinite scrolling for lists and grids.',
      const Offset(48, 225),
      const TextStyle(
        fontFamily: 'Roboto',
        fontSize: 34,
        fontWeight: FontWeight.w400,
        color: ink,
      ),
    );
    sheet(canvas, const Offset(770, 38), '01', false);
    sheet(canvas, const Offset(853, 155), '02', true);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Future<void> capture(WidgetTester tester, String filename) async {
  await tester.pump();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('capture')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('../assets/docs/$filename')
        .writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  testWidgets('render documentation images', (tester) async {
    const sdk = String.fromEnvironment('FLUTTER_SDK');
    final fonts = '$sdk/bin/cache/artifacts/material_fonts';
    for (final entry in {
      'Roboto': ['Roboto-Regular.ttf', 'Roboto-Bold.ttf', 'Roboto-Black.ttf'],
      'MaterialIcons': ['MaterialIcons-Regular.otf'],
    }.entries) {
      final loader = FontLoader(entry.key);
      for (final file in entry.value) {
        loader.addFont(
          Future.value(
            ByteData.sublistView(File('$fonts/$file').readAsBytesSync()),
          ),
        );
      }
      await loader.load();
    }
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 400);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('capture'),
        child: CustomPaint(painter: MastheadPainter()),
      ),
    );
    await tester.pumpAndSettle();
    await capture(tester, 'cover.png');

    tester.view.physicalSize = const Size(430, 820);
    await tester.pumpWidget(
      const RepaintBoundary(key: ValueKey('capture'), child: ShowcaseApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Live demo'));
    await tester.pumpAndSettle();
    await capture(tester, 'live-demo.png');
    await tester.tap(find.text('List'));
    await tester.pumpAndSettle();
    await capture(tester, 'list-demo.png');
  });
}
