import 'package:flutter/material.dart';

class LikeAnimation extends StatefulWidget {
  final Widget child;
  final bool isAnimating; // triggers animation
  final bool smallLike; // temporary pop animation
  final Duration duration;
  final VoidCallback? onEnd;

  const LikeAnimation({
    super.key,
    required this.child,
    this.isAnimating = false,
    this.smallLike = false,
    this.duration = const Duration(milliseconds: 150),
    this.onEnd,
  });

  @override
  State<LikeAnimation> createState() => _LikeAnimationState();
}

class _LikeAnimationState extends State<LikeAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> scale;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.duration.inMilliseconds ~/ 2),
    );

    scale = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOut));

    if (widget.isAnimating) {
      startAnimation();
    }
  }

  @override
  void didUpdateWidget(covariant LikeAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isAnimating && !oldWidget.isAnimating) {
      startAnimation();
    }
  }

  Future<void> startAnimation() async {
    await controller.forward();
    if (widget.smallLike) {
      await controller.reverse();
    }

    if (widget.onEnd != null) {
      widget.onEnd!();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: scale, child: widget.child);
  }
}
