import 'package:flutter/material.dart';

/// Primary action button with a built-in loading/disabled state, so every
/// form doesn't reimplement "disable while submitting" (CLAUDE.md section 13).
class AppButton extends StatelessWidget {
  const AppButton({super.key, required this.label, required this.onPressed, this.isLoading = false});

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : Text(label),
      ),
    );
  }
}
