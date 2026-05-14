import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_design_system.dart';
import '../detox/detox_provider.dart';
import '../../data/models/detox_model.dart';
import '../detox/ai_insight_screen.dart';
import 'widgets/detox_widgets.dart';

class DetoxAnalyticsScreen extends StatefulWidget {
  const DetoxAnalyticsScreen({super.key});

  @override
  State<DetoxAnalyticsScreen> createState() => _DetoxAnalyticsScreenState();
}

class _DetoxAnalyticsScreenState extends State<DetoxAnalyticsScreen> {
  int _selectedDays = 7;
  AppUsageRecord? _selectedRecord;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DetoxProvider>().fetchHistory(_selectedDays);
    });
  }

  void _changePeriod(int days) {
    setState(() {
      _selectedDays = days;
      _selectedRecord = null;
    });
    context.read<DetoxProvider>().fetchHistory(days);
  }

  @override
  Widget build(BuildContext context) {
    final detox = context.watch<DetoxProvider>();
    final history = detox.weeklyHistory;
    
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
          "Digital Wellness",
          style: AppDesignSystem.h3(context),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await detox.fetchHistory(_selectedDays);
          await detox.refreshRealTimeUsage();
        },
        color: AppColors.detoxPrimary,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPeriodSelector(),
              const SizedBox(height: 24),
              _buildMetricsOverview(detox),
              const SizedBox(height: 32),
              _buildAIAnalysisNudge(context),
              const SizedBox(height: 32),
              _buildSectionHeader("Your Usage Rhythm"),
              const SizedBox(height: AppDesignSystem.kSpace8),
              Text(
                "Tap a bar to see how your day flowed",
                style: AppDesignSystem.caption(context),
              ),
              const SizedBox(height: 16),
              _buildPremiumChart(history),
              if (_selectedRecord != null) ...[
                const SizedBox(height: 24),
                _buildDayDetailCard(_selectedRecord!),
              ],
              const SizedBox(height: 32),
              _buildInsightCard(detox),
              const SizedBox(height: AppDesignSystem.kSpace32),
              _buildSectionHeader("${_selectedDays == 7 ? 'Weekly' : 'Monthly'} App Harmony"),
              const SizedBox(height: 16),
              ..._buildAppBreakdown(detox.getAppBreakdown(_selectedDays)),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.premiumShadow,
      ),
      child: Row(
        children: [
          _buildPeriodButton("7 Days (Week)", 7),
          _buildPeriodButton("30 Days (Month)", 30),
        ],
      ),
    );
  }

  Widget _buildPeriodButton(String label, int days) {
    final isSelected = _selectedDays == days;
    return Expanded(
      child: GestureDetector(
        onTap: () => _changePeriod(days),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.detoxPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.outfit(
                color: isSelected ? Colors.white : Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricsOverview(DetoxProvider detox) {
    final history = detox.weeklyHistory;
    int totalMinutes = 0;
    for (var r in history) {
      totalMinutes += r.totalScrollTime;
    }
    final avgMinutes = history.isEmpty ? 0 : totalMinutes ~/ history.length;
    
    return Row(
      children: [
        Expanded(child: _buildMetricCard("Avg. Per Day", "${avgMinutes}m", Icons.query_builder_rounded)),
        const SizedBox(width: 16),
        Expanded(child: _buildMetricCard("Total Period", "${totalMinutes}m", Icons.timer_rounded)),
      ],
    );
  }

  Widget _buildMetricCard(String label, String value, IconData icon) {
    return DetoxCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.detoxPrimary, size: 24),
          const SizedBox(height: 12),
          Text(label, style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(value, style: GoogleFonts.outfit(color: AppColors.textMain, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildPremiumChart(List<AppUsageRecord> history) {
    if (history.isEmpty) {
      return const DetoxCard(
        child: SizedBox(
          height: 180,
          child: Center(child: Text("No history data available")),
        ),
      );
    }

    final maxVal = history.map((e) => e.totalScrollTime.toDouble()).fold(60.0, (a, b) => a > b ? a : b);
    
    return DetoxCard(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: true,
        physics: const BouncingScrollPhysics(),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: history.map((record) {
              final isSelected = _selectedRecord?.date == record.date;
              final dayName = _selectedDays == 7 
                  ? DateFormat('E').format(record.date) 
                  : DateFormat('d').format(record.date);
              final double height = (record.totalScrollTime / maxVal * 100).clamp(5.0, 100.0);
              
              return GestureDetector(
                onTap: () => setState(() => _selectedRecord = record),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6.0),
                  child: Column(
                    children: [
                      Text(
                        "${record.totalScrollTime}m", 
                        style: GoogleFonts.outfit(
                          fontSize: 9, 
                          color: isSelected ? AppColors.detoxPrimary : AppColors.textSecondary, 
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500
                        )
                      ),
                      const SizedBox(height: 8),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: 100,
                        width: _selectedDays == 7 ? 32 : 24,
                        alignment: Alignment.bottomCenter,
                        decoration: BoxDecoration(
                          color: AppColors.detoxPrimary.withValues(alpha: 0.03),
                          borderRadius: BorderRadius.circular(8),
                          border: isSelected ? Border.all(color: AppColors.detoxPrimary.withValues(alpha: 0.3)) : null,
                        ),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          height: height,
                          width: _selectedDays == 7 ? 32 : 24,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isSelected ? AppColors.detoxGradient : [AppColors.detoxPrimary.withValues(alpha: 0.4), AppColors.detoxPrimary.withValues(alpha: 0.6)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: isSelected ? [
                              BoxShadow(color: AppColors.detoxPrimary.withValues(alpha: 0.3), blurRadius: 8),
                            ] : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        dayName, 
                        style: GoogleFonts.outfit(
                          fontSize: 11, 
                          color: isSelected ? AppColors.detoxPrimary : AppColors.textMain, 
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600
                        )
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildDayDetailCard(AppUsageRecord record) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.detoxPrimary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.detoxPrimary.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.event_note_rounded, color: AppColors.detoxPrimary, size: 20),
              const SizedBox(width: 12),
              Text(
                DateFormat('MMMM d, yyyy').format(record.date),
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildDetailItem("Total Screen", "${record.totalScrollTime}m"),
              _buildDetailItem("App Opens", "${record.totalOpens}"),
              _buildDetailItem("Sleep", record.sleepWindow ?? "N/A"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 11)),
        const SizedBox(height: 4),
        Text(value, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }

  Widget _buildInsightCard(DetoxProvider detox) {
    if (detox.weeklyHistory.length < 2) return const SizedBox();
    
    final last = detox.weeklyHistory.last.totalScrollTime;
    final secondLast = detox.weeklyHistory[detox.weeklyHistory.length - 2].totalScrollTime;
    
    String message;
    Color bgColor;
    Color textColor;
    
    if (last < secondLast) {
      final percent = ((secondLast - last) / secondLast * 100).toInt();
      message = "You reduced scrolling by $percent% yesterday! Great progress!";
      bgColor = const Color(0xFFE8F5E9);
      textColor = Colors.green.shade900;
    } else {
      message = "Usage increased slightly. Try a Neural Reset session if you feel overwhelmed.";
      bgColor = const Color(0xFFFFF3E0);
      textColor = Colors.orange.shade900;
    }

    return DetoxCard(
      gradientColors: [bgColor, bgColor],
      child: Row(
        children: [
          Icon(Icons.stars_rounded, color: last < secondLast ? AppColors.detoxAccent : Colors.orange, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.outfit(color: textColor, fontWeight: FontWeight.bold, fontSize: 14, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildAppBreakdown(Map<String, int> apps) {
    if (apps.isEmpty) {
      return [
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text("No app data for this period", style: GoogleFonts.outfit(color: AppColors.textSecondary)),
          ),
        )
      ];
    }
    final sortedApps = apps.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return sortedApps.map((e) => _buildAppTile(e.key, e.value)).toList();
  }

  Widget _buildAppTile(String app, int mins) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.premiumShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.detoxPrimary.withValues(alpha: 0.05), shape: BoxShape.circle),
            child: Icon(_getAppIcon(app), color: AppColors.detoxPrimary, size: 18),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(app, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.textMain)),
          ),
          Text("${mins}m", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.detoxPrimary)),
        ],
      ),
    );
  }

  IconData _getAppIcon(String app) {
    switch (app.toLowerCase()) {
      case 'instagram': return Icons.camera_enhance_rounded;
      case 'youtube': return Icons.play_arrow_rounded;
      case 'tiktok': return Icons.music_note_rounded;
      default: return Icons.apps_rounded;
    }
  }

  Widget _buildAIAnalysisNudge(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DetoxAIInsightScreen())),
      child: DetoxCard(
        gradientColors: [const Color(0xFF7C3AED), const Color(0xFF5B21B6)],
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Gemini Deep Analysis",
                  style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  "Analyze your entire period\nfor sleep & stress insights",
                  style: GoogleFonts.outfit(color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
                ),
              ],
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Theme.of(context).primaryColor.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: Icon(Icons.auto_awesome_rounded, color: Theme.of(context).primaryColor, size: 24),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textMain),
    );
  }
}
