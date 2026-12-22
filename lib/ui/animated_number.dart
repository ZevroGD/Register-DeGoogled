import 'package:flutter/material.dart';

/// A number that counts to its new value instead of jumping, and pulses green
/// when it goes up or red when it goes down.
class AnimatedNumber extends StatefulWidget {
  const AnimatedNumber(this.value, {super.key, this.style, this.format});

  final double? value;
  final TextStyle? style;
  final String Function(String number)? format;

  @override
  State<AnimatedNumber> createState() => _AnimatedNumberState();
}

class _AnimatedNumberState extends State<AnimatedNumber>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: 1,
  );
  late double _from = widget.value ?? 0;
  late double _to = _from;
  Color _pulse = Colors.transparent;

  double get _shown =>
      _from + (_to - _from) * Curves.decelerate.transform(_controller.value);

  @override
  void didUpdateWidget(AnimatedNumber old) {
    super.didUpdateWidget(old);
    final value = widget.value;
    if (value == old.value || value == null) return;
    // From what is on screen now, also in the middle of a count.
    _from = old.value == null ? value : _shown;
    _to = value;
    _pulse = _to > _from ? const Color(0xFF43A047) : const Color(0xFFEF5350);
    if ((_to - _from).abs() < 0.005 ||
        MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style ?? DefaultTextStyle.of(context).style;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final number = widget.value == null ? '/' : _shown.toStringAsFixed(2);
        return Text(
          widget.format?.call(number) ?? number,
          style: _controller.isAnimating
              ? style.copyWith(
                  color: Color.lerp(_pulse, style.color, _controller.value),
                )
              : style,
        );
      },
    );
  }
}
