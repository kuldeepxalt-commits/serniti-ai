import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/glass_card.dart';
import 'zenflow_feed_screen.dart';

class ZenFlowCategoriesScreen extends StatelessWidget {
  const ZenFlowCategoriesScreen({super.key});

  final List<Map<String, dynamic>> categories = const [
    {'name': 'Slime', 'icon': Icons.bubble_chart_rounded, 'color': Color(0xFF81C784)},
    {'name': 'Soap Cutting', 'icon': Icons.content_cut_rounded, 'color': Color(0xFFBA68C8)},
    {'name': 'Paint Mixing', 'icon': Icons.palette_rounded, 'color': Color(0xFFFF8A65)},
    {'name': 'Sand Cutting', 'icon': Icons.hourglass_bottom_rounded, 'color': Color(0xFFFFD54F)},
    {'name': 'ASMR', 'icon': Icons.hearing_rounded, 'color': Color(0xFF4FC3F7)},
    {'name': 'Nature', 'icon': Icons.eco_rounded, 'color': Color(0xFFAED581)},
  ];

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'zenflow_card',
      child: Scaffold(
        backgroundColor: AppColors.darkBackground,
        appBar: AppBar(
          title: Text(
            'ZenFlow',
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topRight,
              radius: 1.5,
              colors: [
                AppColors.primary.withValues(alpha: 0.1),
                Colors.transparent,
              ],
            ),
          ),
          child: GridView.builder(
            padding: const EdgeInsets.all(24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.0,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final Color catColor = category['color'] as Color;
              
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ZenFlowFeedScreen(
                        category: category['name']!.toString().toLowerCase(),
                      ),
                    ),
                  );
                },
                child: GlassCard(
                  borderRadius: 28,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: catColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          category['icon'] as IconData,
                          color: catColor,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        category['name']!.toString(),
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
