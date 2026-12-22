import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pagination_helper_example/main.dart';

void main() {
  for (final size in [
    const Size(320, 568),
    const Size(390, 844),
    const Size(800, 600),
    const Size(1280, 800),
  ]) {
    testWidgets('showcase navigation at ${size.width} px', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ShowcaseApp());
      await tester.pumpAndSettle();
      expect(find.text('Infinite scroll,\nunder control.'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Live demo'));
      await tester.pumpAndSettle();
      expect(find.text('Live pagination demo'), findsOneWidget);
      final status = tester.widget<Text>(find.textContaining('of 48 loaded'));
      final loaded = int.parse(status.data!.split(' ').first);
      final errorButton = find.text('Test error');
      await tester.tap(
        errorButton.evaluate().isNotEmpty
            ? errorButton
            : find.byTooltip('Test error'),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(
        find.text('Request failed. Retry to continue loading.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('${loaded + 8} of 48 loaded'), findsOneWidget);
      final listButton = find.text('List');
      await tester.tap(
        listButton.evaluate().isNotEmpty ? listButton : find.byTooltip('List'),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Usage'));
      await tester.pumpAndSettle();
      expect(find.text('Integrate in three steps'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
