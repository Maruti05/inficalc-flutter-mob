import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/glass/glass_runtime.dart';
import '../../core/theme.dart';
import 'app_background.dart';
import 'app_button.dart';

/// Tells descendant [AppScaffold]s that an ancestor already owns the ambient
/// background and bottom safe-area inset (used by the tab shell so pages do
/// not stack duplicate backgrounds or nested glass scaffolds).
class AppScaffoldBackgroundScope extends InheritedWidget {
  const AppScaffoldBackgroundScope({
    super.key,
    required this.transparent,
    required super.child,
  });

  final bool transparent;

  static bool isTransparent(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<AppScaffoldBackgroundScope>()
            ?.transparent ??
        false;
  }

  @override
  bool updateShouldNotify(AppScaffoldBackgroundScope oldWidget) =>
      oldWidget.transparent != transparent;
}

/// Application-wide scaffold that uses [GlassScaffold] + [GlassAppBar] in
/// glass mode and transparent Material chrome over the same ambient background
/// in solid/battery fallback mode.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.leading,
    this.bottomBar,
    this.centerTitle = false,
    this.background,
    this.scrollController,
    this.resizeToAvoidBottomInset = true,
    this.extendBody = false,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final Widget? leading;
  final Widget? bottomBar;
  final bool centerTitle;
  final Widget? background;
  final ScrollController? scrollController;
  final bool resizeToAvoidBottomInset;
  final bool extendBody;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final runtime = context.glassRuntime;
    final embedded = AppScaffoldBackgroundScope.isTransparent(context);
    final bg =
        background ??
        (embedded ? const SizedBox.expand() : const AppBackground());
    final canPop = Navigator.of(context).canPop();
    final leadingWidget =
        leading ??
        (canPop
            ? AppIconButton(
                icon: Icons.arrow_back,
                tooltip: 'Back',
                onPressed: () => Navigator.of(context).maybePop(),
              )
            : null);
    final titleWidget = Text(
      title,
      style: CosmicTypography.spaceGrotesk.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.onSurface,
      ),
    );

    final safeBody = Material(
      type: MaterialType.transparency,
      child: SafeArea(
        top: false,
        bottom: bottomBar == null && !embedded,
        child: body,
      ),
    );

    if (runtime.solidFallback) {
      return Stack(
        fit: StackFit.expand,
        children: [
          bg,
          Scaffold(
            backgroundColor: Colors.transparent,
            resizeToAvoidBottomInset: resizeToAvoidBottomInset,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: centerTitle,
              leading: leadingWidget,
              actions: actions,
              title: titleWidget,
            ),
            body: safeBody,
            bottomNavigationBar: bottomBar,
          ),
        ],
      );
    }

    return GlassScaffold(
      background: bg,
      backgroundColor: theme.colorScheme.surface,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      extendBody: extendBody,
      edgeFade: extendBody,
      contentAwareBrightness: false,
      appBar: GlassAppBar(
        title: titleWidget,
        centerTitle: centerTitle,
        leading: leadingWidget,
        actions: actions,
        scrollController: scrollController,
      ),
      bottomBar: bottomBar,
      body: safeBody,
    );
  }
}
