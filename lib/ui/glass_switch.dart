import 'dart:math' as math;

import 'package:dr/ui/glass_dialog.dart';
import 'package:dr/ui/liquid_glass.dart';
import 'package:flutter/material.dart';

/// A [SwitchListTile] whose switch is liquid glass while the glass setting is
/// on. Otherwise it is the usual one.
class GlassSwitchTile extends StatelessWidget {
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
  Widget build(BuildContext context) {
    if (!liquidGlassActive(context)) {
      return SwitchListTile.adaptive(
        title: title,
        subtitle: subtitle,
        secondary: secondary,
        contentPadding: contentPadding,
        value: value,
        onChanged: onChanged,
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
        onTap: change == null ? null : () => change(!value),
        trailing: GlassSwitch(value: value, onChanged: change),
      ),
    );
  }
}

/// A solid knob on a glass track. While it is touched or on its way, the knob
/// swells into a lens that bends the track under it.
class GlassSwitch extends StatefulWidget {
  const GlassSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  State<GlassSwitch> createState() => _GlassSwitchState();
}

class _GlassSwitchState extends State<GlassSwitch>
    with TickerProviderStateMixin {
  late final _position = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: widget.value ? 1 : 0,
  );
  late final _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 140),
  );

  @override
  void initState() {
    super.initState();
    LiquidGlass.preload();
  }

  @override
  void didUpdateWidget(GlassSwitch old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _position.animateTo(widget.value ? 1 : 0);
    }
  }

  @override
  void dispose() {
    _position.dispose();
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final change = widget.onChanged;
    return Semantics(
      toggled: widget.value,
      enabled: change != null,
      child: GestureDetector(
        onTapDown: change == null ? null : (_) => _press.forward(),
        onTapUp: (_) => _press.reverse(),
        onTapCancel: _press.reverse,
        onTap: change == null ? null : () => change(!widget.value),
        onHorizontalDragEnd: change == null
            ? null
            : (details) {
                final next = (details.primaryVelocity ?? 0) > 0;
                if (next != widget.value) change(next);
              },
        child: Opacity(
          opacity: change == null ? 0.45 : 1,
          child: SizedBox(
            width: 64,
            height: 44,
            child: AnimatedBuilder(
              animation: Listenable.merge([_position, _press]),
              builder: (context, _) {
                final at = Curves.easeInOutCubic.transform(_position.value);
                // Full while pressed, and a swell in the middle of the way.
                final lens = math.max(
                  _press.value,
                  math.sin(math.pi * _position.value),
                );
                final track = Color.lerp(
                  colors.onSurface.withValues(alpha: 0.22),
                  colors.primary,
                  at,
                )!;
                final width = 34 + 12 * lens;
                final height = 26 + 14 * lens;
                final centre = 20 + 24 * at;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 3,
                      top: 7,
                      width: 58,
                      height: 30,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color.alphaBlend(const Color(0x1F000000), track),
                              track,
                            ],
                          ),
                          // Keeps the glass visible on a light page.
                          border: Border.all(
                            color: colors.onSurface.withValues(alpha: 0.28),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: centre - width / 2,
                      top: 22 - height / 2,
                      width: width,
                      height: height,
                      child: lens < 0.05
                          ? DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(height / 2),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x40000000),
                                    blurRadius: 5,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                            )
                          : LiquidGlass(
                              radius: height / 2,
                              tint: Colors.white.withValues(
                                alpha: 0.95 - 0.8 * math.min(1, lens * 1.6),
                              ),
                              child: const SizedBox.expand(),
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
