import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import 'detox_provider.dart';
import 'widgets/detox_widgets.dart';

class ScrollScoreScreen extends StatelessWidget {
  const ScrollScoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DetoxProvider>(
      builder: (context, detox, child) {
        final score = detox.focusScore;
        final label = detox.focusLabel;
        final factors = detox.focusFactors;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textMain),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: DefaultTabController(
            length: 3,
            child: Column(
              children: [
                TabBar(
                  labelColor: AppColors.detoxPrimary,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.detoxPrimary,
                  indicatorSize: TabBarIndicatorSize.label,
                  labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                  tabs: const [
                    Tab(text: "Today"),
                    Tab(text: "Week"),
                    Tab(text: "Month"),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildReportView(context, detox, score, label, factors, "Today"),
                      _buildReportView(context, detox, score - 5, "Good", factors, "Week"),
                      _buildReportView(context, detox, score - 12, "Fair", factors, "Month"),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReportView(BuildContext context, DetoxProvider detox, int score, String label, Map<String, int> factors, String period) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Text(
            "$period Focus Score",
            style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textMain),
          ),
          const SizedBox(height: 48),
          Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.detoxPrimary.withValues(alpha: 0.05), width: 25),
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.detoxPrimary, width: 10),
                boxShadow: [
                  BoxShadow(color: AppColors.detoxPrimary.withValues(alpha: 0.2), blurRadius: 20, spreadRadius: 5),
                ],
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "$score",
                      style: GoogleFonts.outfit(fontSize: 85, fontWeight: FontWeight.bold, color: AppColors.detoxPrimary, letterSpacing: -2),
                    ),
                    Text(
                      label,
                      style: GoogleFonts.outfit(fontSize: 18, color: AppColors.detoxAccent, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 56),
          _buildRuleDescription(score),
          const SizedBox(height: 32),
          DetoxCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: factors.entries.map((e) {
                Color color;
                if (e.value >= 80) color = AppColors.detoxAccent;
                else if (e.value >= 50) color = AppColors.detoxPrimary;
                else color = AppColors.detoxWarning;
                
                return Column(
                  children: [
                    _buildScoreFactor(e.key, e.value, color),
                    if (e.key != factors.keys.last) const Divider(height: 32, thickness: 0.5),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 40),
          _buildActionTip(score),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildRuleDescription(int score) {
    String text;
    if (score >= 90) text = "Exceptional focus! You're in total control of your digital environment.";
    else if (score >= 70) text = "Good mindful balance. Minor adjustments could improve your clarity.";
    else if (score >= 40) text = "You're slipping into passive consumption. Time for a neural reset.";
    else text = "Dopamine loop detected. Your focus is critically compromised.";

    return Text(
      text,
      textAlign: TextAlign.center,
      style: GoogleFonts.outfit(color: AppColors.textMain, fontSize: 16, height: 1.5, fontWeight: FontWeight.w500),
    );
  }

  Widget _buildActionTip(int score) {
    if (score >= 80) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.detoxPrimary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.detoxPrimary.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline_rounded, color: AppColors.detoxPrimary),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              "Recommendation: Use a Reset Tool to break the continuous scrolling session.",
              style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreFactor(String label, int val, Color color) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textMain)),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: val / 100,
                  minHeight: 8,
                  backgroundColor: color.withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 24),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text("$val%", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: color)),
            Text(_getFactorLevel(val), style: GoogleFonts.outfit(fontSize: 10, color: AppColors.textSecondary)),
          ],
        ),
      ],
    );
  }

  String _getFactorLevel(int val) {
    if (val >= 90) return "Optimal";
    if (val >= 70) return "Fair";
    return "Critical";
  }
}
