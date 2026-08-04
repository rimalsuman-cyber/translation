import 'package:flutter/material.dart';

import 'animated_pressable.dart';

class FeatureActionButton extends StatelessWidget {
  const FeatureActionButton({
    required this.icon,
    required this.label,
    this.isEnabled = true,
    this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final bool isEnabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: AnimatedPressable(
        onTap: isEnabled ? onPressed ?? () {} : null,
        child: IgnorePointer(
          child: FilledButton.icon(
            onPressed: isEnabled ? () {} : null,
            icon: Icon(icon, size: 18),
            label: Text(label),
          ),
        ),
      ),
    );
  }
}
