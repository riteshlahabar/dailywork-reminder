import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// The one frosted-glass surface in the app.
///
/// Every card goes through this widget rather than repeating BackdropFilter,
/// so the blur radius, fill opacity and highlight stay consistent.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Tokens.s4),
    this.onTap,
    this.blur = 18,
    this.radius = Tokens.rCard,
    this.emphasis = 1,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double blur;
  final double radius;

  /// Scales fill and highlight so one card can be set off from its siblings.
  final double emphasis;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fill = (dark ? Colors.white : Colors.white)
        .withValues(alpha: (dark ? 0.07 : 0.60) * emphasis);
    final highlight = Colors.white.withValues(alpha: dark ? 0.16 : 0.85);
    final border = BorderRadius.circular(radius);

    return ClipRRect(
      borderRadius: border,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: border,
            border: Border.all(color: highlight.withValues(alpha: 0.22)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? 0.32 : 0.08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: border,
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Page background: the gradient every screen sits on.
class GradientScaffold extends StatelessWidget {
  const GradientScaffold({
    super.key,
    required this.child,
    this.appBar,
    this.floatingActionButton,
    this.gradient,
  });

  final Widget child;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: gradient ?? (dark ? Tokens.pageDark : Tokens.pageLight),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: appBar,
        floatingActionButton: floatingActionButton,
        body: SafeArea(child: child),
      ),
    );
  }
}
