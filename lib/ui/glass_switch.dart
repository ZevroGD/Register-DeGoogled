import 'dart:async';

import 'package:dr/theme_controller.dart';
import 'package:dr/ui/glass_dialog.dart';
import 'package:dr/ui/liquid_glass.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

/// A [SwitchListTile] whose switch is liquid glass while the glass setting is
/// on. Otherwise it is the usual one.
class GlassSwitchTile extends StatefulWidget {
  const GlassSwitchTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.secondary,
    this.contentPadding,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? secondary;
  final EdgeInsetsGeometry? contentPadding;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  State<GlassSwitchTile> createState() => _GlassSwitchTileState();
}

class _GlassSwitchTileState extends State<GlassSwitchTile> {
  final _switch = GlobalKey<_GlassSwitchState>();

  @override
  Widget build(BuildContext context) {
    final GlassSwitchTile(
      :title,
      :subtitle,
      :secondary,
      :contentPadding,
      :value,
      :onChanged
    ) = widget;
    if (!liquidGlassActive(context)) {
      return SwitchListTile.adaptive(
        title: title,
        subtitle: subtitle,
        secondary: secondary,
        contentPadding: contentPadding,
        value: value,
        onChanged: onChanged == null
            ? null
            : (next) {
                _tick(true);
                onChanged(next);
              },
      );
    }
    final change = onChanged;
    return MergeSemantics(
      child: ListTile(
        title: title,
        subtitle: subtitle,
        leading: secondary,
        contentPadding: contentPadding,
        enabled: change != null,
        onTap: change == null ? null : () => _switch.currentState?._toggle(),
        trailing: GlassSwitch(key: _switch, value: value, onChanged: change),
      ),
    );
  }
}

/// A light vibration when a switch changes.
void _tick(bool changed) {
  if (changed && themeController.extraAnimations) {
    unawaited(HapticFeedback.lightImpact());
  }
}

/// A white pill on a track. While it is held or on its way it lifts into a
/// glass lens that bends the track under it. It follows a dragging finger.
class GlassSwitch extends StatefulWidget {
  const GlassSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  State<GlassSwitch> createState() => _GlassSwitchState();
}

class _GlassSwitchState extends State<GlassSwitch>
    with TickerProviderStateMixin {
  /// How far the knob has to go from off to on.
  static const _travel = 21.0;

  late final _position = AnimationController.unbounded(
    vsync: this,
    value: widget.value ? 1 : 0,
  );
  late final _lift = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
    reverseDuration: const Duration(milliseconds: 240),
  );
  bool _held = false;

  /// Where the knob went before the change behind it was made.
  bool? _pending;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    LiquidGlass.preload();
  }

  @override
  void didUpdateWidget(GlassSwitch old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _timer?.cancel();
      _pending = null;
      _slide(widget.value);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _position.dispose();
    _lift.dispose();
    super.dispose();
  }

  /// Slides first and makes the change once the knob has arrived. Changing a
  /// setting can rebuild enough to stall the frames of the slide.
  void _change(bool next) {
    _tick(next != (_pending ?? widget.value));
    _timer?.cancel();
    _pending = next;
    _slide(next);
    if (next == widget.value) {
      _pending = null;
      return;
    }
    _timer = Timer(const Duration(milliseconds: 300), () {
      widget.onChanged?.call(next);
      // Goes back if the change was not taken.
      _timer = Timer(const Duration(milliseconds: 600), () {
        _pending = null;
        if (widget.value != next) _slide(widget.value);
      });
    });
  }

  void _toggle() => _change(!(_pending ?? widget.value));

  void _hold() {
    _held = true;
    _lift.forward();
  }

  void _release() {
    _held = false;
    if (!_position.isAnimating) _lift.reverse();
  }

  void _slide(bool on) {
    _lift.forward();
    _position
        .animateWith(
      SpringSimulation(
        const SpringDescription(mass: 1, stiffness: 260, damping: 24),
        _position.value,
        on ? 1 : 0,
        0,
        snapToEnd: true,
      ),
    )
        .then((_) {
      if (mounted && !_held) _lift.reverse();
    });
  }

  void _drop(DragEndDetails details) {
    _held = false;
    final speed = details.primaryVelocity ?? 0;
    _change(speed.abs() > 200 ? speed > 0 : _position.value > 0.5);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final change = widget.onChanged;
    final enabled = change != null;
    return Semantics(
      toggled: widget.value,
      enabled: enabled,
      child: GestureDetector(
        onTapDown: enabled ? (_) => _hold() : null,
        onTapUp: enabled ? (_) => _release() : null,
        onTapCancel: enabled ? _release : null,
        onTap: enabled ? _toggle : null,
        // Counts the movement from where the finger came down.
        dragStartBehavior: DragStartBehavior.down,
        onHorizontalDragStart: enabled ? (_) => _hold() : null,
        onHorizontalDragUpdate: enabled
            ? (details) => _position.value =
                (_position.value + details.delta.dx / _travel).clamp(0.0, 1.0)
            : null,
        onHorizontalDragEnd: enabled ? _drop : null,
        onHorizontalDragCancel: enabled ? _release : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.45,
          child: SizedBox(
            width: 68,
            height: 44,
            child: AnimatedBuilder(
              animation: Listenable.merge([_position, _lift]),
              builder: (context, _) {
                final at = _position.value;
                final lens = Curves.easeOut.transform(_lift.value);
                final track = Color.lerp(
                  colors.onSurface.withValues(alpha: 0.22),
                  colors.primary,
                  at.clamp(0.0, 1.0),
                )!;
                final knob = Rect.fromCenter(
                  center: Offset(23.5 + _travel * at, 22),
                  width: 39 + 11 * lens,
                  height: 24 + 10 * lens,
                );
                final radius = knob.height / 2;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 2,
                      top: 8,
                      width: 64,
                      height: 28,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: track,
                          borderRadius: BorderRadius.circular(14),
                          // Keeps the track visible on a light page.
                          border: Border.all(
                            color: colors.onSurface.withValues(alpha: 0.2),
                          ),
                        ),
                      ),
                    ),
                    if (lens > 0.01)
                      Positioned.fromRect(
                        key: const ValueKey('lens'),
                        rect: knob,
                        child: LiquidGlass(
                          radius: radius,
                          lens: true,
                          tint: Colors.white.withValues(alpha: 0.08),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    // The white of the resting knob fades off the lens.
                    Positioned.fromRect(
                      key: const ValueKey('knob'),
                      rect: knob,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 1 - lens),
                            borderRadius: BorderRadius.circular(radius),
                            boxShadow: lens > 0.01
                                ? null
                                : const [
                                    BoxShadow(
                                      color: Color(0x40000000),
                                      blurRadius: 5,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
