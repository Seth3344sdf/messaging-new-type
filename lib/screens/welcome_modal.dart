import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/colors.dart';
import '../widgets/pill_button.dart';

class WelcomeModal extends StatelessWidget {
  const WelcomeModal({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final cardColor = dark ? AppPalette.surfaceDark : AppPalette.surface;
    final hairline = dark ? AppPalette.hairlineDark : AppPalette.hairline;

    return Stack(
      children: [
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              color: (dark ? Colors.black : Colors.white)
                  .withValues(alpha: 0.06),
            ),
          ),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.fromLTRB(28, 28, 28, 22),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: hairline),
                  boxShadow: AppPalette.softShadow,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome.',
                      style: theme.textTheme.displayMedium,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'A quieter place to talk.\nFast, end-to-end encrypted, and your conversations turn into knowledge as you go.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: dark
                            ? AppPalette.inkOnDarkMuted
                            : AppPalette.inkMuted,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Text(
                          '⌘K opens search anywhere',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppPalette.inkLight,
                          ),
                        ),
                        const Spacer(),
                        PillButton(
                          label: 'Continue',
                          onPressed: () {
                            context.read<AppState>().completeWelcome();
                            Navigator.of(context).pop();
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
