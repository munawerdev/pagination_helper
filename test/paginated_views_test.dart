import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pagination_helper/pagination_helper.dart';

class _TestScrollController extends ScrollController {
  bool get hasRegisteredListeners => hasListeners;
}

void main() {
  for (final grid in [false, true]) {
    final name = grid ? 'grid' : 'list';
    Widget view({
      required ScrollController controller,
      required VoidCallback onLoadMore,
      bool loading = false,
      int count = 50,
    }) {
      final items = List.generate(count, (index) => index);
      Widget item(BuildContext context, int value, int index) =>
          SizedBox(height: 60, child: Text('Item $value'));
      return MaterialApp(
        home: Scaffold(
          body: grid
              ? PaginatedGridView<int>(
                  items: items,
                  isLoadingMore: loading,
                  crossAxisCount: 2,
                  scrollController: controller,
                  onLoadMore: onLoadMore,
                  itemBuilder: item,
                )
              : PaginatedListView<int>(
                  items: items,
                  isLoadingMore: loading,
                  scrollController: controller,
                  onLoadMore: onLoadMore,
                  itemBuilder: item,
                ),
        ),
      );
    }

    testWidgets(
      '$name retries after loading ends and releases external controller',
      (tester) async {
        final controller = _TestScrollController();
        var calls = 0;
        void load() => calls++;
        await tester.pumpWidget(view(controller: controller, onLoadMore: load));
        controller.jumpTo(controller.position.maxScrollExtent);
        await tester.pump();
        expect(calls, 1);
        await tester.pumpWidget(
          view(controller: controller, onLoadMore: load, loading: true),
        );
        await tester.pumpWidget(view(controller: controller, onLoadMore: load));
        controller.jumpTo(controller.position.maxScrollExtent - 1);
        await tester.pump();
        expect(calls, 2);
        await tester.pumpWidget(const SizedBox.shrink());
        expect(controller.hasRegisteredListeners, isFalse);
        controller.dispose();
      },
    );

    testWidgets('$name replaces external controllers', (tester) async {
      final first = _TestScrollController();
      final second = _TestScrollController();
      await tester.pumpWidget(view(controller: first, onLoadMore: () {}));
      await tester.pumpWidget(view(controller: second, onLoadMore: () {}));
      expect(first.hasRegisteredListeners, isFalse);
      expect(second.hasClients, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(second.hasRegisteredListeners, isFalse);
      first.dispose();
      second.dispose();
    });
  }
}
