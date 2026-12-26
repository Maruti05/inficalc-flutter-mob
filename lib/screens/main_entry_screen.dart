import 'dart:math' as math;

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
      icon: Icons.swap_horiz_outlined,
      selectedIcon: Icons.swap_horiz,
      label: 'Units',
    ),
  ];

  /// Secondary destinations grouped in the tab bar popover.
  static const List<AppNavItem> _scienceItems = [
    AppNavItem(
      icon: Icons.calculate_outlined,
      selectedIcon: Icons.calculate,
      label: 'Scientific Calc',
    ),
    AppNavItem(
      icon: Icons.functions,
      selectedIcon: Icons.functions,
      label: 'Mathematics',
    ),
    AppNavItem(
      icon: Icons.electric_bolt_outlined,
      selectedIcon: Icons.electric_bolt,
      label: 'Physics',
    ),
    AppNavItem(
      icon: Icons.biotech_outlined,
      selectedIcon: Icons.biotech,
      label: 'Chemistry',
    ),
  ];

  /// PageView order: Calc(0), Scientific(1), Math(2), Physics(3),
  /// Chemistry(4), Units(5).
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

  void _onPrimaryTabSelected(int tabIndex) {
    _selectPage(tabIndex == 0 ? 0 : 5);
  }

  void _onPopoverSelected(int popoverIndex) {
    _selectPage(popoverIndex + 1);
  }

  void _selectPage(int pageIndex) {
    if (pageIndex == _selectedIndex) return;

    // Reset science provider when switching to Math, Physics, or Chemistry.
    final science = context.read<ScienceProvider>();
    switch (pageIndex) {
      case 2:
        science.resetForCategory('MATH');
      case 3:
        science.resetForCategory('PHYSICS');
      case 4:
        science.resetForCategory('CHEMISTRY');
    }

    if (context.isReduceMotionEnabled) {
      _pageController.jumpToPage(pageIndex);
    } else {
      _pageController.animateToPage(
        pageIndex,
        duration: context.glassRuntime.design.motion.tabSwitch,
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = const [
      CalculatorHome(),
      CalculatorHome(scientific: true),
      MathematicsScreen(),
      PhysicsScreen(),
      ChemistryScreen(),
      UnitConverterScreen(),
    ];
    final design = context.glassRuntime.design;

    // One ambient background, one GlassScaffold hoisted backdrop group and one
    // lightweight floating GlassTabBar. Pages opt out of their own backdrop
    // via the scope, avoiding nested backgrounds on every tab.
    final scienceSelected = _selectedIndex >= 1 && _selectedIndex <= 4
        ? _selectedIndex - 1
        : null;

    // One ambient background is painted at the root behind both the page
    // content and the floating bar, so the same gradient/glows continue
    // uninterrupted below the navigation bar as well. The scaffold itself is
    // transparent; extendBody=false reserves the bar footprint so page
    // controls stop above the bar.
    return Stack(
      fit: StackFit.expand,
      children: [
        const AppBackground(),
        GlassScaffold(
          background: const SizedBox.expand(),
          backgroundColor: Colors.transparent,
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
            selectedIndex: _selectedIndex == 5 ? 1 : 0,
            onSelected: _onPrimaryTabSelected,
            popoverItems: _scienceItems,
            popoverSelectedIndex: scienceSelected,
            onPopoverSelected: _onPopoverSelected,
            popoverLabel: 'Science',
            height: design.tabBarHeight,
            verticalPadding: design.tabBarVerticalPadding,
            // Keeps the pill clear of the gesture-navigation zone so every
            // label is tappable on gesture-nav devices.
            bottomInset: math.max(
              MediaQuery.viewPaddingOf(context).bottom,
              20.0,
            ),
          ),
        ),
      ],
    );
  }
}
