import 'package:flutter/material.dart';

class FreeTrialButton extends StatelessWidget {
  final VoidCallback? onTap;
  final double height;
  final double fontSize;

  const FreeTrialButton({
    super.key,
    this.onTap,
    this.height = 50.0,
    this.fontSize = 14.0,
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
            onTap: onTap ?? () {

            },
            borderRadius: BorderRadius.circular(38),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Center(
                child: Text(
                  'Free trial',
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