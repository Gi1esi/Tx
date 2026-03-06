import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../notifications/notification_service.dart';
import '../../features/budgets/presentation/budgets_provider.dart';
import '../../features/accounts/presentation/accounts_provider.dart';

part 'budget_alert_watcher.g.dart';

/// Watches active budget statuses and fires a local notification
/// the first time each threshold (90 / 95 / 100) is crossed.
/// Marks the threshold as fired in the DB so it never repeats.
@Riverpod(keepAlive: true)
class BudgetAlertWatcher extends _$BudgetAlertWatcher {
  @override
  void build() {
    final account = ref.watch(activeAccountStreamProvider).value;
    if (account == null) return;

    ref.listen(activeBudgetStatusesProvider, (_, next) {
      next.whenData((statuses) => _checkAll(statuses));
    }, fireImmediately: true);
  }

  Future<void> _checkAll(List statuses) async {
    final notifications = ref.read(notificationServiceProvider);
    final repo          = ref.read(budgetsRepositoryProvider);

    for (final status in statuses) {
      for (final threshold in [90, 95, 100]) {
        if (!status.shouldNotify(threshold)) continue;

        final isOver = threshold == 100;
        final title  = isOver
            ? '🚨 Over budget: ${status.categoryName}'
            : '⚠️ Budget alert: ${status.categoryName}';
        final body   = isOver
            ? 'You\'ve exceeded your ${status.categoryName} budget.'
            : 'You\'ve used $threshold% of your ${status.categoryName} budget.';

        final notifId =
            (status.budget.id.hashCode ^ threshold.hashCode).abs() % 100000;

        await notifications.showBudgetAlert(
            id: notifId, title: title, body: body);
        await repo.markThresholdFired(status.budget.id, threshold);
      }
    }
  }
}