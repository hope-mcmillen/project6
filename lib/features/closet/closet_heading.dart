import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// The page heading style used across the app's tabs: a tomato pill eyebrow,
/// a heavy title, and a muted subtitle.
class ClosetHeading extends StatelessWidget {
  const ClosetHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: .start,
      children: [
        EyebrowPill(eyebrow),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: Text(title, style: theme.textTheme.headlineMedium),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

/// A small label in a tomato pill, like a word circled in a word search.
/// The text is ink, because white on tomato is too low in contrast.
class EyebrowPill extends StatelessWidget {
  const EyebrowPill(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: colors.onPrimary,
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

/// A card-colored panel with the poster's 2px ink outline.
class ClosetCard extends StatelessWidget {
  const ClosetCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(fitRadius),
        border: Border.all(color: colors.outline, width: fitBorderWidth),
      ),
      child: child,
    );
  }
}
