import 'package:freezed_annotation/freezed_annotation.dart';

part 'budget.freezed.dart';

@freezed
abstract class Budget with _$Budget {
  const factory Budget({
    required String id,
    required String categoryId,
    required double amount,
    required DateTime startDate,
    required DateTime endDate,
    required String firedThresholds,
    required DateTime createdAt,
  }) = _Budget;

  const Budget._();

  /// Whether today falls within this budget's window
  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }

  /// Thresholds already notified e.g. [90, 95]
  List<int> get firedThresholdsList => firedThresholds.isEmpty
      ? []
      : firedThresholds.split(',').map(int.parse).toList();
}

/// Computed budget status — joins Budget with actual spending from transactions
@freezed
abstract class BudgetStatus with _$BudgetStatus {
  const factory BudgetStatus({
    required Budget budget,
    required double spent,
    required String categoryName,
    required String categoryColorHex,
    required String categoryIconName,
  }) = _BudgetStatus;

  const BudgetStatus._();

  double get remaining => (budget.amount - spent).clamp(0, budget.amount);

  double get percentUsed =>
      budget.amount == 0 ? 0 : (spent / budget.amount).clamp(0, 1);

  bool get isOverBudget => spent > budget.amount;

  /// Which threshold has been crossed: 90, 95, 100 or null
  int? get crossedThreshold {
    final pct = percentUsed * 100;
    if (pct >= 100) return 100;
    if (pct >= 95) return 95;
    if (pct >= 90) return 90;
    return null;
  }

  /// True if this threshold hasn't been notified yet
  bool shouldNotify(int threshold) =>
      crossedThreshold == threshold &&
      !budget.firedThresholdsList.contains(threshold);
}