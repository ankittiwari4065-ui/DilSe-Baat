import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/demo_banner.dart';
import 'admin_dashboard_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _editProfile(BuildContext context, DemoUser user) {
    final name = TextEditingController(text: user.name);
    final city = TextEditingController(text: user.city);
    final bio = TextEditingController(text: user.bio);
    final language = TextEditingController(text: user.preferredLanguage);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Demo Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'Display Name')),
              const SizedBox(height: 10),
              TextField(controller: city, decoration: const InputDecoration(labelText: 'City')),
              const SizedBox(height: 10),
              TextField(controller: language, decoration: const InputDecoration(labelText: 'Preferred Languages')),
              const SizedBox(height: 10),
              TextField(controller: bio, maxLines: 2, decoration: const InputDecoration(labelText: 'Bio')),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AppState>().updateUserProfile(
                name: name.text,
                city: city.text,
                bio: bio.text,
                preferredLanguage: language.text,
              );
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ).then((_) {
      name.dispose();
      city.dispose();
      bio.dispose();
      language.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser;

    if (user == null) return const SizedBox.shrink();

    final isAdmin = user.role == UserRole.admin;
    final role = isAdmin
        ? 'Admin Demo'
        : user.role == UserRole.host
            ? 'Host Demo'
            : 'User Demo';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          const Text(
            'Profile',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 10),
          const DemoModeBanner(compact: true),
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppGradients.deepHero,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : 'D',
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(
                        '${user.phone} • ${user.city}',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.86), fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(role, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _editProfile(context, user),
                  icon: const Icon(Icons.edit_rounded, color: Colors.white),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('About Me', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.textPrimary)),
                const SizedBox(height: 6),
                Text(user.bio, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 10),
                Text(
                  'Languages: ${user.preferredLanguage}',
                  style: const TextStyle(color: AppColors.primaryPurple, fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          if (isAdmin)
            _ProfileOptionTile(
              icon: Icons.admin_panel_settings_rounded,
              title: 'Admin Dashboard',
              subtitle: 'Manage hosts, reports, demo payouts & settings',
              color: AppColors.vibrantPink,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminDashboardScreen(standalone: true)),
              ),
            ),

          _ProfileOptionTile(
            icon: Icons.swap_horiz_rounded,
            title: 'Switch Demo Role',
            subtitle: 'Currently: $role',
            color: AppColors.primaryPurple,
            onTap: () {
              final next = isAdmin ? UserRole.user : UserRole.admin;
              state.switchRole(next);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Switched to ${isAdmin ? 'User' : 'Admin'} Demo Mode')),
              );
            },
          ),

          _ProfileOptionTile(
            icon: Icons.refresh_rounded,
            title: 'Reset Demo Data',
            subtitle: 'Restore initial demo balance and sample chats',
            color: AppColors.royalPurple,
            onTap: () {
              state.resetDemoData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Demo data has been reset.')),
              );
            },
          ),

          _ProfileOptionTile(
            icon: Icons.shield_outlined,
            title: 'Privacy & Safety (Demo)',
            subtitle: 'Calls, messages & payments are simulated locally',
            color: AppColors.onlineGreen,
            onTap: () => showDialog<void>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('DilSe Baat Demo Safety'),
                content: const Text(
                  'This build runs in Demo Mode. No real phone calls, video streams, OTP SMS, or financial transactions are transmitted.',
                ),
                actions: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Got it'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: state.logout,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Log Out of Demo'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.rosePink,
              side: BorderSide(color: AppColors.rosePink.withValues(alpha: 0.45)),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ProfileOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF3E8FF)),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
      ),
    );
  }
}
