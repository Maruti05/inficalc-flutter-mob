import 'package:material_ui/material_ui.dart';

import 'science_screen.dart';

class MathematicsScreen extends StatelessWidget {
  const MathematicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ScienceScreen(
      title: 'MATHEMATICS',
      headerLabel: 'SELECT EQUATION',
      category: 'MATH',
    );
  }
}
