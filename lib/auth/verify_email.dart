import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/app_colors.dart';
import '../providers/user_provider.dart';

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  Timer? _timer;
  bool _resendCooldown = false;
  int _countdown = 0;

  @override
  void initState() {
    super.initState();
    _startPolling();
  }

  void _startPolling() {
    _timer = Timer.periodic(const Duration(seconds: 4), (_) async {
      await FirebaseAuth.instance.currentUser?.reload();
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && user.emailVerified) {
        _timer?.cancel();
        await ref.read(userProvider.notifier).fetchUser(user.uid);
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/home');
      }
    });
  }

  Future<void> _resend() async {
    if (_resendCooldown) return;
    try {
      await FirebaseAuth.instance.currentUser?.sendEmailVerification();
      _showSnack('Verification email sent!');
      setState(() { _resendCooldown = true; _countdown = 30; });
      Timer.periodic(const Duration(seconds: 1), (t) {
        setState(() => _countdown--);
        if (_countdown <= 0) { t.cancel(); setState(() => _resendCooldown = false); }
      });
    } catch (e) {
      _showSnack('Could not send email. Try again.');
    }
  }

  Future<void> _logout() async {
    _timer?.cancel();
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.bgAccent,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.primary),
                ),
                child: const Icon(Icons.mark_email_unread_rounded,
                    size: 40, color: AppColors.light),
              ),
              const SizedBox(height: 24),
              const Text('Verify your email',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  )),
              const SizedBox(height: 12),
              Text(
                'We sent a verification link to\n$email\n\nOpen it to activate your account.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 14, height: 1.6),
              ),
              const SizedBox(height: 32),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
              ),
              const SizedBox(height: 10),
              const Text('Checking automatically…',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _resendCooldown ? null : _resend,
                child: Text(_resendCooldown
                    ? 'Resend in ${_countdown}s'
                    : 'Resend Email'),
              ),
              const SizedBox(height: 14),
              TextButton(
                onPressed: _logout,
                child: const Text('Back to Login',
                    style: TextStyle(color: AppColors.textMuted)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}