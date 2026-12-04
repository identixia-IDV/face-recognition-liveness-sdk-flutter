import 'package:flutter/material.dart';

import '../app/theme.dart';

/// A top-level (tab) screen: a large inline header — optional eyebrow, a
/// headline title and an optional subtitle — followed by scrolling content.
/// Mirrors `ScrollScreen` in the native app. Content children are laid out
/// with the standard horizontal gutter and 14px vertical spacing; wrap a
/// child in [NoGutter] to let it bleed to the screen edges.
class ScrollScreen extends StatelessWidget {
  const ScrollScreen({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    required this.children,
    this.leading,
    this.spacing = 14,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final List<Widget> children;

  /// Optional widget rendered above the header (e.g. a logo).
  final Widget? leading;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: EdgeInsets.fromLTRB(0, 16, 0, 28 + MediaQuery.of(context).padding.bottom),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: FaceSdkTheme.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (leading != null) ...[leading!, const SizedBox(height: 16)],
              if (eyebrow != null) ...[
                Text(
                  eyebrow!.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Text(title, style: t.headlineMedium),
              if (subtitle != null) ...[
                const SizedBox(height: 10),
                Text(
                  subtitle!,
                  style: t.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),
        for (final child in children) ...[
          _gutter(child),
          SizedBox(height: spacing),
        ],
      ],
    );
  }

  Widget _gutter(Widget child) {
    if (child is NoGutter) return child.child;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: FaceSdkTheme.gutter),
      child: child,
    );
  }
}

/// Marker wrapper: a [ScrollScreen] child wrapped in this bleeds past the
/// horizontal gutter (full-bleed rows, carousels, etc.).
class NoGutter extends StatelessWidget {
  const NoGutter({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => child;
}

/// A pushed sub-screen with a back-navigation app bar and a scrolling,
/// guttered body. Mirrors the native `ScreenScaffold`.
class DetailScaffold extends StatelessWidget {
  const DetailScaffold({
    super.key,
    required this.title,
    required this.children,
    this.actions,
    this.subtitle,
    this.bottomBar,
    this.spacing = 14,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final List<Widget>? actions;
  final Widget? bottomBar;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: actions,
      ),
      bottomNavigationBar: bottomBar == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    FaceSdkTheme.gutter, 10, FaceSdkTheme.gutter, 12),
                child: bottomBar,
              ),
            ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
            FaceSdkTheme.gutter, 8, FaceSdkTheme.gutter, 28 + MediaQuery.of(context).padding.bottom),
        children: [
          if (subtitle != null) ...[
            Text(
              subtitle!,
              style: t.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
            ),
            const SizedBox(height: 18),
          ],
          for (final child in children) ...[child, SizedBox(height: spacing)],
        ],
      ),
    );
  }
}
