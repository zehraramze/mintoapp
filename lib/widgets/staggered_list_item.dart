import 'package:flutter/material.dart';

/// A small helper for staggered list entrance animations.
class StaggeredListItem extends StatelessWidget {
  const StaggeredListItem({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final delay = Duration(milliseconds: 40 * index);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, value, c) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 14),
            child: c,
          ),
        );
      },
      child: DelayedDisplay(delay: delay, child: child),
    );
  }
}

class DelayedDisplay extends StatefulWidget {
  const DelayedDisplay({super.key, required this.delay, required this.child});

  final Duration delay;
  final Widget child;

  @override
  State<DelayedDisplay> createState() => _DelayedDisplayState();
}

class _DelayedDisplayState extends State<DelayedDisplay> {
  bool _show = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(widget.delay).then((_) {
        if (mounted) setState(() => _show = true);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 10),
      child: _show ? widget.child : const SizedBox.shrink(),
    );
  }
}
