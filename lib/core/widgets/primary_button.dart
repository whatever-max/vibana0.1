// lib/core/widgets/primary_button.dart
import 'package:flutter/material.dart';
import 'package:vibana/core/theme/vibana_theme.dart'; // Your theme

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? foregroundColor; // Changed from textColor for consistency
  final double? minWidth;
  final double? height;
  final IconData? icon;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.backgroundColor,
    this.foregroundColor, // Changed
    this.minWidth,
    this.height,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    // Get the default button style from the theme to allow for easier overrides
    final ButtonStyle? themeButtonStyle = Theme.of(context).elevatedButtonTheme.style;

    return ElevatedButton(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color?>(
              (Set<WidgetState> states) {
            if (isLoading || states.contains(WidgetState.disabled)) { //isLoading implies disabled
              return (backgroundColor ?? VibanaColors.primary).withAlpha(100);
            }
            return backgroundColor ?? VibanaColors.primary;
          },
        ),
        foregroundColor: WidgetStateProperty.all<Color>(foregroundColor ?? Colors.white),
        minimumSize: minWidth != null && height != null
            ? WidgetStateProperty.all<Size>(Size(minWidth!, height!))
            : themeButtonStyle?.minimumSize, // Use theme's default if not specified
        padding: height == null
            ? WidgetStateProperty.all<EdgeInsetsGeometry>(
          const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        )
            : themeButtonStyle?.padding, // Use theme's default if not specified
        textStyle: themeButtonStyle?.textStyle, // Use theme's default
        shape: themeButtonStyle?.shape, // Use theme's default
        elevation: WidgetStateProperty.resolveWith<double?>(
              (Set<WidgetState> states) {
            if (states.contains(WidgetState.pressed)) return 0;
            if (isLoading || states.contains(WidgetState.disabled)) return 0;
            return 2; // Default elevation from previous logic
          },
        ),
      ).merge(themeButtonStyle), // Merge with theme defaults
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? SizedBox(
        height: 24,
        width: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(foregroundColor ?? Colors.white),
        ),
      )
          : Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
          Text(text),
        ],
      ),
    );
  }
}
