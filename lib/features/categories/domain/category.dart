import 'package:freezed_annotation/freezed_annotation.dart';

part 'category.freezed.dart';

enum CategoryType { expense, income, both }

@freezed
abstract class Category with _$Category {
  const factory Category({
    required String id,
    required String name,
    required String colorHex,
    required String iconName,
    required CategoryType categoryType,
    required bool isDefault,
    required DateTime createdAt,
  }) = _Category;
}