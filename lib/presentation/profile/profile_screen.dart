import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:io';

import '../../core/constants/app_colors.dart';
import '../../core/theme/theme_provider.dart';
import '../auth/auth_provider.dart';
import '../auth/login_screen.dart';
import '../subscription/subscription_provider.dart';
import '../subscription/premium_screen.dart';
import '../zenflow/zenflow_saved_screen.dart';
import '../detox/detox_provider.dart';
import '../../core/theme/app_design_system.dart';
import '../../core/utils/firebase_seeder.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32),
          child: Column(
            children: [
              _buildGreetingHeader(context, user),
              const SizedBox(height: AppDesignSystem.kSpace24),
              _buildProfileHeader(context, user),
              const SizedBox(height: AppDesignSystem.kSpace24),
              _buildPremiumCard(context),
              const SizedBox(height: AppDesignSystem.kSpace32),
              _buildSettingsSection(context),
              const SizedBox(height: AppDesignSystem.kSpace32),
              _buildShareSection(context),
              const SizedBox(height: AppDesignSystem.kSpace32),
              _buildAppInfo(context),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, dynamic user) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.1), width: 2),
          ),
          child: CircleAvatar(
            radius: 60,
            backgroundColor: AppColors.primary.withValues(alpha: 0.05),
            child: ClipOval(
              child: (user?.photoUrl != null && user!.photoUrl!.isNotEmpty)
                  ? CachedNetworkImage(
                      imageUrl: user.photoUrl!,
                      fit: BoxFit.cover,
                      width: 120,
                      height: 120,
                      placeholder: (context, url) => const CircularProgressIndicator(strokeWidth: 2),
                      errorWidget: (context, url, error) => const Icon(Icons.person_rounded, size: 56, color: AppColors.primary),
                    )
                  : const Icon(Icons.person_rounded, size: 56, color: AppColors.primary),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          user?.name.isNotEmpty == true ? user!.name : 'Guest User',
          style: GoogleFonts.outfit(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.headlineMedium?.color,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          user?.email ?? 'Join our community',
          style: GoogleFonts.outfit(
            fontSize: 16,
            color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildGreetingHeader(BuildContext context, dynamic user) {
    final hour = DateTime.now().hour;
    String greeting = "Good Morning";
    if (hour >= 12 && hour < 17) greeting = "Good Afternoon";
    if (hour >= 17) greeting = "Good Evening";

    final name = user?.name.split(' ')[0] ?? "Friend";

    return Column(
      children: [
        Text(
          "$greeting, $name",
          style: AppDesignSystem.h2(context),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppDesignSystem.kSpace8),
        Text(
          "Take a moment for yourself today.",
          style: AppDesignSystem.bodyMedium(context).copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildPremiumCard(BuildContext context) {
    return Consumer<SubscriptionProvider>(
      builder: (context, subscription, _) {
        final isPremium = subscription.isPremium;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppDesignSystem.kSpace28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isPremium 
                ? [Theme.of(context).primaryColor, Theme.of(context).primaryColor.withValues(alpha: 0.8)]
                : [Theme.of(context).primaryColor, Theme.of(context).primaryColor.withValues(alpha: 0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppDesignSystem.kRadiusLarge),
            boxShadow: [
              BoxShadow(
                color: (isPremium ? Colors.black : AppColors.primary).withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(AppDesignSystem.kRadiusCircular),
                    ),
                    child: Text(
                      isPremium ? "PREMIUM" : "FREE PLAN",
                      style: AppDesignSystem.caption(context).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  Icon(
                    isPremium ? Icons.verified_rounded : Icons.auto_awesome_rounded,
                    color: Colors.amber,
                    size: 28,
                  ),
                ],
              ),
              const SizedBox(height: AppDesignSystem.kSpace20),
              Text(
                isPremium ? "Full Access Enabled" : "Unlock Your Potential",
                style: AppDesignSystem.h3(context).copyWith(color: Colors.white),
              ),
              const SizedBox(height: AppDesignSystem.kSpace8),
              Text(
                isPremium ? "Enjoy your personalized mindful path." : "Get access to exclusive meditations and detox tools.",
                style: AppDesignSystem.bodyMedium(context).copyWith(color: Colors.white.withValues(alpha: 0.7)),
              ),
              if (!isPremium) ...[
                const SizedBox(height: AppDesignSystem.kSpace24),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PremiumScreen())),
                  child: Container(
                    width: double.infinity,
                    height: 54,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(27),
                    ),
                    child: Center(
                      child: Text(
                        "Upgrade Now",
                        style: AppDesignSystem.bodyLarge(context).copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildShareSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 16),
          child: Text(
            "Spread the Peace",
            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.titleLarge?.color),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(32),
            boxShadow: Theme.of(context).brightness == Brightness.light ? AppColors.premiumShadow : [],
          ),
          child: Column(
            children: [
              _buildSettingsTile(
                context: context,
                icon: Icons.share_rounded,
                title: "Invite Friends",
                color: Colors.pinkAccent,
                onTap: () => _shareApp(),
              ),
              _buildDivider(),
              _buildSettingsTile(
                context: context,
                icon: Icons.star_rate_rounded,
                title: "Rate Serenity",
                color: Colors.amber,
                onTap: () => _rateApp(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _shareApp() {
    Share.share(
      "Find your inner peace with Serenity AI! 🧘‍♂️\n"
      "Download now for personalized meditations and digital detox: \n"
      "https://play.google.com/store/apps/details?id=com.serenity.ai",
    );
  }

  Future<void> _rateApp(BuildContext context) async {
    const androidUrl = "https://play.google.com/store/apps/details?id=com.serenity.ai";
    const iosUrl = "https://apps.apple.com/app/id123456789"; 
    
    final url = Uri.parse(Platform.isAndroid ? androidUrl : iosUrl);
    
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not open the store page.")),
        );
      }
    }
  }

  Widget _buildSettingsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: AppDesignSystem.kSpace16),
          child: Text(
            "Account & Wellness",
            style: AppDesignSystem.h3(context),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(AppDesignSystem.kRadiusSmall),
            boxShadow: Theme.of(context).brightness == Brightness.light ? AppColors.premiumShadow : [],
          ),
          child: Column(
            children: [
              Consumer<ThemeProvider>(
                builder: (context, tp, _) => _buildSettingsTile(
                  context: context,
                  icon: Icons.dark_mode_rounded,
                  title: "Dark Mode",
                  color: Colors.indigo,
                  trailing: Switch.adaptive(
                    value: tp.isDarkMode,
                    activeColor: AppColors.primary,
                    onChanged: (v) => tp.toggleTheme(v),
                  ),
                ),
              ),
              _buildDivider(),
              _buildSettingsTile(
                icon: Icons.bookmark_rounded,
                title: "Saved Sessions",
                color: Colors.teal,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ZenFlowSavedScreen())),
                context: context,
              ),
              _buildDivider(),
              _buildSettingsTile(
                icon: Icons.notifications_rounded,
                title: "Notifications",
                color: Colors.orange,
                trailing: Consumer<DetoxProvider>(
                  builder: (context, detox, _) => Switch.adaptive(
                    value: detox.settings?.notificationsEnabled ?? true,
                    activeColor: AppColors.primary,
                    onChanged: (v) => detox.toggleNotifications(v),
                  ),
                ),
                context: context,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDesignSystem.kSpace32),
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: AppDesignSystem.kSpace16),
          child: Text(
            "Support & Legal",
            style: AppDesignSystem.h3(context),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(AppDesignSystem.kRadiusSmall),
            boxShadow: Theme.of(context).brightness == Brightness.light ? AppColors.premiumShadow : [],
          ),
          child: Column(
            children: [
              _buildSettingsTile(
                icon: Icons.privacy_tip_rounded,
                title: "Privacy Policy",
                color: Colors.blue,
                onTap: () => _showPolicyDialog(context, "Privacy Policy"),
                context: context,
              ),
              _buildDivider(),
              _buildSettingsTile(
                icon: Icons.description_rounded,
                title: "Terms of Service",
                color: Colors.blueGrey,
                onTap: () => _showPolicyDialog(context, "Terms of Service"),
                context: context,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAppInfo(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () async {
            final auth = Provider.of<AuthProvider>(context, listen: false);
            await auth.signOut();
            if (context.mounted) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            }
          },
          child: Text(
            "Sign Out",
            style: AppDesignSystem.bodyLarge(context).copyWith(color: AppColors.error, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: AppDesignSystem.kSpace24),
        Text(
          "Serenity AI Version 1.2.0",
          style: AppDesignSystem.caption(context).copyWith(color: AppColors.textSecondary.withValues(alpha: 0.4)),
        ),
        const SizedBox(height: 12),
        _buildAdminTrigger(context),
      ],
    );
  }

  Widget _buildAdminTrigger(BuildContext context) {
    return GestureDetector(
      onLongPress: () => _showAdminDialog(context),
      child: Container(
        padding: const EdgeInsets.all(8),
        color: Colors.transparent,
        child: Icon(
          Icons.shield_moon_rounded, 
          size: 14, 
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ), // Subtly visible trigger
      ),
    );
  }

  Widget _buildSettingsTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color color,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        title,
        style: AppDesignSystem.bodyLarge(context).copyWith(fontWeight: FontWeight.w600),
      ),
      trailing: trailing ?? Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondary.withValues(alpha: 0.3)),
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, indent: 72, color: Colors.grey.withValues(alpha: 0.05));
  }

  void _showPolicyDialog(BuildContext context, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Text(
          "Your peace and privacy are our top priorities. At Serenity AI, we ensure your data is secure and used only to personalize your mindfulness journey.",
          style: GoogleFonts.outfit(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Close", style: GoogleFonts.outfit(color: AppColors.primary, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  void _showAdminDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Admin Access"),
        content: const Text("Would you like to seed the starter database?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              showDialog(context: context, builder: (_) => const Center(child: CircularProgressIndicator()));
              await FirebaseSeeder.seedData();
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Database synced with the latest video links! Please restart the app session or go back/forward in the UI to refresh."),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text("Seed Data"),
          ),
        ],
      ),
    );
  }
}
