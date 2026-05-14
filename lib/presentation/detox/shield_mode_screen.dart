import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import 'widgets/detox_widgets.dart';

class FocusShieldScreen extends StatefulWidget {
  const FocusShieldScreen({super.key});

  @override
  State<FocusShieldScreen> createState() => _FocusShieldScreenState();
}

class _FocusShieldScreenState extends State<FocusShieldScreen> {
  bool _isActive = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("Focus Shield", style: GoogleFonts.outfit(color: Theme.of(context).textTheme.titleLarge?.color, fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            const Spacer(),
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isActive ? AppColors.detoxPrimary.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.05),
              ),
              child: Icon(
                _isActive ? Icons.shield_rounded : Icons.shield_outlined,
                size: 80,
                color: _isActive ? AppColors.detoxPrimary : Colors.grey,
              ),
            ),
            const SizedBox(height: 48),
            Text(
              _isActive ? "Shield Active" : "Shield Inactive",
              style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.headlineMedium?.color),
            ),
            const SizedBox(height: 16),
            Text(
              "When active, we'll block notifications and limit access to distracting apps.",
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 16, height: 1.5),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => setState(() => _isActive = !_isActive),
              child: Container(
                width: double.infinity,
                height: 80,
                decoration: BoxDecoration(
                  color: _isActive ? AppColors.detoxPrimary : Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(40),
                  border: Border.all(color: AppColors.detoxPrimary, width: 2),
                ),
                child: Center(
                  child: Text(
                    _isActive ? "Deactivate Shield" : "Activate Focus Shield",
                    style: GoogleFonts.outfit(
                      color: _isActive ? Colors.white : AppColors.detoxPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
