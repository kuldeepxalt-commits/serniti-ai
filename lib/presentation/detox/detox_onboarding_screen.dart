import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import 'detox_provider.dart';
import '../../data/models/detox_model.dart';
import '../auth/auth_provider.dart';
import 'dart:io';

class DetoxOnboardingScreen extends StatefulWidget {
  const DetoxOnboardingScreen({super.key});

  @override
  State<DetoxOnboardingScreen> createState() => _DetoxOnboardingScreenState();
}

class _DetoxOnboardingScreenState extends State<DetoxOnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Question 1 Data
  String? _selectedTime;
  final List<String> _timeOptions = [
    'Less than 30 minutes',
    '30 min – 1 hour',
    '1 – 2 hours',
    'More than 2 hours'
  ];

  // Question 2 Data
  final List<Map<String, String>> _availableApps = [
    {'name': 'Instagram', 'package': 'com.instagram.android'},
    {'name': 'YouTube', 'package': 'com.google.android.youtube'},
    {'name': 'TikTok', 'package': 'com.zhiliaoapp.musically'},
  ];
  final List<String> _selectedAppPackages = [
    'com.instagram.android',
    'com.google.android.youtube',
    'com.zhiliaoapp.musically'
  ];

  // Question 3 Data
  double _dailyLimit = 45;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).iconTheme.color),
          onPressed: () {
            if (_currentPage > 0) {
              _pageController.previousPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: Text(
          "Set Up Detox",
          style: GoogleFonts.outfit(color: Theme.of(context).textTheme.titleLarge?.color, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: LinearProgressIndicator(
              value: (_currentPage + 1) / 4,
              backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (page) => setState(() => _currentPage = page),
              children: [
                _buildWelcomeScreen(),
                _buildTimeQuestion(),
                _buildAppsSelection(),
                _buildLimitSlider(),
                _buildPermissionScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeScreen() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: AppColors.detoxPrimary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
              ),
              const Icon(Icons.smartphone_rounded, size: 80, color: AppColors.detoxPrimary),
              Positioned(
                top: 20,
                right: 20,
                child: RotationTransition(
                  turns: const AlwaysStoppedAnimation(0.1),
                  child: Icon(Icons.auto_awesome_rounded, size: 32, color: AppColors.detoxAccent.withValues(alpha: 0.6)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 48),
          Text(
            "Break the Scroll Habit",
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.headlineLarge?.color),
          ),
          const SizedBox(height: 16),
          Text(
            "Serenova helps you reduce reel addiction and regain focus.",
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.7), fontSize: 18, height: 1.5),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 64,
            child: ElevatedButton(
              onPressed: () => _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.detoxPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text("Start Setup", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeQuestion() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "How long do you usually watch reels each day?",
            style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textMain),
          ),
          const SizedBox(height: 40),
          ..._timeOptions.map((opt) => Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: InkWell(
              onTap: () => setState(() => _selectedTime = opt),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _selectedTime == opt ? AppColors.detoxPrimary : Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: _selectedTime == opt 
                    ? [BoxShadow(color: AppColors.detoxPrimary.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 8))]
                    : AppColors.premiumShadow,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      opt,
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: _selectedTime == opt ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _selectedTime == opt ? Colors.white : Colors.grey.withValues(alpha: 0.3),
                          width: 2,
                        ),
                        color: _selectedTime == opt ? Colors.white : Colors.transparent,
                      ),
                      child: _selectedTime == opt 
                        ? const Icon(Icons.check, size: 18, color: AppColors.detoxPrimary)
                        : null,
                    ),
                  ],
                ),
              ),
            ),
          )),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 64,
            child: ElevatedButton(
              onPressed: _selectedTime != null 
                ? () => _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut)
                : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.detoxPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text("Continue", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppsSelection() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Choose apps to detox from",
            style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textMain),
          ),
          const SizedBox(height: 12),
          Text(
            "Serenova will monitor usage only in these selected apps.",
            style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 16),
          ),
          const SizedBox(height: 40),
          ..._availableApps.map((app) {
            final isSelected = _selectedAppPackages.contains(app['package']);
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppColors.premiumShadow,
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                leading: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getAppColor(app['name']!).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(_getAppIcon(app['name']!), color: _getAppColor(app['name']!), size: 24),
                ),
                title: Text(
                  app['name']!,
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, color: Theme.of(context).textTheme.titleMedium?.color),
                ),
                trailing: Switch.adaptive(
                  value: isSelected,
                  activeColor: AppColors.detoxAccent,
                  onChanged: (val) {
                    setState(() {
                      if (val) {
                        _selectedAppPackages.add(app['package']!);
                      } else {
                        _selectedAppPackages.remove(app['package']);
                      }
                    });
                  },
                ),
              ),
            );
          }),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 64,
            child: ElevatedButton(
              onPressed: _selectedAppPackages.isNotEmpty 
                ? () => _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut)
                : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.detoxPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text("Continue", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLimitSlider() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Set Daily Limit",
            style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textMain),
          ),
          const SizedBox(height: 64),
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: AppColors.detoxPrimary.withValues(alpha: 0.05),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    "${_dailyLimit.round()}",
                    style: GoogleFonts.outfit(fontSize: 64, fontWeight: FontWeight.bold, color: AppColors.detoxPrimary),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "minutes per day",
                  style: GoogleFonts.outfit(fontSize: 18, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 64),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.detoxPrimary,
              inactiveTrackColor: AppColors.detoxPrimary.withValues(alpha: 0.1),
              thumbColor: Colors.white,
              overlayColor: AppColors.detoxPrimary.withValues(alpha: 0.2),
              trackHeight: 12,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 18),
            ),
            child: Slider(
              value: _dailyLimit,
              min: 15,
              max: 60,
              divisions: 9,
              onChanged: (val) => setState(() => _dailyLimit = val),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("15 min", style: GoogleFonts.outfit(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                Text("60 min", style: GoogleFonts.outfit(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(height: 48),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.detoxAccent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.detoxAccent.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.stars_rounded, color: AppColors.detoxAccent),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    "Your Goal: Reduce scrolling by 15% this week.",
                    style: GoogleFonts.outfit(color: Colors.green.shade800, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 64,
            child: ElevatedButton(
              onPressed: () => _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.detoxPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text("Activate Detox", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionScreen() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.detoxPrimary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.security_rounded, size: 80, color: AppColors.detoxPrimary),
          ),
          const SizedBox(height: 40),
          Text(
            "Enable Usage Tracking",
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textMain),
          ),
          const SizedBox(height: 16),
          Text(
            "Serenova tracks app usage to help reduce scrolling and improve focus.",
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 17, height: 1.5),
          ),
          const SizedBox(height: 48),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock_person_rounded, color: AppColors.detoxPrimary, size: 24),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Your data is private", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.titleMedium?.color)),
                      Text("We only track time spent in apps.", style: GoogleFonts.outfit(color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.6), fontSize: 14)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 64,
            child: ElevatedButton(
              onPressed: () async {
                final detox = context.read<DetoxProvider>();
                final userId = context.read<AuthProvider>().currentUser?.userId ?? "";
                final settings = DetoxSettings(
                  userId: userId,
                  dailyLimitMinutes: _dailyLimit.round(),
                  selectedApps: _selectedAppPackages,
                  isActive: true,
                );
                
                detox.updateSettings(settings);
                detox.toggleService(true);
                
                if (Platform.isAndroid) {
                   await detox.checkUsagePermission();
                   if (!context.mounted) return;
                   if (detox.hasUsagePermission) {
                     Navigator.pop(context);
                   } else {
                     _showPermissionGuidance(context);
                   }
                } else {
                   if (!context.mounted) return;
                   Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.detoxPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text("Allow Permission", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Maybe Later", style: GoogleFonts.outfit(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showPermissionGuidance(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text("Usage Access Required", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Text(
          "1. You will be taken to Settings.\n"
          "2. Find 'Serenova AI'.\n"
          "3. Toggle 'Allow usage tracking' to ON.\n\n"
          "This is required for real-time tracking.",
          style: GoogleFonts.outfit(height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(this.context); // Close onboarding
            },
            child: Text("OK, I'll enable it", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.detoxPrimary)),
          ),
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

  Color _getAppColor(String app) {
    switch (app.toLowerCase()) {
      case 'instagram': return Colors.pinkAccent;
      case 'youtube': return Colors.red;
      case 'tiktok': return Colors.black;
      default: return AppColors.detoxPrimary;
    }
  }
}
