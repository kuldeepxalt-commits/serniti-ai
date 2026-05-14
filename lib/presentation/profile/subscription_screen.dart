import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Premium Plans"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
             _buildHeader(),
             const SizedBox(height: 32),
             _buildPlanCard(
               title: "Free Plan",
               price: "₹0",
               features: ["Basic Meditations", "Sleep Sounds (Limited)", "Daily Meditations"],
               isPopular: false,
               onTap: () => Navigator.pop(context),
             ),
             const SizedBox(height: 16),
             _buildPlanCard(
               title: "Monthly Premium",
               price: "₹199 / month",
               features: ["All Meditations", "All Courses", "No Ads", "Offline Downloads"],
               isPopular: true,
               onTap: () {
                 // Trigger in-app purchase
               },
             ),
             const SizedBox(height: 16),
             _buildPlanCard(
               title: "Yearly Premium",
               price: "₹1,499 / year",
               features: ["Everything in Monthly", "Save 40%", "Exclusive Yearly Sessions"],
               isPopular: false,
               onTap: () {
                 // Trigger in-app purchase
               },
             ),
             const SizedBox(height: 48),
             _buildVipFeatures(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        const Icon(Icons.stars, size: 64, color: AppColors.primary),
        const SizedBox(height: 16),
        Text(
          "Unleash Full Serenity",
          style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textMain),
        ),
        const SizedBox(height: 8),
        const Text(
          "Join 10,000+ users finding their inner peace with Premium.",
          style: TextStyle(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildPlanCard({
    required String title,
    required String price,
    required List<String> features,
    required bool isPopular,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: isPopular ? Border.all(color: AppColors.primary, width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isPopular)
            Align(
              alignment: Alignment.topRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
                child: const Text("Best Seller", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ),
          Text(title, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textMain)),
          const SizedBox(height: 8),
          Text(price, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary)),
          const SizedBox(height: 20),
          ...features.map((f) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                const Icon(Icons.check_circle, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(f, style: const TextStyle(color: AppColors.textMain)),
              ],
            ),
          )).toList(),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: onTap,
            style: isPopular ? null : ElevatedButton.styleFrom(backgroundColor: Colors.grey.shade100, foregroundColor: AppColors.textMain),
            child: const Text("Choose Plan"),
          ),
        ],
      ),
    );
  }
  
  Widget _buildVipFeatures() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
          _buildTinyFeature(Icons.lock_open, "Safe Pay"),
          _buildTinyFeature(Icons.history, "Anytime Cancel"),
          _buildTinyFeature(Icons.headset, "24/7 Support"),
      ],
    );
  }
  
  Widget _buildTinyFeature(IconData icon, String label) {
    return Column(
      children: [
         Icon(icon, size: 24, color: Colors.grey),
         const SizedBox(height: 4),
         Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}
