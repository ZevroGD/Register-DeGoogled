import 'package:flutter/material.dart';

/// A foldable section of a [CustomScrollView] whose [header] sticks to the top
/// while its [body] scrolls by. The next section pushes it out again.
class PinnedSection extends StatelessWidget {
  const PinnedSection({
    super.key,
    required this.header,
    required this.body,
    required this.open,
    required this.onToggle,
  });

  final Widget header;
  final Widget body;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final side = BorderSide(color: colors.outlineVariant);
    const round = Radius.circular(12);
    BuildContext? start;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Builder(
            builder: (context) {
              start = context;
              return const SizedBox(height: 8);
            },
          ),
        ),
        PinnedHeaderSliver(
          child: Material(
            color: colors.surface,
            shape: RoundedRectangleBorder(
              side: side,
              borderRadius: open
                  ? const BorderRadius.vertical(top: round)
                  : const BorderRadius.all(round),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                // Folding from deep inside goes back to the start first, or
                // the list would end up somewhere further down.
                if (open && start != null) {
                  Scrollable.ensureVisible(
                    start!,
                    alignmentPolicy:
                        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
                  );
                }
                onToggle();
              },
              child: header,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: !open
                ? const SizedBox(width: double.infinity)
                : DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(left: side, right: side, bottom: side),
                    ),
                    child: body,
                  ),
          ),
        ),
      ],
    );
  }
}
