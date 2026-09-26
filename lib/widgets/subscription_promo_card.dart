import 'package:flutter/material.dart';

import 'free_trial_button.dart';

class SubscriptionPromoCard extends StatelessWidget {
  final String appName;
  final VoidCallback onStartTrialPressed;

  const SubscriptionPromoCard({
    super.key,
    required this.appName,
    required this.onStartTrialPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      decoration: BoxDecoration(
        // Clean two-color gradient: White fading into a subtle primary tint
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Colors.white, primaryColor.withValues(alpha: 0.25)],
        ),
        borderRadius: BorderRadius.circular(8.0),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left Side: Sleek, larger black text
          Expanded(
            child: Text(
              'Level up $appName+',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                letterSpacing: -0.3,
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Right Side: Custom FreeTrialButton
          FreeTrialButton(
            text: 'Start Free Trial',
            height: 42.0,
            fontSize: 15.5,
            onTap: onStartTrialPressed,
          ),
        ],
      ),
    );
  }
}
