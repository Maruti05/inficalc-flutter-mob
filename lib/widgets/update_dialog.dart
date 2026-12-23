import 'package:material_ui/material_ui.dart';

import '../core/design/app_design_tokens.dart';
import '../services/update_service.dart';
import 'common/app_dialog.dart';
import 'common/app_snack_bar.dart';

/// Liquid Glass dialog shown when a newer version is available on Google Play.
class UpdateDialog extends StatefulWidget {
  final UpdateService updateService;

  const UpdateDialog({super.key, required this.updateService});

  /// Shows the update dialog using the shared glass/solid alert presentation.
  static Future<void> show(BuildContext context, UpdateService service) {
    final staleness = service.updateStaleness;
    return AppDialog.show<void>(
      context: context,
      title: 'New Update Available',
      message: 'A newer version of InfiCalc is available on Google Play with improvements and new features.',
      content: staleness != null && staleness > 0
          ? Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                'Released $staleness day(s) ago',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            )
          : null,
      actions: [
        AppDialogAction(
          label: 'LATER',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        AppDialogAction(
          label: 'UPDATE NOW',
          isPrimary: true,
          onPressed: () {
            Navigator.of(context).maybePop();
            _performUpdate(context, service);
          },
        ),
      ],
    );
  }

  static Future<void> _performUpdate(
    BuildContext context,
    UpdateService service,
  ) async {
    if (service.immediateUpdateAllowed) {
      await service.performImmediateUpdate();
      return;
    }
    if (service.flexibleUpdateAllowed) {
      await service.startFlexibleUpdate();
      if (!context.mounted) return;
      AppSnackBar.show(
        context,
        'Update downloaded! Restarting...',
        tone: AppSnackBarTone.primary,
        duration: const Duration(seconds: 4),
        actionLabel: 'INSTALL',
        onAction: () {
          service.completeFlexibleUpdate();
        },
      );
    }
  }

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> {
  bool _isUpdating = false;

  Future<void> _onUpdateNow() async {
    setState(() => _isUpdating = true);
    await UpdateDialog._performUpdate(context, widget.updateService);
    if (mounted) setState(() => _isUpdating = false);
  }

  @override
  Widget build(BuildContext context) {
    final staleness = widget.updateService.updateStaleness;
    return AppDialog(
      title: 'New Update Available',
      message: 'A newer version of InfiCalc is available on Google Play with improvements and new features.',
      content: staleness != null && staleness > 0
          ? Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                'Released $staleness day(s) ago',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            )
          : null,
      actions: [
        AppDialogAction(
          label: 'LATER',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        AppDialogAction(
          label: 'UPDATE NOW',
          isPrimary: true,
          onPressed: _isUpdating ? null : _onUpdateNow,
        ),
      ],
    );
  }
}
