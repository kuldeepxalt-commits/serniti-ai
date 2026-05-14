import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';

class DailyRoutineWidget extends StatelessWidget {
  const DailyRoutineWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _buildRoutineItem(context, "Morning", "5 min breathing", Icons.wb_sunny_rounded, const Color(0xFFF39C12)),
          const SizedBox(width: 16),
          _buildRoutineItem(context, "Afternoon", "2 min reset", Icons.wb_cloudy_rounded, const Color(0xFF3498DB)),
          const SizedBox(width: 16),
          _buildRoutineItem(context, "Night", "Sleep session", Icons.nights_stay_rounded, const Color(0xFF2C3E50)),
        ],
      ),
    );
  }

  Widget _buildRoutineItem(BuildContext context, String time, String task, IconData icon, Color color) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(28),
        boxShadow: Theme.of(context).brightness == Brightness.light ? AppColors.premiumShadow : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 16),
          Text(
            time, 
            style: GoogleFonts.outfit(
              fontSize: 18, 
              fontWeight: FontWeight.bold, 
              color: Theme.of(context).textTheme.titleLarge?.color
            )
          ),
          const SizedBox(height: 4),
          Text(
            task, 
            style: GoogleFonts.outfit(
              color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.7), 
              fontSize: 13,
              fontWeight: FontWeight.w400,
            )
          ),
        ],
      ),
    );
  }
}
