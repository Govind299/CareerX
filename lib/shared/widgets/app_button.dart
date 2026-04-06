import 'package:flutter/material.dart';

enum AppButtonVariant { filled, outlined, text }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonVariant variant;
  final IconData? leadingIcon;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.variant = AppButtonVariant.filled,
    this.leadingIcon,
  });

  @override
  Widget build(BuildContext context) {
    final onPressedAction = isLoading ? null : onPressed;
    final child = isLoading
        ? const SizedBox(
            height: 24,
            width: 24,
            child:
                CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon),
                const SizedBox(width: 8)
              ],
              Text(label),
            ],
          );

    switch (variant) {
      case AppButtonVariant.filled:
        return FilledButton(onPressed: onPressedAction, child: child);
      case AppButtonVariant.outlined:
        return OutlinedButton(onPressed: onPressedAction, child: child);
      case AppButtonVariant.text:
        return TextButton(onPressed: onPressedAction, child: child);
    }
  }
}
