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

import 'package:dr/theme_controller.dart';
import 'package:dr/ui/seasonal_overlay.dart';
import 'package:flutter/material.dart';

/// An effect for a festive day. New Year's fireworks go on for as long as the
/// day lasts, the others play once per app launch.
enum Festivity {
  newYear(Duration(seconds: 15)),
  carnival(Duration(seconds: 6)),
  halloween(Duration(seconds: 7));

  const Festivity(this.duration);

  final Duration duration;
}

/// Easter Sunday of [year] (Gregorian computus).
DateTime easterSunday(int year) {
  final a = year % 19;
  final b = year ~/ 100;
  final c = year % 100;
  final h = (19 * a + b - b ~/ 4 - (b - (b + 8) ~/ 25 + 1) ~/ 3 + 15) % 30;
  final l = (32 + 2 * (b % 4) + 2 * (c ~/ 4) - h - c % 4) % 7;
  final m = (a + 11 * h + 22 * l) ~/ 451;
  final n = h + l - 7 * m + 114;
  return DateTime.utc(year, n ~/ 31, n % 31 + 1);
}

/// What is celebrated on [now], if anything.
Festivity? festivityOn(DateTime now) {
  if ((now.month == 12 && now.day == 31) || (now.month == 1 && now.day == 1)) {
    return Festivity.newYear;
  }
  if (now.month == 10 && now.day == 31) return Festivity.halloween;
  // Unsinniger Donnerstag to Shrove Tuesday.
  final beforeEaster = easterSunday(now.year)
      .difference(DateTime.utc(now.year, now.month, now.day))
      .inDays;
  if (beforeEaster >= 47 && beforeEaster <= 52) return Festivity.carnival;
  return null;
}

/// Plays the effect of the day over [child]. It takes no touches and follows
/// the switch and the animation setting of the snow.
class FestiveBurst extends StatefulWidget {
  const FestiveBurst({super.key, required this.child});

  final Widget child;

  /// What was already played since the app started.
  static final Set<Festivity> played = {};

  @override
  State<FestiveBurst> createState() => _FestiveBurstState();
}

class _FestiveBurstState extends State<FestiveBurst>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Festivity? _festivity;

  @override
  void initState() {
    super.initState();
    themeController.addListener(_followSwitch);
  }

  /// An endless show has to stop when the switch is turned off.
  void _followSwitch() {
    if (_festivity != Festivity.newYear) return;
    if (themeController.seasonalDecorations) {
      _controller?.repeat();
    } else {
      _controller?.stop();
    }
    setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null ||
        !SeasonalOverlay.enabled ||
        !themeController.seasonalDecorations ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    final festivity = festivityOn(SeasonalOverlay.clock());
    if (festivity == null) return;
    final endless = festivity == Festivity.newYear;
    if (!endless && !FestiveBurst.played.add(festivity)) return;
    _festivity = festivity;
    final controller = _controller =
        AnimationController(vsync: this, duration: festivity.duration);
    if (endless) {
      controller.repeat();
    } else {
      controller.forward().whenComplete(() {
        if (mounted) setState(() => _festivity = null);
      });
    }
  }

  @override
  void dispose() {
    themeController.removeListener(_followSwitch);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final festivity = _festivity;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        if (festivity != null && themeController.seasonalDecorations)
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: CustomPaint(
                    key: const Key('festive-burst'),
                    painter: _BurstPainter(
                      _controller!,
                      festivity,
                      Theme.of(context).brightness == Brightness.dark,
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

const _colors = [
  Color(0xFFE8A317),
  Color(0xFFE5484D),
  Color(0xFF3E9B5F),
  Color(0xFF3B82C4),
  Color(0xFF9B59B6),
];

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.controller, this.festivity, this.dark)
      : super(repaint: controller);

  final AnimationController controller;
  final Festivity festivity;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final t = controller.value;
    switch (festivity) {
      case Festivity.newYear:
        _fireworks(canvas, size, t);
      case Festivity.carnival:
        _confetti(canvas, size, t);
      case Festivity.halloween:
        _bat(canvas, size, t);
    }
  }

  void _fireworks(Canvas canvas, Size size, double t) {
    final random = math.Random(31);
    final paint = Paint()..strokeCap = StrokeCap.round;
    const bursts = 24;
    // How long one rocket lasts, as a part of one round of the loop.
    const life = 0.13;
    for (var burst = 0; burst < bursts; burst++) {
      final centre = Offset(
        size.width * (0.15 + random.nextDouble() * 0.7),
        size.height * (0.1 + random.nextDouble() * 0.35),
      );
      final reach = 60 + random.nextDouble() * 60;
      // Each rocket has its own window; the last one ends with the show.
      // Wraps around, so the loop has no gap.
      final age = ((t - burst / bursts) % 1.0) / life;
      if (age <= 0 || age >= 1) continue;
      final spread = Curves.easeOutCubic.transform(age);
      final fall = Offset(0, 50 * age * age);
      paint
        ..color =
            _colors[burst % _colors.length].withValues(alpha: 0.8 * (1 - age))
        ..strokeWidth = 2.5;
      for (var i = 0; i < 28; i++) {
        final angle = i * math.pi * 2 / 28;
        final direction = Offset(math.cos(angle), math.sin(angle)) *
            (reach * (i.isEven ? 1 : 0.65));
        canvas.drawLine(
          centre + direction * (spread * 0.82) + fall,
          centre + direction * spread + fall,
          paint,
        );
      }
    }
  }

  void _confetti(Canvas canvas, Size size, double t) {
    final random = math.Random(11);
    final paint = Paint();
    for (var i = 0; i < 70; i++) {
      final x = random.nextDouble() * size.width;
      final delay = random.nextDouble() * 0.4;
      final spin = 3 + random.nextDouble() * 6;
      final fall = (t - delay) / 0.6;
      if (fall <= 0 || fall >= 1) continue;
      paint.color = _colors[i % _colors.length].withValues(alpha: 0.75);
      canvas
        ..save()
        ..translate(
          x + math.sin(fall * spin) * 18,
          fall * (size.height + 20) - 10,
        )
        ..rotate(fall * spin * 2)
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: 7,
            height: 4 * math.cos(fall * spin * 3).abs() + 1,
          ),
          paint,
        )
        ..restore();
    }
  }

  void _bat(Canvas canvas, Size size, double t) {
    final flap = math.sin(t * math.pi * 36) * 9;
    canvas
      ..save()
      ..translate(
        -40 + t * (size.width + 80),
        size.height * 0.14 + math.sin(t * math.pi * 5) * 30,
      );
    final wings = Path()..moveTo(0, -4);
    for (final side in [1.0, -1.0]) {
      wings
        ..moveTo(0, -4)
        ..quadraticBezierTo(side * 12, -12 - flap, side * 26, -4 - flap)
        ..quadraticBezierTo(side * 18, -2, side * 16, 5 - flap / 2)
        ..quadraticBezierTo(side * 9, 0, 0, 6)
        ..close();
    }
    final paint = Paint()
      ..color = (dark ? const Color(0xFFB9A7D9) : const Color(0xFF2E2440))
          .withValues(alpha: 0.75);
    canvas
      ..drawPath(wings, paint)
      ..drawOval(
        Rect.fromCenter(center: Offset.zero, width: 8, height: 13),
        paint,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_BurstPainter oldDelegate) =>
      oldDelegate.festivity != festivity || oldDelegate.dark != dark;
}
