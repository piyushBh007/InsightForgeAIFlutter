import 'package:flutter/material.dart';
import '../../shared/glass_card.dart';
import '../../../core/constants.dart';

class KPICard extends StatelessWidget {
  final String label;
  final double value;
  final String? prefix;
  final String? suffix;
  final double growth;
  final IconData icon;
  final Color iconColor;
  final int fractionDigits;

  const KPICard({
    Key? key,
    required this.label,
    required this.value,
    this.prefix,
    this.suffix,
    required this.growth,
    required this.icon,
    this.iconColor = AppColors.neonCyan,
    this.fractionDigits = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isNegative = growth < 0;

    return GlassCard(
      blur: 15,
      opacity: 0.12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label.toUpperCase(),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: iconColor.withOpacity(0.1),
                  border: Border.all(color: iconColor.withOpacity(0.2)),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Animated Counter value
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: value),
            duration: const Duration(seconds: 1),
            curve: Curves.easeOutCubic,
            builder: (context, val, child) {
              String formattedVal = val.toStringAsFixed(fractionDigits);
              if (fractionDigits == 0) {
                // Add comma separators for large integers
                final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
                formattedVal = formattedVal.replaceAllMapped(reg, (Match m) => '${m[1]},');
              }
              return Text(
                '${prefix ?? ""}$formattedVal${suffix ?? ""}',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
              );
            },
          ),
          
          const SizedBox(height: 8),

          // Percentage Trend Indicator
          Row(
            children: [
              Icon(
                isNegative ? Icons.south_east : Icons.north_east,
                color: isNegative ? AppColors.dangerRed : AppColors.successGreen,
                size: 12,
              ),
              const SizedBox(width: 4),
              Text(
                '${isNegative ? "" : "+"}${growth.toStringAsFixed(1)}%',
                style: TextStyle(
                  color: isNegative ? AppColors.dangerRed : AppColors.successGreen,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'vs last month',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
