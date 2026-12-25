import 'package:dr/theme_controller.dart';
import 'package:flutter/material.dart';

/// The big title at the top of a list, which scrolls away with it.
class LargeTitle extends StatelessWidget {
  const LargeTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    // Rebuilds with the theme, which changes along with the setting.
    final style = Theme.of(context).textTheme.headlineLarge;
    if (!themeController.extraAnimations) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Text(text, style: style?.copyWith(fontWeight: FontWeight.bold)),
    );
  }
}

/// The app bar title over a [LargeTitle]. Fades in once that is scrolled away.
class FadingTitle extends StatefulWidget {
  const FadingTitle(this.text, {super.key});

  final String text;

  @override
  State<FadingTitle> createState() => _FadingTitleState();
}

class _FadingTitleState extends State<FadingTitle> {
  ScrollNotificationObserverState? _observer;
  bool _scrolled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _observer?.removeListener(_onScroll);
    _observer = ScrollNotificationObserver.maybeOf(context);
    _observer?.addListener(_onScroll);
  }

  @override
  void dispose() {
    _observer?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll(ScrollNotification notification) {
    if (notification is! ScrollUpdateNotification ||
        notification.depth != 0 ||
        notification.metrics.axis != Axis.vertical) {
      return;
    }
    final scrolled = notification.metrics.extentBefore > 40;
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final shown = _scrolled || !themeController.extraAnimations;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: shown ? Text(widget.text) : const SizedBox.shrink(),
    );
  }
}
