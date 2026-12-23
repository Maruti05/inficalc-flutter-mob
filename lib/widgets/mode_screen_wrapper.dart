import 'package:material_ui/material_ui.dart';

import '../core/design/app_design_tokens.dart';
import '../core/theme.dart';
import 'common/app_list_tile.dart';
import 'common/app_scaffold.dart';
import 'common/app_surface.dart';

class ModeScreenWrapper extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Map<String, String>> categories;

  const ModeScreenWrapper({
    super.key,
    required this.title,
    required this.icon,
    required this.categories,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final surfaceLowest = colorScheme.surfaceContainerLowest;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;
    final primary = colorScheme.primary;

    return AppScaffold(
      title: title,
      body: SingleChildScrollView(
        padding: context.tokens.screenPadding,
        child: Column(
          children: [
            AppSurface(
              variant: AppSurfaceVariant.plain,
              padding: const EdgeInsets.all(AppSpacing.xxxl),
              borderRadius: BorderRadius.circular(AppSpacing.huge),
              color: surfaceLowest,
              child: Icon(icon, size: 64, color: primary),
            ),
            const SizedBox(height: AppSpacing.xxxl),
            for (final cat in categories)
              AppListTile(
                title: cat['title']!,
                subtitle: cat['description']!,
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: primary.withValues(alpha: 0.5),
                ),
                padding: const EdgeInsets.all(AppSpacing.xxl),
                margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                borderRadius: BorderRadius.circular(AppSpacing.xl),
                backgroundColor: surfaceLowest,
              ),
            if (categories.isEmpty)
              Text(
                'No categories',
                style: CosmicTypography.inter.copyWith(color: onSurfaceVariant),
              ),
          ],
        ),
      ),
    );
  }
}
