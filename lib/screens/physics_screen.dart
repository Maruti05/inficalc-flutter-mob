import 'package:material_ui/material_ui.dart';

import 'science_screen.dart';

class PhysicsScreen extends StatelessWidget {
  const PhysicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ScienceScreen(
      title: 'PHYSICS',
      headerLabel: 'SELECT FORMULA',
      category: 'PHYSICS',
    );
  }
}
