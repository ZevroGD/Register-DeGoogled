import 'dart:math' as math;

import 'package:dr/ui/liquid_glass.dart';
import 'package:flutter/material.dart';

/// [showMenu] as liquid glass. The menu grows out of [anchor] without fading:
/// glass inside a half transparent layer cannot see the page and turns black.
Future<T?> showGlassMenu<T>({
  required BuildContext context,
  required Rect anchor,
  required List<PopupMenuEntry<T>> items,
}) {
  final navigator = Navigator.of(context);
  return navigator.push<T>(
    _GlassMenuRoute<T>(
      anchor: anchor,
      items: items,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      barrierLabel: MaterialLocalizations.of(context).menuDismissLabel,
    ),
  );
}

class _GlassMenuRoute<T> extends PopupRoute<T> {
  _GlassMenuRoute({
    required this.anchor,
    required this.items,
    required this.themes,
    required this.barrierLabel,
  });

  /// Where the button is, in the coordinates of the navigator.
  final Rect anchor;
  final List<PopupMenuEntry<T>> items;
  final CapturedThemes themes;

  @override
  final String barrierLabel;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 220);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 120);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final screen = MediaQuery.sizeOf(context);
    final onRight = anchor.center.dx > screen.width / 2;
    return themes.wrap(
      CustomSingleChildLayout(
        delegate: _MenuPosition(
          anchor,
          MediaQuery.paddingOf(context),
          onRight: onRight,
        ),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.7, end: 1).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          ),
          alignment: onRight ? Alignment.topRight : Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 168, maxWidth: 280),
            child: IntrinsicWidth(
              child: LiquidGlass(
                radius: 22,
                child: Material(
                  type: MaterialType.transparency,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: items,
                    ),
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

/// Over the button, kept on the screen.
class _MenuPosition extends SingleChildLayoutDelegate {
  _MenuPosition(this.anchor, this.padding, {required this.onRight});

  final Rect anchor;
  final EdgeInsets padding;
  final bool onRight;

  static const _margin = 8.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(
        Size(
          constraints.maxWidth - 2 * _margin,
          constraints.maxHeight - padding.vertical - 2 * _margin,
        ),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final x = onRight ? anchor.right - childSize.width : anchor.left;
    return Offset(
      math.max(_margin, math.min(x, size.width - childSize.width - _margin)),
      math.max(
        padding.top + _margin,
        math.min(
          anchor.top,
          size.height - padding.bottom - childSize.height - _margin,
        ),
      ),
    );
  }

  @override
  bool shouldRelayout(_MenuPosition old) =>
      anchor != old.anchor || padding != old.padding || onRight != old.onRight;
}
