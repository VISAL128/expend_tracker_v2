// widgets/animations/fade_slide_in.dart

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class FadeSlideIn extends StatelessWidget {
  final Widget child;
  final Duration delay;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
  });

  @override
  Widget build(BuildContext context) => child
      .animate(delay: delay)
      .fadeIn(duration: 400.ms)
      .slideY(begin: 0.2, end: 0, duration: 400.ms, curve: Curves.easeOut);
}
