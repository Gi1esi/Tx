import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(HugeIcons.strokeRoundedSettings01,
                  size: 48, color: AppColors.textDisabled),
              const SizedBox(height: 16),
              Text('Settings', style: AppTextStyles.headingSmall),
              const SizedBox(height: 8),
              Text('Coming soon', style: AppTextStyles.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}