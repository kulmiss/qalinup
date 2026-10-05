import 'package:flutter/material.dart';

import '../Utils/app_routes.dart';

class FreeTrialButton extends StatelessWidget {
  /// Defaults to opening the Premium screen.
  final VoidCallback? onTap;
  final double height;
  final double fontSize;
  final String text; // Editable text parameter

  const FreeTrialButton({
    super.key,
    this.onTap,
    this.height = 50.0,
    this.fontSize = 16.5,
    this.text = 'Free trial', // Default text
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: height,
        child: Material(
          color: Colors.amber,
          borderRadius: BorderRadius.circular(38),
          child: InkWell(
            onTap: onTap ??
                    () => Navigator.pushNamed(context, AppRoutes.premium),
            borderRadius: BorderRadius.circular(38),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Center(
                child: Text(
                  text,
                  style: TextStyle(
                    color: const Color(0xFF191C32),
                    fontWeight: FontWeight.bold,
                    fontSize: fontSize,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}