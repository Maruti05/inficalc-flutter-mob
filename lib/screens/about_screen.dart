import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../widgets/common/app_scaffold.dart';
import '../widgets/common/app_surface.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final surfaceLowest = colorScheme.surfaceContainerLowest;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;
    final primary = colorScheme.primary;

    return AppScaffold(
      title: 'ABOUT CALCPRO ULTRA',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.calculate, size: 80, color: primary),
            const SizedBox(height: 24),
            Text(
              'CalcPro Ultra',
              style: CosmicTypography.spaceGrotesk.copyWith(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'v1.0.0 Production',
              style: CosmicTypography.inter.copyWith(color: onSurfaceVariant),
            ),
            const SizedBox(height: 48),
            _buildAboutCard(
              'THE CELESTIAL INSTRUMENT',
              'A philosophy that treats every calculation as an exploration of cosmic order. Reimagining the interface as a high-end scientific instrument.',
              surfaceLowest,
              primary,
              onSurfaceVariant,
            ),
            const SizedBox(height: 24),
            _buildAboutCard(
              'TONAL DEPTH',
              'Break standard material molds through intentional tonal depth and asymmetric focus. Layered surfaces prioritize the display as the "source of truth".',
              surfaceLowest,
              primary,
              onSurfaceVariant,
            ),
            const SizedBox(height: 48),
            Text(
              'Developed by Antigravity AI',
              style: CosmicTypography.inter.copyWith(
                fontSize: 12,
                letterSpacing: 1,
                color: onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutCard(
    String title,
    String content,
    Color surfaceLowest,
    Color primary,
    Color onSurfaceVariant,
  ) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      borderRadius: BorderRadius.circular(16),
      color: surfaceLowest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: CosmicTypography.spaceGrotesk.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              color: primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: CosmicTypography.inter.copyWith(
              fontSize: 14,
              height: 1.6,
              color: onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
