import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class LanguageChip extends StatelessWidget {
  const LanguageChip({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.primary.withOpacity(0.42)),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelLarge),
    );
  }
}
