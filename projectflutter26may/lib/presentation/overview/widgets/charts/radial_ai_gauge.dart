import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/constants.dart';

class RadialAIGauge extends StatefulWidget {
  final double score;

  const RadialAIGauge({Key? key, required this.score}) : super(key: key);

  @override
  State<RadialAIGauge> createState() => _RadialAIGaugeState();
}

class _RadialAIGaugeState extends State<RadialAIGauge> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animation = Tween<double>(begin: 0.0, end: widget.score).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant RadialAIGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.score != widget.score) {
      _animation = Tween<double>(begin: _animation.value, end: widget.score).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller.reset();
      _controller.forward();
    }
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
            Container(
              width: 140,
              height: 140,
              child: CustomPaint(
                painter: RadialGaugePainter(
                  value: _animation.value,
                  maxValue: 100.0,
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${_animation.value.toStringAsFixed(1)}%',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontSize: 22,
                        color: AppColors.neonCyan,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  'STABILITY',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontSize: 9,
                        letterSpacing: 1.2,
                        color: AppColors.textMuted,
                      ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class RadialGaugePainter extends CustomPainter {
  final double value;
  final double maxValue;

  RadialGaugePainter({required this.value, required this.maxValue});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2) - 8.0;

    // 1. Draw outer glowing outline arc (semi-transparent)
    final backgroundPaint = Paint()
      ..color = AppColors.neonCyan.withOpacity(0.08)
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, backgroundPaint);

    // 2. Draw progress sweep gradient arc
    final sweepAngle = (value / maxValue) * 2 * pi;
    final progressPaint = Paint()
      ..shader = const SweepGradient(
        colors: [AppColors.electricBlue, AppColors.neonCyan, AppColors.neonPink],
        stops: [0.0, 0.6, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8.0
      ..style = PaintingStyle.stroke;

    // Standard start is -pi/2 (top vertex)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );

    // 3. Draw cyber neon dial tick marks
    final tickPaint = Paint()
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 36; i++) {
      double angle = (i * 10) * pi / 180;
      double tickLength = i % 3 == 0 ? 6.0 : 3.0;
      
      tickPaint.color = i * 10 / 360 * 100 <= value
          ? AppColors.neonCyan.withOpacity(0.4)
          : AppColors.textMuted.withOpacity(0.1);

      Offset tickStart = Offset(
        center.dx + (radius - 12) * cos(angle),
        center.dy + (radius - 12) * sin(angle),
      );
      Offset tickEnd = Offset(
        center.dx + (radius - 12 - tickLength) * cos(angle),
        center.dy + (radius - 12 - tickLength) * sin(angle),
      );

      canvas.drawLine(tickStart, tickEnd, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant RadialGaugePainter oldDelegate) {
    return oldDelegate.value != value || oldDelegate.maxValue != maxValue;
  }
}
