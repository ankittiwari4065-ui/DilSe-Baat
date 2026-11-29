import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/demo_banner.dart';
import '../widgets/gradient_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameController = TextEditingController(text: 'Aarav Mehta');
  final _phoneController = TextEditingController(text: '+91 98765 43210');
  final _otpController = TextEditingController();

  bool _otpSent = false;
  UserRole _selectedRole = UserRole.user;
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _sendDemoOtp() {
    final phone = _phoneController.text.trim();
    if (phone.length < 6) {
      setState(() {
        _errorText = 'Please enter a demo phone number (at least 6 digits).';
      });
      return;
    }
    setState(() {
      _errorText = null;
      _otpSent = true;
      _otpController.text = '1234';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Demo OTP generated: 1234 (No real SMS sent)'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _verifyAndEnter() {
    final otp = _otpController.text.trim();
    if (otp.length < 4) {
      setState(() {
        _errorText = 'Enter any 4-digit Demo OTP (e.g. 1234).';
      });
      return;
    }
    setState(() => _errorText = null);
    context.read<AppState>().loginWithDemoOtp(
          phone: _phoneController.text,
          name: _nameController.text,
          role: _selectedRole,
        );
  }

  void _quickEnter(UserRole role) {
    context.read<AppState>().loginWithDemoOtp(
          phone: role == UserRole.admin ? '+91 90000 00001' : '+91 98765 43210',
          name: role == UserRole.admin
              ? 'DilSe Admin'
              : (role == UserRole.host ? 'Ananya (Host Demo)' : 'Aarav Mehta'),
          role: role,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.deepHero),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 32,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          const SizedBox(height: 12),
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.28),
                                  blurRadius: 24,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.asset(
                              'assets/images/app_logo.png',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                decoration: const BoxDecoration(
                                  gradient: AppGradients.primary,
                                ),
                                child: const Icon(
                                  Icons.favorite_rounded,
                                  color: Colors.white,
                                  size: 44,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'DilSe Baat',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Heartfelt Voice, Video & Chat Companions',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.86),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(28),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 28,
                                  offset: const Offset(0, 14),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const DemoModeBanner(
                                  message:
                                      'DEMO LOGIN: Simulated OTP only. No real SMS or account verification.',
                                ),
                                const SizedBox(height: 18),
                                const Text(
                                  'Welcome Back',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Choose a demo role and sign in with simulated OTP.',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    _RolePill(
                                      label: 'User',
                                      icon: Icons.person_rounded,
                                      selected: _selectedRole == UserRole.user,
                                      onTap: () => setState(
                                        () => _selectedRole = UserRole.user,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _RolePill(
                                      label: 'Host',
                                      icon: Icons.mic_rounded,
                                      selected: _selectedRole == UserRole.host,
                                      onTap: () => setState(
                                        () => _selectedRole = UserRole.host,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _RolePill(
                                      label: 'Admin',
                                      icon: Icons.admin_panel_settings_rounded,
                                      selected: _selectedRole == UserRole.admin,
                                      onTap: () => setState(
                                        () => _selectedRole = UserRole.admin,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                TextField(
                                  controller: _nameController,
                                  decoration: const InputDecoration(
                                    labelText: 'Display Name (Demo)',
                                    prefixIcon: Icon(Icons.badge_outlined),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _phoneController,
                                  keyboardType: TextInputType.phone,
                                  decoration: const InputDecoration(
                                    labelText: 'Demo Phone Number',
                                    prefixIcon: Icon(Icons.phone_android_rounded),
                                  ),
                                ),
                                if (_otpSent) ...[
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _otpController,
                                    keyboardType: TextInputType.number,
                                    maxLength: 6,
                                    decoration: const InputDecoration(
                                      labelText: 'Demo OTP (Use 1234)',
                                      prefixIcon: Icon(Icons.lock_open_rounded),
                                      counterText: '',
                                    ),
                                  ),
                                ],
                                if (_errorText != null) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    _errorText!,
                                    style: const TextStyle(
                                      color: AppColors.rosePink,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 18),
                                if (!_otpSent)
                                  GradientButton(
                                    label: 'Send Demo OTP',
                                    icon: Icons.sms_outlined,
                                    onPressed: _sendDemoOtp,
                                  )
                                else
                                  Column(
                                    children: [
                                      GradientButton(
                                        label: 'Verify & Enter Demo',
                                        icon: Icons.login_rounded,
                                        onPressed: _verifyAndEnter,
                                      ),
                                      const SizedBox(height: 8),
                                      TextButton(
                                        onPressed: _sendDemoOtp,
                                        child: const Text(
                                          'Resend Demo OTP (1234)',
                                          style: TextStyle(
                                            color: AppColors.primaryPurple,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                const SizedBox(height: 12),
                                const Divider(),
                                const SizedBox(height: 8),
                                const Text(
                                  'One-Tap Demo Shortcuts',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            _quickEnter(UserRole.user),
                                        icon: const Icon(
                                          Icons.favorite_outline_rounded,
                                          size: 18,
                                        ),
                                        label: const Text('Demo User'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor:
                                              AppColors.primaryPurple,
                                          side: const BorderSide(
                                            color: AppColors.borderLight,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            _quickEnter(UserRole.admin),
                                        icon: const Icon(
                                          Icons.shield_outlined,
                                          size: 18,
                                        ),
                                        label: const Text('Admin Panel'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor:
                                              AppColors.vibrantPink,
                                          side: BorderSide(
                                            color: AppColors.vibrantPink
                                                .withOpacity(0.35),
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(
                          'DilSe Baat • Offline Demo Edition • No Real Payments',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.75),
                            fontSize: 12,
                          ),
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

class _RolePill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RolePill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: selected ? AppGradients.primary : null,
            color: selected ? null : AppColors.softLavender,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : AppColors.primaryPurple,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.primaryPurple,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
