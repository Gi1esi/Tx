import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../domain/category.dart';
import '../presentation/categories_provider.dart';

// ── Preset palette ────────────────────────────────────────────────────────────

const _kColors = [
  'EF5350', // Red
  'FF7043', // Deep Orange
  'FFA726', // Orange
  'FFCA28', // Amber
  '66BB6A', // Green
  '26A69A', // Teal
  '29B6F6', // Light Blue
  '5C6BC0', // Indigo
  'AB47BC', // Purple
  'EC407A', // Pink
  '78909C', // Blue Grey
  '8D6E63', // Brown
];

const _kIcons = [
  'food', 'car', 'shopping_bag', 'bolt', 'heart_pulse', 'school',
  'music_note', 'bank', 'phone', 'wallet', 'briefcase', 'trending_up',
  'house', 'coffee', 'gym', 'travel', 'gift', 'fuel',
  'internet', 'insurance', 'savings', 'loan', 'arrows_swap', 'dots_horizontal',
];

// ── Categories Screen ─────────────────────────────────────────────────────────

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catsAsync = ref.watch(categoriesStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditSheet(context, null),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textInverse,
        elevation: 0,
        child: const Icon(HugeIcons.strokeRoundedPlusSign, size: 24),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.x2l, AppSpacing.lg, AppSpacing.x2l, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(HugeIcons.strokeRoundedArrowLeft01,
                        size: 22, color: AppColors.textPrimary),
                  ),
                  AppSpacing.hGapMd,
                  Text('Categories', style: AppTextStyles.headingMedium),
                ],
              ),
            ),
            AppSpacing.gapX2l,
            Expanded(
              child: catsAsync.when(
                loading: () => const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.primary, strokeWidth: 2)),
                error: (_, __) => Center(
                    child: Text('Could not load categories',
                        style: AppTextStyles.bodyMedium)),
                data: (cats) {
                  final expense = cats
                      .where((c) =>
                          c.categoryType == CategoryType.expense ||
                          c.categoryType == CategoryType.both)
                      .toList();
                  final income = cats
                      .where((c) =>
                          c.categoryType == CategoryType.income ||
                          c.categoryType == CategoryType.both)
                      .toList();

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpacing.x2l, 0, AppSpacing.x2l, 100),
                    children: [
                      _SectionHeader(label: 'EXPENSE', count: expense.length),
                      AppSpacing.gapMd,
                      ...expense.map((c) => _CategoryTile(
                            category: c,
                            onTap: () => _showEditSheet(context, c),
                          )),
                      AppSpacing.gapX2l,
                      _SectionHeader(label: 'INCOME', count: income.length),
                      AppSpacing.gapMd,
                      ...income.map((c) => _CategoryTile(
                            category: c,
                            onTap: () => _showEditSheet(context, c),
                          )),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditSheet(BuildContext context, Category? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape:
          const RoundedRectangleBorder(borderRadius: AppRadius.sheetRadius),
      builder: (_) => _CategoryEditSheet(existing: existing),
    );
  }
}

// ── Section header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label, required this.count});
  final String label;
  final int    count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: AppTextStyles.labelCaps),
        AppSpacing.hGapSm,
        Text('$count', style: AppTextStyles.bodySmall),
        AppSpacing.hGapMd,
        const Expanded(child: Divider(color: AppColors.surfaceBorder)),
      ],
    );
  }
}

// ── Category tile ─────────────────────────────────────────────────────────────

class _CategoryTile extends ConsumerWidget {
  const _CategoryTile({required this.category, required this.onTap});
  final Category category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = AppColors.fromHex(category.colorHex);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                  color: AppColors.muted(color),
                  borderRadius: AppRadius.inputRadius),
              child: Icon(AppIcons.get(category.iconName),
                  size: 19, color: color),
            ),
            AppSpacing.hGapMd,
            Expanded(
              child: Text(category.name, style: AppTextStyles.labelLarge),
            ),
            if (category.isDefault)
              Text('default',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textDisabled, fontSize: 10))
            else
              GestureDetector(
                onTap: () => _confirmDelete(context, ref),
                child: const Icon(HugeIcons.strokeRoundedDelete01,
                    size: 18, color: AppColors.textDisabled),
              ),
            AppSpacing.hGapSm,
            const Icon(HugeIcons.strokeRoundedArrowRight01,
                size: 16, color: AppColors.textDisabled),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Delete category?', style: AppTextStyles.headingSmall),
        content: Text(
          'Transactions assigned to "${category.name}" will become uncategorised.',
          style: AppTextStyles.bodyMedium
              .copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('Delete',
                  style: TextStyle(color: AppColors.expense))),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(categoriesNotifierProvider.notifier)
          .deleteCategory(category.id);
    }
  }
}

// ── Category edit/create sheet ────────────────────────────────────────────────

class _CategoryEditSheet extends ConsumerStatefulWidget {
  const _CategoryEditSheet({this.existing});
  final Category? existing;

  @override
  ConsumerState<_CategoryEditSheet> createState() => _CategoryEditSheetState();
}

class _CategoryEditSheetState extends ConsumerState<_CategoryEditSheet> {
  late final TextEditingController _nameController;
  late String       _colorHex;
  late String       _iconName;
  late CategoryType _type;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;
  bool get _isDefault => widget.existing?.isDefault ?? false;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.existing?.name ?? '');
    _colorHex = widget.existing?.colorHex ?? _kColors.first;
    _iconName = widget.existing?.iconName ?? _kIcons.first;
    _type     = widget.existing?.categoryType ?? CategoryType.expense;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final selectedColor = AppColors.fromHex(_colorHex);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: AppSpacing.sheetPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                    color: AppColors.surfaceBorder,
                    borderRadius: AppRadius.chipRadius),
              ),
            ),
            AppSpacing.gapX2l,

            Text(_isEditing ? 'Edit Category' : 'New Category',
                style: AppTextStyles.headingMedium),
            AppSpacing.gapX2l,

            // ── Name ──────────────────────────────────────────────────────────
            TextField(
              controller: _nameController,
              enabled: !_isDefault,
              textCapitalization: TextCapitalization.words,
              style: AppTextStyles.bodyLarge,
              decoration: const InputDecoration(
                labelText: 'Category name',
                prefixIcon: Icon(HugeIcons.strokeRoundedTag01),
              ),
            ),
            AppSpacing.gapX2l,

            // ── Type ──────────────────────────────────────────────────────────
            if (!_isDefault) ...[
              Text('Type', style: AppTextStyles.labelCaps),
              AppSpacing.gapMd,
              Row(children: [
                _TypeChip(
                  label: 'Expense',
                  selected: _type == CategoryType.expense,
                  color: AppColors.expense,
                  onTap: () =>
                      setState(() => _type = CategoryType.expense),
                ),
                AppSpacing.hGapSm,
                _TypeChip(
                  label: 'Income',
                  selected: _type == CategoryType.income,
                  color: AppColors.income,
                  onTap: () =>
                      setState(() => _type = CategoryType.income),
                ),
                AppSpacing.hGapSm,
                _TypeChip(
                  label: 'Both',
                  selected: _type == CategoryType.both,
                  color: AppColors.primary,
                  onTap: () => setState(() => _type = CategoryType.both),
                ),
              ]),
              AppSpacing.gapX2l,
            ],

            // ── Icon ──────────────────────────────────────────────────────────
            Text('Icon', style: AppTextStyles.labelCaps),
            AppSpacing.gapMd,
            SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _kIcons.length,
                separatorBuilder: (_, __) => AppSpacing.hGapSm,
                itemBuilder: (_, i) {
                  final name       = _kIcons[i];
                  final isSelected = _iconName == name;
                  return GestureDetector(
                    onTap: () => setState(() => _iconName = name),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.muted(selectedColor)
                            : AppColors.surfaceHigh,
                        borderRadius: AppRadius.inputRadius,
                        border: Border.all(
                          color: isSelected
                              ? selectedColor
                              : AppColors.surfaceBorder,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Icon(AppIcons.get(name),
                          size: 20,
                          color: isSelected
                              ? selectedColor
                              : AppColors.textSecondary),
                    ),
                  );
                },
              ),
            ),
            AppSpacing.gapX2l,

            // ── Color ─────────────────────────────────────────────────────────
            Text('Color', style: AppTextStyles.labelCaps),
            AppSpacing.gapMd,
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: _kColors.map((hex) {
                final isSelected = _colorHex == hex;
                final color      = AppColors.fromHex(hex);
                return GestureDetector(
                  onTap: () => setState(() => _colorHex = hex),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: AppRadius.inputRadius,
                      border: isSelected
                          ? Border.all(
                              color: AppColors.textPrimary, width: 2)
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(HugeIcons.strokeRoundedCheckmarkCircle01,
                            size: 18, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),
            AppSpacing.gapX3l,

            // ── Save ──────────────────────────────────────────────────────────
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20, width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : Text(_isEditing ? 'Save Changes' : 'Create Category'),
            ),
            AppSpacing.gapMd,
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() => _saving = true);

    final notifier = ref.read(categoriesNotifierProvider.notifier);

    if (_isEditing) {
      final updated = widget.existing!.copyWith(
        name:         _isDefault ? widget.existing!.name : name,
        colorHex:     _colorHex,
        iconName:     _iconName,
        categoryType: _isDefault ? widget.existing!.categoryType : _type,
      );
      await notifier.updateCategory(updated);
    } else {
      final category = Category(
        id:           const Uuid().v4(),
        name:         name,
        colorHex:     _colorHex,
        iconName:     _iconName,
        categoryType: _type,
        isDefault:    false,
        createdAt:    DateTime.now(),
      );
      await notifier.addCategory(category);
    }

    if (mounted) Navigator.pop(context);
  }
}

// ── Type chip ─────────────────────────────────────────────────────────────────

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });
  final String label;
  final bool   selected;
  final Color  color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: selected ? AppColors.muted(color) : AppColors.surfaceHigh,
          borderRadius: AppRadius.chipRadius,
          border: Border.all(
            color: selected ? color : AppColors.surfaceBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(label,
            style: AppTextStyles.labelMedium.copyWith(
                color: selected ? color : AppColors.textSecondary,
                letterSpacing: 0)),
      ),
    );
  }
}