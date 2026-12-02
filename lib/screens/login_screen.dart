import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  String? _verificationId;
  int? _resendToken;
  String? _errorText;

  bool _otpSent = false;
  bool _isSending = false;
  bool _isVerifying = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp({bool resend = false}) async {
    final phone = _phoneController.text.trim();

    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phone)) {
      setState(() {
        _errorText = 'Enter phone number with country code, e.g. +919876543210';
      });
      return;
    }

    setState(() {
      _errorText = null;
      _isSending = true;
    });

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phone,
        forceResendingToken: resend ? _resendToken : null,

        verificationCompleted: (PhoneAuthCredential credential) async {
          await _signIn(credential);
        },

        verificationFailed: (FirebaseAuthException e) {
          if (!mounted) return;
          setState(() {
            _isSending = false;
            _errorText = e.message ?? 'OTP could not be sent.';
          });
        },

        codeSent: (String verificationId, int? resendToken) {
          if (!mounted) return;
          setState(() {
            _verificationId = verificationId;
            _resendToken = resendToken;
            _otpSent = true;
            _isSending = false;
            _errorText = null;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('OTP sent to your phone number.'),
            ),
          );
        },

        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _errorText = 'Something went wrong. Please try again.';
      });
    }
  }

  Future<void> _verifyOtp() async {
    final otp = _otpController.text.trim();

    if (_verificationId == null || !RegExp(r'^\d{6}$').hasMatch(otp)) {
      setState(() {
        _errorText = 'Please enter the 6-digit OTP.';
      });
      return;
    }

    final credential = PhoneAuthProvider.credential(
      verificationId: _verificationId!,
      smsCode: otp,
    );

    await _signIn(credential);
  }

  Future<void> _signIn(PhoneAuthCredential credential) async {
    if (_isVerifying) return;

    setState(() {
      _isVerifying = true;
      _errorText = null;
    });

    try {
      final result = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );

      if (!mounted) return;

      final user = result.user;
      if (user == null) {
        throw Exception('User verification failed.');
      }

      context.read<AppState>().loginWithFirebaseUser(
        firebaseUser: user,
        name: _nameController.text,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _isVerifying = false;
        _errorText = e.message ?? 'OTP verification failed.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isVerifying = false;
        _errorText = 'Login failed. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.deepHero,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: AppGradients.primary,
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      color: Colors.white,
                      size: 44,
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'DilSe Baat',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Heartfelt Voice, Video & Chat Companions',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white),
                  ),

                  const SizedBox(height: 28),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Welcome Back',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const SizedBox(height: 6),

                        const Text(
                          'Sign in with your mobile number.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),

                        const SizedBox(height: 20),

                        TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Your Name',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                        ),

                        const SizedBox(height: 14),

                        TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          enabled: !_otpSent,
                          decoration: const InputDecoration(
                            labelText: 'Mobile Number (+91...)',
                            prefixIcon: Icon(Icons.phone_android),
                          ),
                        ),

                        if (_otpSent) ...[
                          const SizedBox(height: 14),

                          TextField(
                            controller: _otpController,
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            decoration: const InputDecoration(
                              labelText: 'Enter 6-digit OTP',
                              prefixIcon: Icon(Icons.lock_outline),
                              counterText: '',
                            ),
                          ),
                        ],

                        if (_errorText != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            _errorText!,
                            style: const TextStyle(
                              color: AppColors.rosePink,
                              fontSize: 13,
                            ),
                          ),
                        ],

                        const SizedBox(height: 20),

                        if (!_otpSent)
                          GradientButton(
                            label: _isSending
                                ? 'Sending OTP...'
                                : 'Send OTP',
                            icon: Icons.sms_outlined,
                            onPressed: _isSending
                                ? null
                                : () => _sendOtp(),
                          )
                        else
                          Column(
                            children: [
                              GradientButton(
                                label: _isVerifying
                                    ? 'Verifying...'
                                    : 'Verify & Login',
                                icon: Icons.login_rounded,
                                onPressed: _isVerifying
                                    ? null
                                    : _verifyOtp,
                              ),

                              const SizedBox(height: 10),

                              TextButton(
                                onPressed: _isSending
                                    ? null
                                    : () => _sendOtp(resend: true),
                                child: const Text('Resend OTP'),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'DilSe Baat',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
