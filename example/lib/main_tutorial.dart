import 'package:material_ui/material_ui.dart';

import 'tutorial/products_screen.dart';

void main() => runApp(const TutorialApp());

class TutorialApp extends StatelessWidget {
  const TutorialApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pagination tutorial',
      home: const ProductsScreen(),
    );
  }
}
