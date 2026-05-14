import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class BreathingCircle extends StatefulWidget {
  final double size;
  final Duration duration;

  const BreathingCircle({
    super.key,
    this.size = 200,
    this.duration = const Duration(seconds: 4),
  });

  @override
  State<BreathingCircle> createState() => _BreathingCircleState();
}

class _BreathingCircleState extends State<BreathingCircle> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Outer glow
            Container(
              width: widget.size * _animation.value * 1.5,
              height: widget.size * _animation.value * 1.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.detoxPrimary.withValues(alpha: 0.2),
                    AppColors.detoxPrimary.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
            // Middle ring
            Container(
              width: widget.size * _animation.value * 1.2,
              height: widget.size * _animation.value * 1.2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.detoxPrimary.withValues(alpha: 0.3),
                  width: 2,
                ),
              ),
            ),
            // Core circle
            Container(
              width: widget.size * _animation.value,
              height: widget.size * _animation.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: AppColors.detoxGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.detoxPrimary.withValues(alpha: 0.3),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
