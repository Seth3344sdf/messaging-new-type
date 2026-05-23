import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/colors.dart';

/// A subtle, single-line prompt that appears at the top of a chat with
/// unread messages, inviting Pulse to summarize what was missed.
class CatchUpBanner extends StatelessWidget {
  final int unreadCount;
  final VoidCallback onCatchMeUp;
  final VoidCallback onDismiss;

  const CatchUpBanner({
    super.key,
    required this.unreadCount,
    required this.onCatchMeUp,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 8, 14, 0),
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(
        color: dark ? AppPalette.aiSoftDark : AppPalette.aiSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppPalette.ai.withValues(alpha: dark ? 0.35 : 0.25),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, size: 16, color: AppPalette.ai),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$unreadCount unread · ask Pulse to catch you up',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppPalette.ai,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          GestureDetector(
            onTap: onCatchMeUp,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppPalette.ai,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                'catch me up',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.5,
                ),
              ),
            ),
          ),
          IconButton(
            iconSize: 18,
            color: AppPalette.ai.withValues(alpha: 0.6),
            tooltip: 'dismiss',
            onPressed: onDismiss,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 220.ms).slideY(begin: -0.2, end: 0);
  }
}
