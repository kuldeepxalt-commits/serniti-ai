import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';

class DetoxCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final List<Color>? gradientColors;
  final double borderRadius;

  const DetoxCard({
    super.key,
    required this.child,
    this.padding,
    this.gradientColors,
    this.borderRadius = 32,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: gradientColors != null
            ? LinearGradient(
                colors: gradientColors!,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: gradientColors == null ? Theme.of(context).cardColor : null,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: (gradientColors?.first ?? Colors.black).withValues(alpha: Theme.of(context).brightness == Brightness.light ? 0.05 : 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class DetoxProgressBar extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final int currentMinutes;
  final int limitMinutes;

  const DetoxProgressBar({
    super.key,
    required this.progress,
    required this.currentMinutes,
    required this.limitMinutes,
  });

  Color _getStatusColor() {
    if (progress < 0.7) return AppColors.success;
    if (progress < 1.0) return AppColors.detoxWarning;
    return AppColors.detoxDanger;
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor();
    return Column(
      children: [
        Stack(
          children: [
            Container(
              height: 12,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            FractionallySizedBox(
              widthFactor: progress.clamp(0.0, 1.0),
              child: Container(
                height: 12,
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: statusColor.withValues(alpha: 0.3),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Daily Limit",
              style: GoogleFonts.outfit(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            Text(
              "$limitMinutes minutes",
              style: GoogleFonts.outfit(
                color: Theme.of(context).textTheme.bodyLarge?.color,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class DetoxSlider extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;

  const DetoxSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 15,
    this.max = 60,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.detoxPrimary,
            inactiveTrackColor: AppColors.detoxPrimary.withValues(alpha: 0.1),
            thumbColor: Theme.of(context).colorScheme.surface,
            overlayColor: AppColors.detoxPrimary.withValues(alpha: 0.2),
            trackHeight: 8,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("${min.toInt()} min", style: GoogleFonts.outfit(color: AppColors.textSecondary)),
              Text("${max.toInt()} min", style: GoogleFonts.outfit(color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }
}

class MentalEnergyGauge extends StatelessWidget {
  final double energy; // 0.0 to 1.0

  const MentalEnergyGauge({super.key, required this.energy});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Mental Energy",
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textMain,
              ),
            ),
            Text(
              "${(energy * 100).toInt()}%",
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.detoxPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: 16,
          decoration: BoxDecoration(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              int totalBlocks = 12;
              int activeBlocks = (energy * totalBlocks).round();
              return Row(
                children: List.generate(totalBlocks, (index) {
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: index < activeBlocks
                            ? AppColors.detoxPrimary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ),
      ],
    );
  }
}
