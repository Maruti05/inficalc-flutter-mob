import 'package:material_ui/material_ui.dart';

import 'science_screen.dart';

class ChemistryScreen extends StatelessWidget {
  const ChemistryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ScienceScreen(
      title: 'CHEMISTRY',
      headerLabel: 'SELECT FORMULA',
      category: 'CHEMISTRY',
    );
  }
}
