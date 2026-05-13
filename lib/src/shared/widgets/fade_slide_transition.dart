import 'package:flutter/material.dart';

class FadeSlideTransition extends StatelessWidget {
  const FadeSlideTransition({
    required this.child,
    this.delay = Duration.zero,
    super.key,
  });

  final Widget child;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 520 + delay.inMilliseconds),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        final delayed = delay == Duration.zero
            ? value
            : ((value - 0.18) / 0.82).clamp(0.0, 1.0);

        return Opacity(
          opacity: delayed,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - delayed)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
