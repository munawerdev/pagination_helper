import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pagination_helper/pagination_helper.dart';

void main() => runApp(const ShowcaseApp());

const ink = Color(0xFF172E35);
const muted = Color(0xFF52646A);
const accent = Color(0xFF087F73);
const canvas = Color(0xFFF4F5F1);
const line = Color(0xFFD5DDD7);

class ShowcaseApp extends StatelessWidget {
  const ShowcaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pagination Helper',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: canvas,
        colorScheme: ColorScheme.fromSeed(seedColor: accent),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: ink, height: 1.45),
        ),
      ),
      home: const ShowcaseHome(),
    );
  }
}

class ShowcaseHome extends StatefulWidget {
  const ShowcaseHome({super.key});

  @override
  State<ShowcaseHome> createState() => _ShowcaseHomeState();
}

class _ShowcaseHomeState extends State<ShowcaseHome> {
  int page = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 560;
            return Column(
              children: [
                Container(
                  color: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 16 : 40,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.layers_rounded,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pagination Helper',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: ink,
                              ),
                            ),
                            Text(
                              'Flutter package showcase',
                              style: TextStyle(fontSize: 12, color: muted),
                            ),
                          ],
                        ),
                      ),
                      if (!compact) ...[
                        _navigation(),
                        if (constraints.maxWidth >= 1000) ...[
                          const SizedBox(width: 18),
                          const _VersionBadge(),
                        ],
                      ],
                    ],
                  ),
                ),
                if (compact)
                  Container(
                    color: Colors.white,
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                    child: _navigation(),
                  ),
                const Divider(height: 1, color: line),
                Expanded(
                  child: switch (page) {
                    0 => _Overview(
                      onNavigate: (index) => setState(() => page = index),
                    ),
                    1 => const _LiveDemo(),
                    _ => const _Usage(),
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _navigation() {
    const labels = ['Overview', 'Live demo', 'Usage'];
    const icons = [
      Icons.dashboard_outlined,
      Icons.play_circle_outline,
      Icons.code_rounded,
    ];
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        for (var i = 0; i < labels.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Semantics(
              selected: page == i,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => page = i),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: MediaQuery.sizeOf(context).width < 400 ? 6 : 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: page == i
                        ? const Color(0xFFE1EFEA)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (MediaQuery.sizeOf(context).width >= 650) ...[
                        Icon(
                          icons[i],
                          size: 18,
                          color: page == i ? accent : muted,
                        ),
                        const SizedBox(width: 7),
                      ],
                      Text(
                        labels[i],
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: page == i ? accent : muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _VersionBadge extends StatelessWidget {
  const _VersionBadge();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: canvas,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(20),
    ),
    child: const Text(
      'v2.1.1',
      style: TextStyle(color: muted, fontWeight: FontWeight.w700, fontSize: 12),
    ),
  );
}

class _Overview extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const _Overview({required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 560;
        final padding = constraints.maxWidth >= 1100 ? 48.0 : 20.0;
        return SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1300),
              child: Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        color: ink,
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(
                          constraints.maxWidth >= 850 ? 36 : 24,
                        ),
                        child: wide
                            ? Row(
                                children: [
                                  Expanded(
                                    flex: 6,
                                    child: _HeroCopy(onNavigate: onNavigate),
                                  ),
                                  const SizedBox(width: 16),
                                  const Expanded(flex: 4, child: _HeroArt()),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _HeroCopy(onNavigate: onNavigate),
                                  const SizedBox(height: 22),
                                  const SizedBox(
                                    height: 235,
                                    child: _HeroArt(),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 34),
                    const _Eyebrow('THE PROBLEM'),
                    const SizedBox(height: 8),
                    const Text(
                      'Pagination shouldn’t be repetitive.',
                      style: TextStyle(
                        color: ink,
                        fontSize: 30,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Build a smooth scrolling experience without rewriting the same plumbing.',
                      style: TextStyle(color: muted, fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    LayoutBuilder(
                      builder: (context, box) {
                        final horizontal = box.maxWidth >= 760;
                        final cards = [
                          const _ProblemCard(
                            icon: Icons.swap_vert_rounded,
                            color: Color(0xFF087F73),
                            title: 'Repeated scroll logic',
                            description: 'Detect the end of a list or grid with a configurable load-more threshold.',
                          ),
                          const _ProblemCard(
                            icon: Icons.sync_rounded,
                            color: Color(0xFF087F8C),
                            title: 'Overlapping requests',
                            description: 'Use loading state to avoid duplicate fetches and show progress while data arrives.',
                          ),
                          const _ProblemCard(
                            icon: Icons.account_tree_outlined,
                            color: Color(0xFFB56B25),
                            title: 'Different state tools',
                            description: 'Connect offset or page-based fetching to your own state management with callbacks.',
                          ),
                        ];
                        if (horizontal) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (var i = 0; i < cards.length; i++) ...[
                                if (i > 0) const SizedBox(width: 14),
                                Expanded(child: cards[i]),
                              ],
                            ],
                          );
                        }
                        return Column(
                          children: [
                            for (final card in cards)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: card,
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE1EFEA),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.touch_app_outlined,
                            color: accent,
                            size: 30,
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Text(
                              'See the package in action',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: ink,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => onNavigate(1),
                            child: const Text('Open demo →'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Eyebrow extends StatelessWidget {
  final String text;
  const _Eyebrow(this.text);
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: accent,
      fontSize: 12,
      letterSpacing: 1.8,
      fontWeight: FontWeight.w800,
    ),
  );
}

class _HeroCopy extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const _HeroCopy({required this.onNavigate});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFF29464A),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.layers_rounded, color: Color(0xFF9CD9C8), size: 15),
            SizedBox(width: 7),
            Flexible(
              child: Text(
                'FLUTTER PAGINATION',
                style: TextStyle(
                  color: Color(0xFFBCE8DB),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Text(
        'Paginated lists\nand grids.',
        style: TextStyle(
          color: Colors.white,
          fontSize: MediaQuery.sizeOf(context).width < 850 ? 36 : 52,
          fontWeight: FontWeight.w800,
          height: 1.05,
          letterSpacing: -2,
        ),
      ),
      const SizedBox(height: 16),
      const Text(
        'Load the next page as people scroll. Connect your data with a state-agnostic mixin.',
        style: TextStyle(color: Color(0xFFD6E3DE), fontSize: 17, height: 1.5),
      ),
      const SizedBox(height: 24),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB6E5D7),
              foregroundColor: const Color(0xFF172E35),
              padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 15),
            ),
            onPressed: () => onNavigate(1),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Explore live demo'),
          ),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFF68837C)),
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
            ),
            onPressed: () => onNavigate(2),
            icon: const Icon(Icons.code_rounded),
            label: const Text('View usage'),
          ),
        ],
      ),
    ],
  );
}

class _HeroArt extends StatelessWidget {
  const _HeroArt();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 350,
          height: 250,
          child: CustomPaint(
            painter: _OrbitPainter(),
            child: Stack(
              children: [
                Positioned(
                  left: 62,
                  top: 14,
                  child: Transform.rotate(
                    angle: -.09,
                    child: _FeedSheet(page: '01', edition: 0),
                  ),
                ),
                Positioned(
                  left: 100,
                  top: 63,
                  child: Transform.rotate(
                    angle: .05,
                    child: _FeedSheet(page: '02', edition: 3),
                  ),
                ),
                Positioned(
                  right: 3,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFB7F0E6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_rounded,
                          color: Color(0xFF145C59),
                          size: 15,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Page appended',
                          style: TextStyle(
                            color: Color(0xFF145C59),
                            fontSize: 11,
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
      ),
    );
  }
}

class _FeedSheet extends StatelessWidget {
  final String page;
  final int edition;
  const _FeedSheet({required this.page, required this.edition});

  @override
  Widget build(BuildContext context) => Container(
    width: 220,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFF254248),
      border: Border.all(color: const Color(0xFF64847A)),
      borderRadius: BorderRadius.circular(19),
      boxShadow: const [
        BoxShadow(
          color: Color(0x660A0B23),
          blurRadius: 20,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.layers_rounded,
              size: 16,
              color: Color(0xFFB6E5D7),
            ),
            const SizedBox(width: 7),
            Text(
              'Page $page',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < 2; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: const Color(0xFF315156),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: CustomPaint(painter: _ArtworkPainter(edition + i)),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 5,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFFB5D0C6),
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          height: 4,
                          width: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFF72958B),
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class _OrbitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x446F69A9)
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 4; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: size.center(Offset.zero),
          width: size.width * (.55 + i * .2),
          height: size.height * (.45 + i * .22),
        ),
        paint,
      );
    }
    final dot = Paint()..color = const Color(0xFF9F91FF);
    canvas.drawCircle(Offset(size.width * .1, size.height * .3), 3, dot);
    canvas.drawCircle(Offset(size.width * .92, size.height * .55), 4, dot);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ProblemCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String description;
  const _ProblemCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: color, size: 25),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          style: const TextStyle(
            color: ink,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          description,
          style: const TextStyle(color: muted, fontSize: 14, height: 1.5),
        ),
      ],
    ),
  );
}

class _Asset {
  final String name;
  final String category;
  const _Asset(this.name, this.category);
}

const _designs = [
  _Asset('Aurora', 'Gradient'),
  _Asset('Orbit', 'Icon set'),
  _Asset('Terra', 'Palette'),
  _Asset('Prism', 'Illustration'),
  _Asset('Nimbus', 'Gradient'),
  _Asset('Bloom', 'Icon set'),
  _Asset('Glacier', 'Palette'),
  _Asset('Solstice', 'Illustration'),
];

_Asset _assetAt(int index) {
  final base = _designs[index % _designs.length];
  final edition = index ~/ _designs.length;
  return _Asset(
    edition == 0 ? base.name : '${base.name} 0${edition + 1}',
    base.category,
  );
}

class _PageData {
  final List<_Asset> items;
  final int total;
  const _PageData(this.items, this.total);
}

class _LiveDemo extends StatefulWidget {
  const _LiveDemo();
  @override
  State<_LiveDemo> createState() => _LiveDemoState();
}

class _LiveDemoState extends State<_LiveDemo> with PaginationMixin {
  static const total = 48;
  _PageData data = _PageData(List.generate(8, _assetAt), total);
  bool loading = false;
  bool grid = true;
  String? error;

  Future<void> _load({bool fail = false}) async {
    await loadMoreData<_PageData>(
      fetchData: (offset, limit) async {
        await Future<void>.delayed(const Duration(milliseconds: 850));
        if (fail) throw StateError('Simulated request failure');
        final count = (total - offset).clamp(0, limit);
        return _PageData(
          List.generate(count, (i) => _assetAt(offset + i)),
          total,
        );
      },
      mergeData: (current, incoming) =>
          _PageData([...current.items, ...incoming.items], incoming.total),
      getCurrentCount: (page) => page.items.length,
      getTotalCount: (page) => page.total,
      updateState: (isLoading, updated, message) {
        if (!mounted) return;
        setState(() {
          loading = isLoading;
          if (updated != null) data = updated;
          error = message;
        });
      },
      currentData: data,
      isCurrentlyLoading: loading,
      limit: 8,
    );
  }

  Future<void> _reset() async {
    if (loading) return;
    setState(() {
      data = _PageData(List.generate(8, _assetAt), total);
      error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final finished = data.items.length >= total;
    return LayoutBuilder(
      builder: (context, box) {
        final compact = box.maxWidth < 650;
        final horizontal = box.maxWidth > 1100 ? 48.0 : 20.0;
        final columns = box.maxWidth >= 1100
            ? 5
            : box.maxWidth >= 850
            ? 4
            : box.maxWidth >= 560
            ? 3
            : 2;
        Widget item(BuildContext context, _Asset asset, int index) =>
            _AssetCard(asset: asset, index: index, list: !grid);
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1300),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (box.maxHeight < 450)
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontal,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Live pagination demo',
                            style: TextStyle(
                              color: ink,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: grid ? 'List' : 'Grid',
                          onPressed: () => setState(() => grid = !grid),
                          icon: Icon(
                            grid
                                ? Icons.view_list_rounded
                                : Icons.grid_view_rounded,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Reset',
                          onPressed: loading ? null : _reset,
                          icon: const Icon(Icons.refresh_rounded),
                        ),
                        IconButton(
                          tooltip: 'Test error',
                          onPressed: loading || finished
                              ? null
                              : () => _load(fail: true),
                          icon: const Icon(Icons.warning_amber_rounded),
                        ),
                      ],
                    ),
                  )
                else
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontal,
                      20,
                      horizontal,
                      12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Live pagination demo',
                          style: TextStyle(
                            color: ink,
                            fontSize: compact ? 27 : 34,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Scroll to load the next page.',
                          style: TextStyle(color: muted),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            SegmentedButton<bool>(
                              segments: const [
                                ButtonSegment(
                                  value: true,
                                  icon: Icon(Icons.grid_view_rounded, size: 18),
                                  label: Text('Grid'),
                                ),
                                ButtonSegment(
                                  value: false,
                                  icon: Icon(Icons.view_list_rounded, size: 18),
                                  label: Text('List'),
                                ),
                              ],
                              selected: {grid},
                              onSelectionChanged: (value) =>
                                  setState(() => grid = value.first),
                            ),
                            if (compact) ...[
                              IconButton.outlined(
                                tooltip: 'Reset',
                                onPressed: loading ? null : _reset,
                                icon: const Icon(Icons.refresh_rounded),
                              ),
                              IconButton.outlined(
                                tooltip: 'Test error',
                                onPressed: loading || finished
                                    ? null
                                    : () => _load(fail: true),
                                icon: const Icon(Icons.warning_amber_rounded),
                              ),
                            ] else ...[
                              OutlinedButton.icon(
                                onPressed: loading ? null : _reset,
                                icon: const Icon(
                                  Icons.refresh_rounded,
                                  size: 18,
                                ),
                                label: const Text('Reset'),
                              ),
                              OutlinedButton.icon(
                                onPressed: loading || finished
                                    ? null
                                    : () => _load(fail: true),
                                icon: const Icon(
                                  Icons.warning_amber_rounded,
                                  size: 18,
                                ),
                                label: const Text('Test error'),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: grid
                      ? PaginatedGridView<_Asset>(
                          key: const ValueKey('grid'),
                          items: data.items,
                          isLoadingMore: loading,
                          hasMore: !finished && error == null,
                          crossAxisCount: columns,
                          childAspectRatio: 1.12,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          padding: EdgeInsets.symmetric(
                            horizontal: horizontal,
                            vertical: 8,
                          ),
                          onLoadMore: () {
                            if (!finished && error == null) _load();
                          },
                          onRefresh: _reset,
                          itemBuilder: item,
                        )
                      : PaginatedListView<_Asset>(
                          key: const ValueKey('list'),
                          items: data.items,
                          isLoadingMore: loading,
                          hasMore: !finished && error == null,
                          padding: EdgeInsets.symmetric(
                            horizontal: horizontal,
                            vertical: 8,
                          ),
                          onLoadMore: () {
                            if (!finished && error == null) _load();
                          },
                          onRefresh: _reset,
                          itemBuilder: item,
                        ),
                ),
                Container(
                  padding: EdgeInsets.fromLTRB(horizontal, 10, horizontal, 12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: line)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${data.items.length} of $total loaded',
                              style: const TextStyle(
                                color: ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (error != null)
                            FilledButton(
                              onPressed: loading ? null : () => _load(),
                              child: const Text('Retry'),
                            )
                          else if (finished)
                            const Text(
                              'All loaded',
                              style: TextStyle(
                                color: Color(0xFF087F8C),
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          else
                            FilledButton(
                              onPressed: loading ? null : () => _load(),
                              child: Text(loading ? 'Loading…' : 'Load more'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: data.items.length / total,
                          minHeight: 5,
                          backgroundColor: const Color(0xFFE1EFEA),
                          color: accent,
                        ),
                      ),
                      if (error != null)
                        const Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: Text(
                            'Request failed. Retry to continue loading.',
                            style: TextStyle(
                              color: Color(0xFFAA3B34),
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AssetCard extends StatelessWidget {
  final _Asset asset;
  final int index;
  final bool list;
  const _AssetCard({
    required this.asset,
    required this.index,
    required this.list,
  });

  Widget artwork({double? size}) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: SizedBox(
      width: size ?? double.infinity,
      height: size ?? double.infinity,
      child: CustomPaint(painter: _ArtworkPainter(index % 8)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          asset.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: ink,
            fontWeight: FontWeight.w800,
            fontSize: 17,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${asset.category} · #${(index + 1).toString().padLeft(2, '0')}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: muted, fontSize: 12),
        ),
      ],
    );
    return Container(
      margin: list ? const EdgeInsets.only(bottom: 10) : EdgeInsets.zero,
      padding: EdgeInsets.all(list ? 12 : 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(20),
      ),
      child: list
          ? Row(
              children: [
                artwork(size: 58),
                const SizedBox(width: 14),
                Expanded(child: details),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: artwork()),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: details,
                ),
              ],
            ),
    );
  }
}

/// Original, resolution-independent artwork for the sample asset library.
class _ArtworkPainter extends CustomPainter {
  final int design;
  const _ArtworkPainter(this.design);

  static const palettes = [
    [
      Color(0xFF282157),
      Color(0xFF6556C9),
      Color(0xFFC1A6FF),
      Color(0xFF80E2D9),
    ],
    [
      Color(0xFF103C52),
      Color(0xFF117F91),
      Color(0xFF7EE4CF),
      Color(0xFFFFD690),
    ],
    [
      Color(0xFF67394A),
      Color(0xFFBF7152),
      Color(0xFFF2B780),
      Color(0xFFFFDDA0),
    ],
    [
      Color(0xFF48255E),
      Color(0xFFA64D91),
      Color(0xFFFF9FBA),
      Color(0xFFB6ACFF),
    ],
    [
      Color(0xFF233A75),
      Color(0xFF537BCB),
      Color(0xFFA9D7FF),
      Color(0xFFE6F2FF),
    ],
    [
      Color(0xFF53264B),
      Color(0xFFAF507B),
      Color(0xFFFFACCA),
      Color(0xFFFFD994),
    ],
    [
      Color(0xFF173C61),
      Color(0xFF25849D),
      Color(0xFF88DCEC),
      Color(0xFFD3F8FF),
    ],
    [
      Color(0xFF562A36),
      Color(0xFFB16B36),
      Color(0xFFFFBC65),
      Color(0xFFFFE4A4),
    ],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final colors = palettes[design % palettes.length];
    final paint = Paint()..color = colors[0];
    canvas.drawRect(const Rect.fromLTWH(0, 0, 100, 100), paint);
    void shape(Path path, Color a, Color b) {
      paint
        ..shader = null
        ..style = PaintingStyle.fill
        ..color = a;
      canvas.drawPath(path, paint);
    }

    void circle(Offset center, double radius, Color a, Color b) {
      paint
        ..shader = null
        ..style = PaintingStyle.fill
        ..color = a;
      canvas.drawCircle(center, radius, paint);
    }

    Path polygon(List<Offset> points) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      return path..close();
    }

    switch (design % 8) {
      case 0:
        for (var i = 0; i < 4; i++) {
          final y = 23.0 + i * 15;
          final wave = Path()
            ..moveTo(-10, y + 20)
            ..cubicTo(20, y - 21, 51, y + 32, 110, y - 15)
            ..lineTo(110, y - 4)
            ..cubicTo(51, y + 43, 20, y - 10, -10, y + 31)
            ..close();
          shape(wave, i.isEven ? colors[2] : colors[3], colors[1]);
        }
      case 1:
        circle(const Offset(51, 49), 23, colors[3], colors[1]);
        canvas.save();
        canvas.translate(50, 50);
        canvas.rotate(-.42);
        for (var i = 0; i < 3; i++) {
          paint
            ..shader = null
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..color = colors[2].withValues(alpha: .9 - i * .18);
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: 66.0 + i * 10,
              height: 23.0 + i * 9,
            ),
            paint,
          );
        }
        canvas.restore();
        paint
          ..style = PaintingStyle.fill
          ..shader = null;
        circle(const Offset(82, 27), 5, colors[3], colors[1]);
      case 2:
        for (var i = 0; i < 3; i++) {
          final y = 40.0 + i * 18;
          final hill = Path()
            ..moveTo(-5, 105)
            ..lineTo(-5, y + 12)
            ..cubicTo(20, y - 22, 36, y + 23, 58, y - 4)
            ..quadraticBezierTo(76, y - 25, 105, y + 4)
            ..lineTo(105, 105)
            ..close();
          shape(hill, i == 0 ? colors[3] : colors[2], colors[0]);
        }
      case 3:
        shape(
          polygon(const [Offset(50, 9), Offset(86, 73), Offset(18, 73)]),
          colors[2],
          colors[1],
        );
        shape(
          polygon(const [Offset(50, 9), Offset(51, 61), Offset(18, 73)]),
          colors[3],
          colors[1],
        );
        shape(
          polygon(const [Offset(51, 61), Offset(86, 73), Offset(18, 73)]),
          colors[1],
          colors[0],
        );
        for (var i = 0; i < 4; i++) {
          paint
            ..shader = null
            ..color = colors[2].withValues(alpha: .7 - i * .12);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(36.0 + i * 3, 80.0 + i * 4, 29.0 - i * 6, 2),
              const Radius.circular(2),
            ),
            paint,
          );
        }
      case 4:
        final cloud = Path()
          ..moveTo(22, 67)
          ..cubicTo(4, 62, 13, 43, 29, 44)
          ..cubicTo(29, 21, 58, 16, 68, 39)
          ..cubicTo(88, 32, 97, 62, 79, 68)
          ..close();
        shape(cloud, colors[3], colors[1]);
        for (var i = 0; i < 3; i++) {
          paint
            ..shader = null
            ..color = colors[2].withValues(alpha: .6);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(31.0 + i * 13, 76, 8, 3),
              const Radius.circular(3),
            ),
            paint,
          );
        }
      case 5:
        canvas.save();
        canvas.translate(50, 50);
        for (var i = 0; i < 7; i++) {
          canvas.save();
          canvas.rotate(i * 6.283185 / 7);
          final petal = Path()
            ..moveTo(0, 2)
            ..cubicTo(-21, -8, -13, -38, 0, -39)
            ..cubicTo(15, -34, 17, -12, 0, 2)
            ..close();
          shape(petal, colors[2], colors[1]);
          canvas.restore();
        }
        canvas.restore();
        circle(const Offset(50, 50), 9, colors[3], colors[1]);
      case 6:
        shape(
          polygon(const [
            Offset(12, 76),
            Offset(40, 21),
            Offset(55, 52),
            Offset(70, 13),
            Offset(91, 76),
          ]),
          colors[2],
          colors[1],
        );
        shape(
          polygon(const [Offset(40, 21), Offset(55, 52), Offset(43, 75)]),
          colors[3],
          colors[1],
        );
        shape(
          polygon(const [Offset(70, 13), Offset(91, 76), Offset(67, 62)]),
          colors[3],
          colors[1],
        );
        shape(
          polygon(const [Offset(12, 76), Offset(43, 62), Offset(91, 76)]),
          colors[1],
          colors[0],
        );
      case 7:
        circle(const Offset(50, 43), 23, colors[3], colors[2]);
        for (var i = 0; i < 5; i++) {
          final y = 61.0 + i * 7;
          final horizon = Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(50, y - 10, 100, y)
            ..lineTo(100, 105)
            ..lineTo(0, 105)
            ..close();
          shape(horizon, colors[1], colors[0]);
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ArtworkPainter oldDelegate) =>
      oldDelegate.design != design;
}

class _Usage extends StatelessWidget {
  const _Usage();

  static const install = '''dependencies:
  pagination_helper: ^2.1.1''';
  static const widgetCode = '''PaginatedListView<Product>(
  items: products,
  isLoadingMore: isLoadingMore,
  onLoadMore: loadMore,
  onRefresh: refresh,
  itemBuilder: (context, product, index) {
    return ProductCard(product: product);
  },
)''';
  static const mixinCode = '''await loadMoreData<ProductPage>(
  fetchData: (offset, limit) =>
      api.getProducts(offset: offset, limit: limit),
  mergeData: (current, incoming) => current.copyWith(
    items: [...current.items, ...incoming.items],
    total: incoming.total,
  ),
  getCurrentCount: (page) => page.items.length,
  getTotalCount: (page) => page.total,
  updateState: (loading, data, error) {
    // Update your state with loading, data and error.
  },
  currentData: page,
  isCurrentlyLoading: isLoadingMore,
);''';

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Eyebrow('GETTING STARTED'),
            const SizedBox(height: 8),
            const Text(
              'Integrate in three steps',
              style: TextStyle(
                color: ink,
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Install the package, connect a view, then manage your pages with the mixin.',
              style: TextStyle(color: muted, fontSize: 16),
            ),
            const SizedBox(height: 22),
            const _CodeCard(
              number: '01',
              title: 'Add the dependency',
              description:
                  'Add this to your pubspec.yaml and run flutter pub get.',
              code: install,
            ),
            const _CodeCard(
              number: '02',
              title: 'Render a paginated view',
              description: 'Import pagination_helper.dart and bind your current items and callbacks. The grid view follows the same pattern.',
              code: widgetCode,
            ),
            const _CodeCard(
              number: '03',
              title: 'Connect your data',
              description: 'Use PaginationMixin in your state holder. Load the first page separately if the total is unknown.',
              code: mixinCode,
            ),
          ],
        ),
      ),
    ),
  );
}

class _CodeCard extends StatelessWidget {
  final String number;
  final String title;
  final String description;
  final String code;
  const _CodeCard({
    required this.number,
    required this.title,
    required this.description,
    required this.code,
  });

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFE1EFEA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                number,
                style: const TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(description, style: const TextStyle(color: muted)),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: ink,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFB6E5D7),
                ),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: code));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Code copied')),
                    );
                  }
                },
                icon: const Icon(Icons.copy_rounded, size: 16),
                label: const Text('Copy'),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SelectableText(
                  code,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    height: 1.55,
                    color: Color(0xFFE0DFFF),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
