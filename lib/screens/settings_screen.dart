import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../core/design/app_design_tokens.dart';
import '../core/glass/glass_config.dart';
import '../core/glass/glass_quality_manager.dart';
import '../core/glass/glass_runtime.dart';
import '../core/theme.dart';
import '../providers/theme_provider.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_choice.dart';
import '../widgets/common/app_dropdown.dart';
import '../widgets/common/app_list_tile.dart';
import '../widgets/common/app_scaffold.dart';
import '../widgets/common/app_section_header.dart';
import '../widgets/common/app_segmented_control.dart';
import 'privacy_policy_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(title: 'SETTINGS', body: SettingsPanel());
  }
}

/// Settings content shared by the full route and the morphing modal sheet.
class SettingsPanel extends StatefulWidget {
  const SettingsPanel({super.key, this.inSheet = false});

  final bool inSheet;

  @override
  State<SettingsPanel> createState() => _SettingsPanelState();
}

class _SettingsPanelState extends State<SettingsPanel> {
  String _appVersion = '1.0.0';

  @override
  void initState() {
    super.initState();
    _loadAppInfo();
  }

  Future<void> _loadAppInfo() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;

    setState(() {
      _appVersion = '${info.version}+${info.buildNumber}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final palette = context.select((ThemeProvider p) => p.palette);
    final mode = context.select((ThemeProvider p) => p.interfaceMode);
    final precision = context.select((ThemeProvider p) => p.decimalPrecision);
    final isDegree = context.select((ThemeProvider p) => p.isDegreeMode);
    final haptic = context.select((ThemeProvider p) => p.hapticFeedback);
    final qualityPreference = context.select(
      (GlassQualityManager p) => p.preference,
    );
    final effectiveQuality = GlassAdaptiveScopeData.maybeOf(context)
        ?.effectiveQuality;

    final provider = context.read<ThemeProvider>();
    final qualityManager = context.read<GlassQualityManager>();

    return ListView(
      padding: widget.inSheet
          ? const EdgeInsets.fromLTRB(24, 28, 24, 48)
          : context.tokens.screenPadding,
      children: [
        AppSectionHeader('Appearance', color: colors.primary),

        /// Palette
        AppListTile(
          leadingIcon: Icons.palette_outlined,
          title: 'Color Palette',
          subtitle: palette.name.toUpperCase(),
          trailing: SizedBox(
            width: 142,
            height: 36,
            child: GlassPalettePicker<PalettePreset>(
              style: GlassPaletteStyle.palette,
              rowHeight: 36,
              swatchSize: 22,
              enableHaptics: true,
              quality: context.glassRuntime.effectiveQuality,
              options: [
                for (final p in PalettePreset.values)
                  GlassPaletteOption.color(
                    value: p,
                    color: _getPaletteColor(p),
                    semanticLabel: p.name.toUpperCase(),
                  ),
              ],
              value: palette,
              onChanged: provider.setPalette,
            ),
          ),
        ),

        /// Adaptive mode
        AppListTile(
          leadingIcon: Icons.brightness_6_outlined,
          title: 'Interface Mode',
          subtitle: mode.name.toUpperCase(),
          trailing: SizedBox(
            width: 148,
            child: AppSegmentedControl<InterfaceMode>(
              segments: [
                for (final m in InterfaceMode.values)
                  AppSegment(value: m, label: m.name.toUpperCase()),
              ],
              selected: mode,
              onChanged: provider.setInterfaceMode,
              expanded: true,
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.xxxl),
        AppSectionHeader('Calculator Engine', color: colors.primary),

        AppListTile(
          leadingIcon: Icons.numbers,
          title: 'Decimal Precision',
          subtitle: 'Result decimal places',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIconButton(
                icon: Icons.remove,
                variant: AppIconButtonVariant.tonal,
                tooltip: 'Decrease precision',
                iconSize: 16,
                minSize: 30,
                padding: const EdgeInsets.all(2),
                onPressed: () => provider.setDecimalPrecision(precision - 1),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text(
                  '$precision',
                  style: CosmicTypography.robotoMono.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              AppIconButton(
                icon: Icons.add,
                variant: AppIconButtonVariant.tonal,
                tooltip: 'Increase precision',
                iconSize: 16,
                minSize: 30,
                padding: const EdgeInsets.all(2),
                onPressed: () => provider.setDecimalPrecision(precision + 1),
              ),
            ],
          ),
        ),

        AppListTile(
          leadingIcon: Icons.architecture,
          title: 'Trigonometric Base',
          subtitle: 'Default unit for angles',
          trailing: SizedBox(
            width: 104,
            child: AppSegmentedControl<bool>(
              segments: const [
                AppSegment(value: true, label: 'DEG'),
                AppSegment(value: false, label: 'RAD'),
              ],
              selected: isDegree,
              spacing: 6,
              dense: false,
              expanded: true,
              selectedColor: colors.secondary,
              selectedBackgroundColor: colors.secondary.withValues(alpha: 0.2),
              onChanged: provider.setDegreeMode,
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.xxxl),
        AppSectionHeader('Tactile Engine', color: colors.primary),

        AppListTile(
          leadingIcon: Icons.vibration,
          title: 'Haptic Feedback',
          subtitle: 'Vibrate on button press',
          trailing: AppSwitch(
            value: haptic,
            onChanged: (_) => provider.toggleHapticFeedback(),
            activeColor: colors.primary,
            semanticLabel: 'Haptic Feedback',
          ),
        ),

        const SizedBox(height: AppSpacing.xxxl),
        AppSectionHeader('Liquid Glass Rendering', color: colors.primary),

        AppListTile(
          leadingIcon: Icons.auto_awesome,
          title: 'Rendering Quality',
          subtitle: qualityPreference.description,
          trailing: AppDropdown<GlassQualityPreference>(
            value: qualityPreference,
            items: GlassQualityPreference.values,
            labelOf: (value) => value.label,
            iconColor: colors.primary,
            onChanged: qualityManager.setPreference,
          ),
        ),

        if (effectiveQuality != null)
          AppListTile(
            leadingIcon: Icons.speed,
            title: 'Active Tier',
            subtitle: effectiveQuality == GlassQuality.premium
                ? 'Level 1 · Premium (full refraction & highlights)'
                : effectiveQuality == GlassQuality.standard
                ? 'Level 2 · Standard (balanced shader)'
                : 'Level 3 · Minimal (frosted fallback)',
          ),

        AppListTile(
          leadingIcon: Icons.memory,
          title: 'Performance Profile',
          subtitle:
              '${context.glassRuntime.performance.tier.name.toUpperCase()} · '
              '${context.glassRuntime.performance.reason} · '
              'ceiling ${context.glassRuntime.performance.ceiling.name}',
        ),

        const SizedBox(height: AppSpacing.xxxl),
        AppSectionHeader('Application', color: colors.primary),

        AppListTile(
          leadingIcon: Icons.privacy_tip_outlined,
          title: 'Privacy Policy',
          subtitle: 'View app privacy terms',
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (context) => const PrivacyPolicyScreen(),
            ),
          ),
        ),

        AppListTile(
          leadingIcon: Icons.info_outline,
          title: 'Version',
          subtitle: 'Current build info',
          trailing: AppBadge(
            label: _appVersion,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          ),
        ),

        const SizedBox(height: 64),
        _appFooter(context, _appVersion),
      ],
    );
  }

  Widget _appFooter(BuildContext context, String version) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        children: [
          const Icon(Icons.calculate, size: 60),
          const SizedBox(height: AppSpacing.md),
          Text(
            'InfiCalc',
            style: CosmicTypography.spaceGrotesk.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'v$version',
            style: CosmicTypography.inter.copyWith(fontSize: 10),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '© ${DateTime.now().year} VEDICA LABS',
            style: CosmicTypography.inter.copyWith(
              fontSize: 9,
              color: colors.onSurfaceVariant.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Color _getPaletteColor(PalettePreset palette) {
    return switch (palette) {
      PalettePreset.nebula => const Color(0xFF8E2DE2),
      PalettePreset.slate => CosmicTheme.slateDarkPrimary,
      PalettePreset.iconic => CosmicTheme.iconicDarkPrimary,
    };
  }
}
