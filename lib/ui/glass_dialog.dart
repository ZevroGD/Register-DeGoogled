import 'dart:ui' as ui;

import 'package:dr/theme_controller.dart';
import 'package:dr/ui/liquid_glass.dart';
import 'package:flutter/material.dart';

/// Whether popups are drawn as liquid glass: switched on, supported by the
/// renderer, and nobody asked for high contrast. Otherwise they stay as usual.
bool liquidGlassActive(BuildContext context) =>
    themeController.liquidGlass &&
    ui.ImageFilter.isShaderFilterSupported &&
    !MediaQuery.highContrastOf(context);

/// Glass behind [child] where popups are glass, otherwise only [child].
class GlassPane extends StatelessWidget {
  const GlassPane({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      liquidGlassActive(context) ? LiquidGlass(child: child) : child;
}

/// A [Dialog] that follows the glass switch.
class GlassDialog extends StatelessWidget {
  const GlassDialog({
    super.key,
    required this.child,
    this.insetPadding,
    this.shape,
    this.clipBehavior,
  });

  final Widget child;
  final EdgeInsets? insetPadding;
  final ShapeBorder? shape;
  final Clip? clipBehavior;

  @override
  Widget build(BuildContext context) {
    if (!liquidGlassActive(context)) {
      return Dialog(
        insetPadding: insetPadding,
        shape: shape,
        clipBehavior: clipBehavior,
        child: child,
      );
    }
    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      insetPadding: insetPadding,
      child: LiquidGlass(child: child),
    );
  }
}

/// An [AlertDialog] that follows the glass switch.
class GlassAlertDialog extends StatelessWidget {
  const GlassAlertDialog({
    super.key,
    this.icon,
    this.title,
    this.titlePadding,
    this.content,
    this.actions,
    this.constraints,
    this.scrollable = false,
  });

  final Widget? icon;
  final Widget? title;
  final EdgeInsetsGeometry? titlePadding;
  final Widget? content;
  final List<Widget>? actions;
  final BoxConstraints? constraints;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    if (!liquidGlassActive(context)) {
      return AlertDialog(
        icon: icon,
        title: title,
        titlePadding: titlePadding,
        content: content,
        actions: actions,
        constraints: constraints,
        scrollable: scrollable,
      );
    }
    final theme = Theme.of(context);
    final head = [
      if (icon != null)
        Padding(padding: const EdgeInsets.only(top: 24), child: icon),
      if (title != null)
        Padding(
          padding: titlePadding ?? const EdgeInsets.fromLTRB(24, 24, 24, 0),
          child: DefaultTextStyle(
            style: theme.textTheme.headlineSmall!,
            child: title!,
          ),
        ),
    ];
    final body = content == null
        ? null
        : Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: DefaultTextStyle(
              style: theme.textTheme.bodyMedium!,
              child: content!,
            ),
          );
    return GlassDialog(
      child: ConstrainedBox(
        constraints: constraints ?? const BoxConstraints(minWidth: 280),
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (scrollable)
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [...head, if (body != null) body],
                    ),
                  ),
                )
              else ...[
                ...head,
                if (body != null) Flexible(child: body),
              ],
              if (actions != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: OverflowBar(
                    alignment: MainAxisAlignment.end,
                    spacing: 8,
                    children: actions!,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// [showDialog], except that a glass dialog grows in instead of fading: glass
/// inside a half transparent layer cannot see the page and turns black.
Future<T?> showGlassDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color? barrierColor,
  bool useRootNavigator = true,
}) {
  if (!liquidGlassActive(context)) {
    return showDialog<T>(
      context: context,
      builder: builder,
      barrierDismissible: barrierDismissible,
      barrierColor: barrierColor,
      useRootNavigator: useRootNavigator,
    );
  }
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  return navigator.push<T>(
    _GlassDialogRoute<T>(
      context: context,
      builder: builder,
      barrierDismissible: barrierDismissible,
      barrierColor: barrierColor ?? Colors.black54,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
    ),
  );
}

class _GlassDialogRoute<T> extends DialogRoute<T> {
  _GlassDialogRoute({
    required super.context,
    required super.builder,
    required super.barrierDismissible,
    required super.barrierColor,
    required super.themes,
  });

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      ScaleTransition(
        scale: Tween<double>(begin: 0.9, end: 1).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        ),
        child: child,
      );
}
