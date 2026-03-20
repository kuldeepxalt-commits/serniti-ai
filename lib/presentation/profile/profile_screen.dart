import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/theme_provider.dart';
import '../auth/auth_provider.dart';
import '../auth/login_screen.dart';
import '../subscription/subscription_provider.dart';
import '../subscription/premium_screen.dart';
import '../../core/utils/firebase_seeder.dart';
import '../zenflow/zenflow_saved_screen.dart';
import '../detox/detox_provider.dart';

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
              _buildSyncSection(context),
              const SizedBox(height: 16),
              _buildProfileHeader(context, user),
              const SizedBox(height: 24),
              _buildPremiumCard(context),
              const SizedBox(height: 32),
              _buildSettingsSection(context),
              const SizedBox(height: 32),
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
            border: Border.all(color: AppColors.primary.withOpacity(0.1), width: 2),
          ),
          child: CircleAvatar(
            radius: 60,
            backgroundColor: AppColors.primary.withOpacity(0.05),
            backgroundImage: user?.photoUrl != null && user!.photoUrl!.isNotEmpty 
                ? NetworkImage(user.photoUrl!) 
                : null,
            child: (user?.photoUrl == null || user!.photoUrl!.isEmpty)
                ? const Icon(Icons.person_rounded, size: 56, color: AppColors.primary)
                : null,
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
            color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildSyncSection(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.redAccent.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.sync_problem_rounded, color: Colors.redAccent),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Update Video Library",
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  "Click to sync your new YouTube videos.",
                  style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _showAdminDialog(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text("Sync Now"),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumCard(BuildContext context) {
    return Consumer<SubscriptionProvider>(
      builder: (context, subscription, _) {
        final isPremium = subscription.isPremium;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isPremium 
                ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                : [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: (isPremium ? Colors.black : AppColors.primary).withOpacity(0.2),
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
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isPremium ? "PREMIUM" : "FREE PLAN",
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontSize: 10,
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
              const SizedBox(height: 20),
              Text(
                isPremium ? "Full Access Enabled" : "Unlock Your Potential",
                style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                isPremium ? "Enjoy your personalized mindful path." : "Get access to exclusive meditations and detox tools.",
                style: GoogleFonts.outfit(color: Colors.white.withOpacity(0.7), fontSize: 14),
              ),
              if (!isPremium) ...[
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PremiumScreen())),
                  child: Container(
                    width: double.infinity,
                    height: 54,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(27),
                    ),
                    child: Center(
                      child: Text(
                        "Upgrade Now",
                        style: GoogleFonts.outfit(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 16),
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

  Widget _buildSettingsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 16),
          child: Text(
            "Account Settings",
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
                icon: Icons.sync_rounded,
                title: "Sync App Content",
                color: Colors.redAccent,
                onTap: () => _showAdminDialog(context),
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
        const SizedBox(height: 32),
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 16),
          child: Text(
            "Support & Legal",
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
            style: GoogleFonts.outfit(color: AppColors.error, fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          "Serenity AI Version 1.2.0",
          style: GoogleFonts.outfit(color: AppColors.textSecondary.withOpacity(0.4), fontSize: 12),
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
          color: Theme.of(context).dividerColor.withOpacity(0.1),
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
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        title,
        style: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 16),
      ),
      trailing: trailing ?? Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondary.withOpacity(0.3)),
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, indent: 72, color: Colors.grey.withOpacity(0.05));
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
