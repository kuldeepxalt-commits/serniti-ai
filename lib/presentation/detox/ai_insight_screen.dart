import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import '../../core/theme/app_design_system.dart';
import '../../core/constants/app_colors.dart';
import '../detox/detox_provider.dart';
import 'widgets/detox_widgets.dart';

class DetoxAIInsightScreen extends StatefulWidget {
  const DetoxAIInsightScreen({super.key});

  @override
  State<DetoxAIInsightScreen> createState() => _DetoxAIInsightScreenState();
}

class _DetoxAIInsightScreenState extends State<DetoxAIInsightScreen> {
  Map<String, dynamic>? _analysisResult;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Load existing insight from provider if available
    final detox = context.read<DetoxProvider>();
    if (detox.latestInsight != null) {
      _analysisResult = detox.latestInsight;
    }
  }

  Future<void> _runAnalysis() async {
    final detox = context.read<DetoxProvider>();
    try {
      if (detox.todayUsage == null) {
        throw Exception("No usage data available to analyze. Please ensure detox mode is active.");
      }
      await detox.runAIAnalysis();
    } catch (e) {
      setState(() {
        _error = e.toString().contains('GEMINI_API_KEY') 
            ? "Gemini API key is not configured. Please add it to your .env file."
            : "Failed to analyze data: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final detox = context.watch<DetoxProvider>();
    final isLoading = detox.isAnalyzing;
    final analysisResult = detox.latestInsight;
    final aiError = detox.aiError;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textMain),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Your Wellness Guide",
          style: AppDesignSystem.h3(context),
        ),
      ),
      body: isLoading 
        ? _buildLoadingState()
        : (analysisResult != null || aiError != null)
          ? (aiError != null ? _buildErrorState(aiError) : _buildResultsState(analysisResult!))
          : _buildInitialState(),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.network(
              'https://assets9.lottiefiles.com/packages/lf20_96bovdur.json', // Brain scanning animation
              height: 200,
              errorBuilder: (_, __, ___) => const Icon(Icons.psychology_rounded, size: 100, color: AppColors.detoxPrimary),
            ),
            const SizedBox(height: 32),
            Text(
              "Gathering Digital Data...",
              style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textMain),
            ),
            const SizedBox(height: 16),
            Text(
              "Gemini is analyzing your usage patterns, sleep cycles, and mental fatigue levels.",
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.detoxPrimary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_awesome_rounded, size: 80, color: AppColors.detoxPrimary),
          ),
          const SizedBox(height: 32),
          Text(
            "Deep AI Analysis",
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textMain),
          ),
          const SizedBox(height: 16),
          Text(
            "Let Gemini analyze your entire week's digital behavior to provide personalized sleep and wellness recommendations.",
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 16, height: 1.5),
          ),
          if (_error != null) ...[
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
              child: Text(_error!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ),
          ],
          const SizedBox(height: 48),
          GestureDetector(
            onTap: _runAnalysis,
            child: Container(
              width: double.infinity,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.detoxPrimary,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: AppColors.detoxPrimary.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 10)),
                ],
              ),
              child: Center(
                child: Text(
                  "Analyze My Wellbeing",
                  style: GoogleFonts.outfit(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.red, size: 64),
            const SizedBox(height: 24),
            Text("Analysis Error", style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textMain)),
            const SizedBox(height: 12),
            Text(error, textAlign: TextAlign.center, style: GoogleFonts.outfit(color: AppColors.textSecondary)),
            const SizedBox(height: 32),
            ElevatedButton(onPressed: _runAnalysis, child: const Text("Try Again")),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsState(Map<String, dynamic> res) {
    final sleep = res['sleepPrediction'] ?? {};
    final wellbeing = res['digitalWellbeing'] ?? {};
    final patterns = (res['behaviorPatterns'] as List?) ?? [];
    final suggestions = (res['suggestions'] as List?) ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildScoreHeader(wellbeing['overallScore'] ?? 0, wellbeing['label'] ?? "Good"),
          const SizedBox(height: AppDesignSystem.kSpace24),
          _buildStressSummary(res['stressLabel'] ?? "Moderate", res['stressDescription'] ?? ""),
          const SizedBox(height: 24),
          _buildSectionHeader("Sleep Prediction"),
          const SizedBox(height: 16),
          _buildSleepCard(sleep, res['nightWakeups'] ?? 0),
                    const SizedBox(height: 32),
                    _buildSectionHeader("Detailed Usage"),
                    const SizedBox(height: 16),
                    _buildUsageStatsCard(res['totalScreenTime'] ?? 0),
          const SizedBox(height: 32),
          _buildSectionHeader("Behavioral Patterns"),
          const SizedBox(height: 16),
          ...patterns.map((p) => _buildPatternTile(p)).toList(),
          const SizedBox(height: 32),
          _buildSectionHeader("Personalized Suggestions"),
          const SizedBox(height: 16),
          ...suggestions.map((s) => _buildSuggestionCard(s)).toList(),
          const SizedBox(height: 24),
          _buildMotivationalMessage(res['motivationalMessage'] ?? ""),
          const SizedBox(height: 40),
          _buildRecalculateButton(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildScoreHeader(int score, String label) {
    return DetoxCard(
      gradientColors: AppColors.detoxGradient,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Overall Wellbeing Score", style: GoogleFonts.outfit(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 4),
                Text(label, style: GoogleFonts.outfit(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
            child: Text("$score", style: GoogleFonts.outfit(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildStressSummary(String label, String desc) {
    return DetoxCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.psychology_rounded, color: AppColors.detoxPrimary, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Stress Profile: $label", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textMain)),
                const SizedBox(height: 8),
                Text(desc, style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 14, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSleepCard(Map<dynamic, dynamic> sleep, int wakeups) {
    return DetoxCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: _buildSleepInfo("Bedtime", sleep['estimatedBedtime'] ?? "N/A", Icons.bedtime_rounded)),
              const SizedBox(width: 16),
              Expanded(child: _buildSleepInfo("Wakeups", "$wakeups", Icons.notifications_active_rounded)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: _buildSleepInfo("Quality", sleep['sleepQualityLabel'] ?? "Fair", Icons.stars_rounded)),
              const SizedBox(width: 16),
              Expanded(child: _buildSleepInfo("Ideal", sleep['idealBedtime'] ?? "10:30 PM", Icons.check_circle_rounded)),
            ],
          ),
          const Divider(height: 32),
          Text(
            sleep['analysis'] ?? "Not enough data for deep sleep analysis.",
            style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildUsageStatsCard(int totalSOT) {
    return DetoxCard(
      child: Row(
        children: [
          const Icon(Icons.phonelink_setup_rounded, color: AppColors.detoxPrimary, size: 32),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Total Screen Time Today", style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 14)),
              Text("$totalSOT mins", style: GoogleFonts.outfit(color: AppColors.textMain, fontSize: 24, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSleepInfo(String label, String val, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.detoxAccent, size: 20),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 12)),
            Text(val, style: GoogleFonts.outfit(color: AppColors.textMain, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ],
    );
  }

  Widget _buildIdealBedtime(String time) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: const Color(0xFFE0F2F1), borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF00796B), size: 18),
          const SizedBox(width: 8),
          Text("Ideal Bedtime: $time", style: GoogleFonts.outfit(color: const Color(0xFF00796B), fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildPatternTile(dynamic p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: AppColors.premiumShadow),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (p['severity'] == 'high' ? Colors.red : Colors.orange).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.trending_up_rounded, color: p['severity'] == 'high' ? Colors.red : Colors.orange, size: 18),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p['title'] ?? "Pattern", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.textMain)),
                const SizedBox(height: 4),
                Text(p['description'] ?? "", style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionCard(dynamic s) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getCategoryColor(s['category']).withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _getCategoryColor(s['category']).withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_getCategoryIcon(s['category']), color: _getCategoryColor(s['category']), size: 20),
              const SizedBox(width: 12),
              Text(s['title'] ?? "Suggestion", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.textMain, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 8),
          Text(s['description'] ?? "", style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 14, height: 1.4)),
        ],
      ),
    );
  }

  Widget _buildMotivationalMessage(String msg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          "\"$msg\"",
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(fontSize: 18, fontStyle: FontStyle.italic, color: AppColors.detoxPrimary, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _buildRecalculateButton() {
    return TextButton.icon(
      onPressed: _runAnalysis,
      icon: const Icon(Icons.refresh_rounded, size: 18),
      label: const Text("Recalculate Analysis"),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.textSecondary,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
    );
  }

  Color _getCategoryColor(String? cat) {
    switch (cat) {
      case 'sleep': return Colors.indigo;
      case 'stress': return Colors.red;
      case 'focus': return Colors.amber;
      case 'mindfulness': return Colors.green;
      default: return AppColors.detoxPrimary;
    }
  }

  IconData _getCategoryIcon(String? cat) {
    switch (cat) {
      case 'sleep': return Icons.bedtime_rounded;
      case 'stress': return Icons.warning_rounded;
      case 'focus': return Icons.center_focus_strong_rounded;
      case 'mindfulness': return Icons.self_improvement_rounded;
      default: return Icons.lightbulb_rounded;
    }
  }

  Widget _buildSectionHeader(String title) {
    return Text(title, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textMain));
  }
}
