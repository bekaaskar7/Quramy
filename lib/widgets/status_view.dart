import 'package:material_ui/material_ui.dart';

import '../utils/app_failure.dart';
import '../utils/context_ext.dart';

/// Одинаковый вид для «пусто», «ошибка» и «не найдено».
class StatusView extends StatelessWidget {
  const StatusView({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  StatusView.failure(
    BuildContext context,
    AppFailure failure, {
    super.key,
    required VoidCallback onRetry,
  })  : icon = Icons.cloud_off,
        title = context.l10n.failure(failure.name),
        body = null,
        actionLabel = context.l10n.retry,
        onAction = onRetry;

  final IconData icon;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            if (body != null) ...[
              const SizedBox(height: 8),
              Text(body!, textAlign: TextAlign.center, style: text.bodyLarge),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: 24),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
