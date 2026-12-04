import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../app/theme.dart';

/// A pass / fail / unknown judgement, used to colour pills and verdict chips.
/// Mirrors `com.identixia.facesdk.ui.components.Verdict` in the native app.
enum Verdict { pass, fail, unknown }

extension VerdictColors on Verdict {
  Color fg(ColorScheme s) => switch (this) {
        Verdict.pass => s.onSecondaryContainer,
        Verdict.fail => s.onErrorContainer,
        Verdict.unknown => s.onSurfaceVariant,
      };

  Color bg(ColorScheme s) => switch (this) {
        Verdict.pass => s.secondaryContainer,
        Verdict.fail => s.errorContainer,
        Verdict.unknown => s.surfaceContainerHigh,
      };

  Color dot(ColorScheme s) => switch (this) {
        Verdict.pass => s.secondary,
        Verdict.fail => s.error,
        Verdict.unknown => s.onSurfaceVariant,
      };
}

/// Small uppercase, letter-spaced label that sits above a title.
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
        color: color ?? scheme.onSurfaceVariant,
      ),
    );
  }
}

/// Section header: optional eyebrow, a title, optional subtitle and an
/// optional trailing action on the right of the title row.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Eyebrow(eyebrow!),
          const SizedBox(height: 6),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: Text(title, style: t.titleLarge)),
            if (trailing != null) trailing!,
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: t.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.35),
          ),
        ],
      ],
    );
  }
}

/// Flat, outlined container used for every grouped block of content.
/// Mirrors `SurfaceCard` in `facesdk-ui`.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.borderColor,
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: color ?? scheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppShapes.large),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppShapes.large),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppShapes.large),
            border: Border.all(color: borderColor ?? scheme.outlineVariant),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// A labelled metric: eyebrow label, a large value and a muted caption.
class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    this.caption,
  });

  final String label;
  final String value;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow(label),
        const SizedBox(height: 6),
        Text(
          value,
          style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (caption != null) ...[
          const SizedBox(height: 2),
          Text(caption!, style: t.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        ],
      ],
    );
  }
}

/// A coloured status pill with a leading dot, coloured by [verdict].
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.text, required this.verdict});

  final String text;
  final Verdict verdict;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: verdict.bg(scheme),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: verdict.dot(scheme), shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: verdict.fg(scheme),
            ),
          ),
        ],
      ),
    );
  }
}

/// A neutral, pill-shaped tag.
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: scheme.onSurfaceVariant),
            const SizedBox(width: 5),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// A tappable row: leading icon chip, title + body, trailing chevron.
/// Mirrors the `ActionRow` on the native Overview screen.
class ActionRow extends StatelessWidget {
  const ActionRow({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Material(
      color: scheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppShapes.large),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppShapes.large),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppShapes.large),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppShapes.medium),
                  ),
                  child: Icon(icon, size: 20, color: scheme.onPrimaryContainer),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: t.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        body,
                        style: t.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.arrow_forward, size: 18, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Large pass/fail/unknown result banner with an icon, headline and detail.
class VerdictBanner extends StatelessWidget {
  const VerdictBanner({
    super.key,
    required this.verdict,
    required this.title,
    this.detail,
  });

  final Verdict verdict;
  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final icon = switch (verdict) {
      Verdict.pass => Icons.check_circle,
      Verdict.fail => Icons.cancel,
      Verdict.unknown => Icons.help,
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: verdict.bg(scheme),
        borderRadius: BorderRadius.circular(AppShapes.large),
      ),
      child: Row(
        children: [
          Icon(icon, color: verdict.dot(scheme), size: 30),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: t.titleMedium?.copyWith(color: verdict.fg(scheme)),
                ),
                if (detail != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    detail!,
                    style: t.bodySmall?.copyWith(color: verdict.fg(scheme).withValues(alpha: 0.85)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A rounded, aspect-boxed image preview with a dashed empty state.
class ImageCard extends StatelessWidget {
  const ImageCard({super.key, this.bytes, this.label, this.height = 220});

  final Uint8List? bytes;
  final String? label;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppShapes.large),
      child: Container(
        height: height,
        width: double.infinity,
        color: scheme.surfaceContainerHigh,
        child: bytes == null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.image_outlined, size: 34, color: scheme.onSurfaceVariant),
                    if (label != null) ...[
                      const SizedBox(height: 8),
                      Text(label!, style: TextStyle(color: scheme.onSurfaceVariant)),
                    ],
                  ],
                ),
              )
            : Image.memory(bytes!, fit: BoxFit.cover),
      ),
    );
  }
}

/// A single row inside a card: label on the left, value on the right.
class KeyValueRow extends StatelessWidget {
  const KeyValueRow({super.key, required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: t.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
          ),
          const SizedBox(width: 16),
          Text(
            value,
            textAlign: TextAlign.right,
            style: t.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor ?? scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
