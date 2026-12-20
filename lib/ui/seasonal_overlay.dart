// Copyright (C) 2021 Michael Debertol
//
// This file is part of digitales_register.
//
// digitales_register is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// digitales_register is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with digitales_register.  If not, see <http://www.gnu.org/licenses/>.

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// How long the snow takes for one loop. Every flake falls and sways a whole
/// number of times per loop, so the loop has no seam.
const _loop = Duration(seconds: 90);

/// Decorations that fall over the dashboard for a few weeks around a holiday.
/// Only snow so far, from the start of December to Epiphany. It is faint, takes
/// no touches, and stays away when the phone has animations turned off.
class SeasonalOverlay extends StatefulWidget {
  const SeasonalOverlay({super.key, required this.child});

  final Widget child;

  /// Tests turn the decoration off: an animation that never ends keeps
  /// `pumpAndSettle` from settling.
  static bool enabled = true;

  /// What the overlay takes as today.
  static DateTime Function() clock = DateTime.now;

  /// Whether snow falls on [now].
  static bool isWinter(DateTime now) =>
      now.month == 12 || (now.month == 1 && now.day <= 6);

  @override
  State<SeasonalOverlay> createState() => _SeasonalOverlayState();
}

class _SeasonalOverlayState extends State<SeasonalOverlay>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (SeasonalOverlay.enabled &&
        SeasonalOverlay.isWinter(
          SeasonalOverlay.clock(),
        )) {
      _controller = AnimationController(vsync: this, duration: _loop);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = _controller;
    if (controller == null) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.stop();
    } else if (!controller.isAnimating) {
      controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return widget.child;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        if (!MediaQuery.disableAnimationsOf(context))
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _SnowPainter(
                      controller,
                      dark ? Colors.white : const Color(0xFF8FA3B5),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Flake {
  const _Flake({
    required this.x,
    required this.phase,
    required this.fallCycles,
    required this.swayCycles,
    required this.spinCycles,
    required this.sway,
    required this.radius,
    required this.opacity,
    required this.blurred,
  });

  final double x;
  final double phase;
  final int fallCycles;
  final int swayCycles;
  final int spinCycles;
  final double sway;
  final double radius;
  final double opacity;
  final bool blurred;
}

class _SnowPainter extends CustomPainter {
  _SnowPainter(this.controller, this.color) : super(repaint: controller);

  final AnimationController controller;
  final Color color;

  static final List<_Flake> _flakes = _makeFlakes();

  static List<_Flake> _makeFlakes() {
    final random = math.Random(24);
    return List.generate(38, (_) {
      final radius = 1.2 + random.nextDouble() * 3.8;
      return _Flake(
        x: random.nextDouble(),
        phase: random.nextDouble(),
        fallCycles: 5 + random.nextInt(4),
        swayCycles: 9 + random.nextInt(6),
        spinCycles: 1 + random.nextInt(3),
        sway: 6 + random.nextDouble() * 16,
        radius: radius,
        opacity: 0.14 + random.nextDouble() * 0.36,
        blurred: radius < 3.2 && random.nextInt(3) == 0,
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = controller.value;
    final dot = Paint();
    final soft = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6);
    final arm = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1;
    for (final flake in _flakes) {
      final fall = (flake.phase + t * flake.fallCycles) % 1;
      final y = fall * (size.height + 24) - 12;
      final x = flake.x * size.width +
          math.sin((flake.phase + t * flake.swayCycles) * 2 * math.pi) *
              flake.sway;
      final faded = color.withValues(alpha: flake.opacity);
      if (flake.radius < 2.4) {
        final paint = flake.blurred ? soft : dot;
        paint.color = faded;
        canvas.drawCircle(Offset(x, y), flake.radius, paint);
      } else {
        arm.color = faded;
        canvas
          ..save()
          ..translate(x, y)
          ..rotate((flake.phase + t * flake.spinCycles) * 2 * math.pi);
        for (var i = 0; i < 3; i++) {
          canvas
            ..drawLine(Offset(-flake.radius, 0), Offset(flake.radius, 0), arm)
            ..rotate(math.pi / 3);
        }
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_SnowPainter oldDelegate) => oldDelegate.color != color;
}
