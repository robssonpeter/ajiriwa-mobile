import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A labelled segmented progress bar for multi-step flows such as sign-up and onboarding.
class StepProgress extends StatelessWidget {
  /// The sign-up journey: create the account, add a CV, finish.
  static const List<String> signUpSteps = ['Account', 'Your CV', 'Done'];

  final int current;
  final List<String> labels;

  const StepProgress({super.key, required this.current, this.labels = signUpSteps});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= current ? AppTheme.primaryColor : scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  labels[i],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: i == current ? FontWeight.w800 : FontWeight.w600,
                    color: i == current ? scheme.onSurface : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
