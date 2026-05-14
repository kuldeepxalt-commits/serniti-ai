import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';

class MoodTrackerWidget extends StatefulWidget {
  const MoodTrackerWidget({super.key});

  @override
  State<MoodTrackerWidget> createState() => _MoodTrackerWidgetState();
}

class _MoodTrackerWidgetState extends State<MoodTrackerWidget> {
  String? _selectedMood;

  final List<Map<String, String>> moods = const [
    {'label': 'Happy', 'emoji': '😊', 'color': '0xFF81C784'},
    {'label': 'Calm', 'emoji': '😌', 'color': '0xFF4DB6AC'},
    {'label': 'Neutral', 'emoji': '😐', 'color': '0xFF90A4AE'},
    {'label': 'Sad', 'emoji': '😔', 'color': '0xFF64B5F6'},
    {'label': 'Stressed', 'emoji': '😣', 'color': '0xFFFF8A65'},
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: moods.map((m) {
          bool isSelected = _selectedMood == m['label'];
          return GestureDetector(
            onTap: () => setState(() => _selectedMood = m['label']),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(right: 12, bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: isSelected ? Color(int.parse(m['color']!)).withValues(alpha: 0.15) : Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: isSelected || Theme.of(context).brightness == Brightness.dark ? [] : AppColors.premiumShadow,
                border: Border.all(
                  color: isSelected ? Color(int.parse(m['color']!)) : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    m['emoji']!,
                    style: const TextStyle(fontSize: 28),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    m['label']!,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? Color(int.parse(m['color']!)) : Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
