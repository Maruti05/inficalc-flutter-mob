import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/glass/glass_runtime.dart';
import '../providers/science_provider.dart';
import '../services/update_service.dart';
import '../widgets/common/app_background.dart';
import '../widgets/common/app_bottom_navigation_bar.dart';
import '../widgets/common/app_scaffold.dart';
import '../widgets/update_dialog.dart';
import 'calculator_home.dart';
import 'mathematics_screen.dart';
import 'physics_screen.dart';
import 'chemistry_screen.dart';
import 'unit_converter_screen.dart';

class MainEntryScreen extends StatefulWidget {
  const MainEntryScreen({super.key});

  @override
  State<MainEntryScreen> createState() => _MainEntryScreenState();
}

class _MainEntryScreenState extends State<MainEntryScreen> {
  static const List<AppNavItem> _navItems = [
    AppNavItem(
      icon: Icons.calculate_outlined,
      selectedIcon: Icons.calculate,
      label: 'Calc',
    ),
    AppNavItem(
      icon: Icons.functions,
      selectedIcon: Icons.functions,
      label: 'Math',
    ),
    AppNavItem(
      icon: Icons.electric_bolt_outlined,
      selectedIcon: Icons.electric_bolt,
      label: 'Physics',
    ),
    AppNavItem(
      icon: Icons.biotech_outlined,
      selectedIcon: Icons.biotech,
      label: 'Chem',
    ),
    AppNavItem(
      icon: Icons.swap_horiz_outlined,
      selectedIcon: Icons.swap_horiz,
      label: 'Units',
    ),
  ];

  int _selectedIndex = 0;
  late final PageController _pageController;
  final UpdateService _updateService = UpdateService();

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);

    // Check for Android in-app updates after the first frame renders.
    if (_updateService.isSupported) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkForUpdate());
    }
  }

  Future<void> _checkForUpdate() async {
    final updateInfo = await _updateService.checkForUpdate();
    if (updateInfo != null && mounted) {
      UpdateDialog.show(context, _updateService);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;

    // Reset science provider when switching to Math, Physics, or Chemistry tabs
    final science = context.read<ScienceProvider>();
    switch (index) {
      case 1:
        science.resetForCategory('MATH');
      case 2:
        science.resetForCategory('PHYSICS');
      case 3:
        science.resetForCategory('CHEMISTRY');
    }

    if (context.isReduceMotionEnabled) {
      _pageController.jumpToPage(index);
    } else {
      _pageController.animateToPage(
        index,
        duration: context.glassRuntime.design.motion.tabSwitch,
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = const [
      CalculatorHome(),
      MathematicsScreen(),
      PhysicsScreen(),
      ChemistryScreen(),
      UnitConverterScreen(),
    ];
    final theme = Theme.of(context);
    final design = context.glassRuntime.design;

    // One ambient background, one GlassScaffold hoisted backdrop group and one
    // lightweight floating GlassTabBar. Pages opt out of their own backdrop
    // via the scope, avoiding nested backgrounds on every tab.
    return GlassScaffold(
      background: const AppBackground(),
      backgroundColor: theme.colorScheme.surface,
      extendBody: false,
      edgeFade: false,
      contentAwareBrightness: false,
      body: AppScaffoldBackgroundScope(
        transparent: true,
        child: PageView(
          controller: _pageController,
          onPageChanged: _onPageChanged,
          physics: const NeverScrollableScrollPhysics(),
          children: pages,
        ),
      ),
      bottomBar: AppBottomNavigationBar(
        items: _navItems,
        selectedIndex: _selectedIndex,
        height: design.tabBarHeight,
        verticalPadding: design.tabBarVerticalPadding,
        onSelected: _onItemTapped,
      ),
    );
  }
}
