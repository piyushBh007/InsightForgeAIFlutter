import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/constants.dart';

class GlassCard extends StatefulWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final List<BoxShadow>? glowEffects;
  final Color? borderColor;
  final LinearGradient? borderGradient;
  final bool animateOnHover;

  const GlassCard({
    Key? key,
    required this.child,
    this.blur = 15.0,
    this.opacity = 0.12,
    this.borderRadius = 16.0,
    this.padding = const EdgeInsets.all(20.0),
    this.glowEffects,
    this.borderColor,
    this.borderGradient,
    this.animateOnHover = true,
  }) : super(key: key);

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.015).animate(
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
    Widget cardContent = ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: widget.blur, sigmaY: widget.blur),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              colors: [
                AppColors.backgroundSurface.withOpacity(widget.opacity),
                AppColors.backgroundObsidian.withOpacity(widget.opacity * 0.5),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: widget.padding,
            child: widget.child,
          ),
        ),
      ),
    );

    // Apply glowing border and background depth
    Widget animatedCard = MouseRegion(
      onEnter: (_) {
        if (widget.animateOnHover) {
          setState(() => _isHovered = true);
          _controller.forward();
        }
      },
      onExit: (_) {
        if (widget.animateOnHover) {
          setState(() => _isHovered = false);
          _controller.reverse();
        }
      },
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: widget.glowEffects ??
                (_isHovered
                    ? [
                        BoxShadow(
                          color: AppColors.neonCyan.withOpacity(0.08),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                        BoxShadow(
                          color: AppColors.electricBlue.withOpacity(0.08),
                          blurRadius: 30,
                          spreadRadius: -2,
                        )
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 10),
                        )
                      ]),
          ),
          child: CustomPaint(
            painter: GlassBorderPainter(
              borderRadius: widget.borderRadius,
              borderGradient: widget.borderGradient ??
                  (_isHovered
                      ? const LinearGradient(
                          colors: [AppColors.neonCyan, AppColors.neonPink],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : AppColors.borderGradient),
              strokeWidth: _isHovered ? 1.5 : 1.0,
            ),
            child: cardContent,
          ),
        ),
      ),
    );

    return animatedCard;
  }
}

class GlassBorderPainter extends CustomPainter {
  final double borderRadius;
  final LinearGradient borderGradient;
  final double strokeWidth;

  GlassBorderPainter({
    required this.borderRadius,
    required this.borderGradient,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final RRect rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(borderRadius),
    );

    final Paint paint = Paint()
      ..shader = borderGradient.createShader(rect)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant GlassBorderPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.borderGradient != borderGradient ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
