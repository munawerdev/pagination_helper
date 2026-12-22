import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pagination_helper_example/main.dart';

const navy = Color(0xFF151B35);
const lilac = Color(0xFFB9AAFF);
const mint = Color(0xFF80E4D2);

class CoverBackground extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF141C35), Color(0xFF28234F), Color(0xFF403184)],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
    paint.shader = null;
    paint.color = const Color(0x227F71CB);
    paint.style = PaintingStyle.stroke;
    final center = Offset(size.width * .80, size.height * .48);
    for (var i = 0; i < 8; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: 340.0 + i * 105,
          height: 220.0 + i * 68,
        ),
        paint,
      );
    }
    paint.style = PaintingStyle.fill;
    paint.color = const Color(0x337D77AE);
    for (var x = size.width * .54; x < size.width; x += 24) {
      for (var y = 12.0; y < size.height; y += 24) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class Cover extends StatelessWidget {
  const Cover({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(fontFamily: 'Roboto', useMaterial3: true),
    home: Scaffold(
      body: CustomPaint(
        painter: CoverBackground(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 64, vertical: 50),
          child: Row(
            children: [
              const Expanded(
                flex: 11,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.layers_rounded, color: lilac, size: 32),
                        SizedBox(width: 12),
                        Text(
                          'FLUTTER  /  PACKAGE',
                          style: TextStyle(
                            color: lilac,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.5,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 28),
                    Text(
                      'Pagination\nHelper',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 88,
                        height: .98,
                        letterSpacing: -5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 22),
                    Text(
                      'Beautiful infinite scrolling for Flutter lists and grids.',
                      style: TextStyle(
                        color: Color(0xFFDADBF2),
                        fontSize: 25,
                        height: 1.35,
                      ),
                    ),
                    SizedBox(height: 30),
                    Wrap(
                      spacing: 10,
                      children: [
                        CoverChip('List view'),
                        CoverChip('Grid view'),
                        CoverChip('Pagination mixin'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                flex: 10,
                child: SizedBox(
                  height: 500,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        left: 12,
                        top: 18,
                        child: Transform.rotate(
                          angle: -.09,
                          child: DemoSheet(page: '01', alternate: false),
                        ),
                      ),
                      Positioned(
                        right: 6,
                        top: 112,
                        child: Transform.rotate(
                          angle: .045,
                          child: DemoSheet(page: '02', alternate: true),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: mint,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: navy,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Next page loaded',
                                style: TextStyle(
                                  color: navy,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class CoverChip extends StatelessWidget {
  final String label;
  const CoverChip(this.label, {super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
    decoration: BoxDecoration(
      color: const Color(0xFF37335F),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: const Color(0xFF5A548D)),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: Color(0xFFE6E1FF),
        fontSize: 17,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class DemoSheet extends StatelessWidget {
  final String page;
  final bool alternate;
  const DemoSheet({required this.page, required this.alternate, super.key});
  @override
  Widget build(BuildContext context) => Container(
    width: 340,
    padding: const EdgeInsets.all(19),
    decoration: BoxDecoration(
      color: const Color(0xFF302B59),
      borderRadius: BorderRadius.circular(27),
      border: Border.all(color: const Color(0xFF8177BC), width: 1.5),
      boxShadow: const [
        BoxShadow(
          color: Color(0x66080C21),
          blurRadius: 26,
          offset: Offset(0, 14),
        ),
      ],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.layers_rounded, color: lilac, size: 22),
            const SizedBox(width: 9),
            Text(
              'Page $page',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < 2; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: const Color(0xFF403B70),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  width: 53,
                  height: 53,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(11),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: (alternate
                          ? [mint, const Color(0xFF138397)]
                          : [lilac, const Color(0xFF6255D9)]),
                    ),
                  ),
                  child: Icon(
                    i == 0
                        ? Icons.auto_awesome_rounded
                        : Icons.blur_circular_rounded,
                    color: Colors.white,
                    size: 29,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 7,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFB8B0E7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 5,
                        width: 82,
                        decoration: BoxDecoration(
                          color: const Color(0xFF7972AD),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class ProblemBoard extends StatelessWidget {
  const ProblemBoard({super.key});

  @override
  Widget build(BuildContext context) {
    const cards = [
      (
        'Scroll detection',
        'Repeated listener code',
        'PaginatedListView',
        Icons.view_list_rounded,
        Color(0xFF6255D9),
      ),
      (
        'Loading state',
        'Duplicate fetches',
        'PaginationMixin',
        Icons.sync_rounded,
        Color(0xFF087F8C),
      ),
      (
        'Grid layout',
        'Custom paging logic',
        'PaginatedGridView',
        Icons.grid_view_rounded,
        Color(0xFFAB5D36),
      ),
    ];
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Roboto', useMaterial3: true),
      home: Scaffold(
        backgroundColor: const Color(0xFFF3F4FA),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(55, 38, 55, 38),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'HOW IT HELPS',
                style: TextStyle(
                  color: Color(0xFF6255D9),
                  fontSize: 18,
                  letterSpacing: 2.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Less pagination boilerplate',
                style: TextStyle(
                  color: navy,
                  fontSize: 49,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -2,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Connect your data once and let the widgets handle the scroll experience.',
                style: TextStyle(color: Color(0xFF596579), fontSize: 23),
              ),
              const SizedBox(height: 25),
              Expanded(
                child: Row(
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      if (i > 0) const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: const Color(0xFFDDE2EF)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: cards[i].$5.withValues(alpha: .12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  cards[i].$4,
                                  color: cards[i].$5,
                                  size: 27,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                cards[i].$1,
                                style: const TextStyle(
                                  color: navy,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                cards[i].$2,
                                style: const TextStyle(
                                  color: Color(0xFF596579),
                                  fontSize: 19,
                                ),
                              ),
                              const SizedBox(height: 14),
                              const Divider(
                                height: 1,
                                color: Color(0xFFE1E4EF),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    color: cards[i].$5,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 7),
                                  Flexible(
                                    child: Text(
                                      cards[i].$3,
                                      style: TextStyle(
                                        color: cards[i].$5,
                                        fontSize: 21,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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
    tester.view.physicalSize = const Size(1400, 650);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const RepaintBoundary(key: ValueKey('capture'), child: Cover()),
    );
    await tester.pumpAndSettle();
    await capture(tester, 'cover.png');

    tester.view.physicalSize = const Size(1400, 520);
    await tester.pumpWidget(
      const RepaintBoundary(key: ValueKey('capture'), child: ProblemBoard()),
    );
    await tester.pumpAndSettle();
    await capture(tester, 'problem-solution.png');

    tester.view.physicalSize = const Size(1400, 850);
    await tester.pumpWidget(
      const RepaintBoundary(key: ValueKey('capture'), child: ShowcaseApp()),
    );
    await tester.pumpAndSettle();
    await capture(tester, 'overview.png');
    await tester.tap(find.text('Live demo'));
    await tester.pumpAndSettle();
    await capture(tester, 'live-demo.png');
  });
}
