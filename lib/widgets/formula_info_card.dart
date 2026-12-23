import 'package:material_ui/material_ui.dart';

import '../core/design/app_design_tokens.dart';
import '../core/theme.dart';
import '../data/formulas.dart';
import 'common/app_surface.dart';
import 'common/app_tab_bar.dart';

class FormulaInfoCard extends StatefulWidget {
  final FormulaInfo info;
  final Color primaryColor;

  const FormulaInfoCard({
    super.key,
    required this.info,
    required this.primaryColor,
  });

  @override
  State<FormulaInfoCard> createState() => _FormulaInfoCardState();
}

class _FormulaInfoCardState extends State<FormulaInfoCard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final surfaceColor = colorScheme.surfaceContainerLow;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;

    return AppCard(
      margin: const EdgeInsets.only(top: AppSpacing.xxl),
      padding: EdgeInsets.zero,
      borderRadius: BorderRadius.circular(20),
      color: surfaceColor,
      border: Border.all(
        color: widget.primaryColor.withValues(alpha: 0.2),
        width: 1,
      ),
      child: Column(
        children: [
          // Tab bar
          AppSurface(
            variant: AppSurfaceVariant.plain,
            color: widget.primaryColor.withValues(alpha: 0.05),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            clipBehavior: Clip.antiAlias,
            child: AppTabBar(
              controller: _tabController,
              indicatorColor: widget.primaryColor,
              labelColor: widget.primaryColor,
              tabs: const ['ABOUT', 'VARIABLES', 'HISTORY'],
            ),
          ),

          // Tab content
          SizedBox(
            height: 200,
            child: TabBarView(
              controller: _tabController,
              children: [
                // About Tab
                _buildAboutTab(isDark, onSurfaceVariant),

                // Variables Tab
                _buildVariablesTab(isDark, onSurfaceVariant),

                // History Tab
                _buildHistoryTab(isDark, onSurfaceVariant),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutTab(bool isDark, Color onSurfaceVariant) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: widget.primaryColor),
              const SizedBox(width: 8),
              Text(
                'Description',
                style: CosmicTypography.inter.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: widget.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.info.description,
            style: CosmicTypography.inter.copyWith(
              fontSize: 13,
              color: isDark ? Colors.white70 : Colors.black87,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                size: 16,
                color: widget.primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                'Real World Uses',
                style: CosmicTypography.inter.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: widget.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AppSurface(
            variant: AppSurfaceVariant.plain,
            padding: const EdgeInsets.all(AppSpacing.md),
            borderRadius: BorderRadius.circular(12),
            color: widget.primaryColor.withValues(alpha: 0.08),
            child: Text(
              widget.info.realWorldUses,
              style: CosmicTypography.inter.copyWith(
                fontSize: 12,
                color: isDark ? Colors.white60 : Colors.black87,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVariablesTab(bool isDark, Color onSurfaceVariant) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: widget.info.variables.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final variable = widget.info.variables[index];
        return AppSurface(
          variant: AppSurfaceVariant.plain,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          borderRadius: BorderRadius.circular(12),
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.03),
          border: Border.all(
            color: widget.primaryColor.withValues(alpha: 0.15),
          ),
          child: Row(
            children: [
              AppSurface(
                variant: AppSurfaceVariant.plain,
                width: 48,
                height: 48,
                alignment: Alignment.center,
                borderRadius: BorderRadius.circular(12),
                color: widget.primaryColor.withValues(alpha: 0.15),
                child: Text(
                  variable.symbol,
                  style: CosmicTypography.spaceGrotesk.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: widget.primaryColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      variable.name,
                      style: CosmicTypography.inter.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      variable.unit.isNotEmpty
                          ? 'Unit: ${variable.unit}'
                          : 'Dimensionless',
                      style: CosmicTypography.robotoMono.copyWith(
                        fontSize: 11,
                        color: onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHistoryTab(bool isDark, Color onSurfaceVariant) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history_edu, size: 16, color: widget.primaryColor),
              const SizedBox(width: 8),
              Text(
                'Origin & Discovery',
                style: CosmicTypography.inter.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: widget.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppSurface(
            variant: AppSurfaceVariant.plain,
            padding: const EdgeInsets.all(AppSpacing.lg),
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                widget.primaryColor.withValues(alpha: 0.1),
                widget.primaryColor.withValues(alpha: 0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: widget.primaryColor.withValues(alpha: 0.2),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: widget.primaryColor.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.auto_stories,
                    size: 20,
                    color: widget.primaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.info.history,
                    style: CosmicTypography.inter.copyWith(
                      fontSize: 12,
                      color: isDark ? Colors.white70 : Colors.black87,
                      height: 1.5,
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
}
