import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/firebase_service.dart';
import '../utils/constants.dart';

/// Demo login: pick a role (Intern / Admin), enter a name + email and go.
/// No Firebase Auth — the profile is upserted into the `users` collection
/// so admins can assign tasks to interns.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _isAdmin = false;
  bool _seeding = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  void _selectRole({required bool admin}) {
    setState(() {
      _isAdmin = admin;
      if (admin) {
        _nameCtrl.text = 'Admin';
        _emailCtrl.text = 'admin@internee.pk';
      } else {
        _nameCtrl.clear();
        _emailCtrl.clear();
      }
    });
  }

  Future<void> _signIn() async {
    FocusScope.of(context).unfocus();
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    if (name.isEmpty || !email.contains('@')) {
      _showSnack('Please enter your name and a valid email.', AppColors.danger);
      return;
    }
    final error = await context.read<AuthProvider>().signIn(
      name: name,
      email: email,
      role: _isAdmin ? 'admin' : 'intern',
    );
    if (error != null && mounted) {
      _showSnack('Sign-in failed: $error', AppColors.danger);
    }
    // On success the AuthGate swaps to the dashboard automatically.
  }

  Future<void> _seedDemoData() async {
    // Guard against double taps — the button is also disabled while seeding.
    if (_seeding) return;

    setState(() => _seeding = true);
    try {
      // The timeout guarantees the spinner resolves even if Firestore never
      // answers (e.g. the Cloud Firestore API is disabled for the project).
      await FirebaseService.instance
          .seedDemoData()
          .timeout(const Duration(seconds: 20));
      if (!mounted) return;
      _showSnack('Demo data loaded! You can now sign in.', AppColors.success);
    } catch (e) {
      if (!mounted) return;
      _showSnack(
        'Could not load demo data. Make sure Firestore is enabled in your '
        'Firebase Console (Build → Firestore Database → Create database → '
        'Test mode), then try again.\n\nDetails: $e',
        AppColors.danger,
        duration: const Duration(seconds: 6),
      );
    } finally {
      // CRITICAL: always release the spinner so the button can be retried.
      if (mounted) setState(() => _seeding = false);
    }
  }

  void _showSnack(String message, Color color,
      {Duration duration = const Duration(seconds: 3)}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: duration,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AuthProvider>().busy;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Animated logo (gentle floating loop) ──────────────
                  const _FloatingLogo()
                      .animate()
                      .fadeIn(duration: 600.ms)
                    ..slideY(
                        begin: 0.3,
                        end: 0,
                        duration: 600.ms,
                        curve: Curves.easeOutCubic),
                  const SizedBox(height: 22),

                  Text(
                    'Task Tracker',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 120.ms)
                    ..slideY(
                        begin: 0.3,
                        end: 0,
                        duration: 450.ms,
                        delay: 120.ms),
                  const SizedBox(height: 6),
                  Text(
                    'Internee.pk • Intern & Admin Portal',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.textMuted),
                  )
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 180.ms),
                  const SizedBox(height: 28),

                  // ── Role selector ────────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: _RoleCard(
                          title: 'Intern',
                          icon: Icons.person_outline_rounded,
                          selected: !_isAdmin,
                          onTap: () => _selectRole(admin: false),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _RoleCard(
                          title: 'Admin',
                          icon: Icons.admin_panel_settings_outlined,
                          selected: _isAdmin,
                          onTap: () => _selectRole(admin: true),
                        ),
                      ),
                    ],
                  )
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 240.ms)
                    ..slideY(
                        begin: 0.3,
                        end: 0,
                        duration: 450.ms,
                        delay: 240.ms),
                  const SizedBox(height: 20),

                  // ── Name & email fields ──────────────────────────────
                  TextField(
                    controller: _nameCtrl,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Full name',
                      prefixIcon:
                          Icon(Icons.badge_outlined, size: 20, color: AppColors.primary),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 300.ms)
                    ..slideY(
                        begin: 0.3,
                        end: 0,
                        duration: 450.ms,
                        delay: 300.ms),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _signIn(),
                    decoration: const InputDecoration(
                      hintText: 'Email',
                      prefixIcon:
                          Icon(Icons.mail_outline_rounded, size: 20, color: AppColors.primary),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 360.ms)
                    ..slideY(
                        begin: 0.3,
                        end: 0,
                        duration: 450.ms,
                        delay: 360.ms),
                  const SizedBox(height: 26),

                  // ── Sign-in button (micro-interaction + loading) ─────
                  _SignInButton(busy: busy, onPressed: _signIn)
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 420.ms)
                    ..slideY(
                        begin: 0.4,
                        end: 0,
                        duration: 450.ms,
                        delay: 420.ms),
                  const SizedBox(height: 8),

                  // ── Demo data helper ─────────────────────────────────
                  TextButton.icon(
                    onPressed: _seeding ? null : _seedDemoData,
                    icon: _seeding
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome, size: 18),
                    label: const Text('Load demo interns & tasks'),
                  ).animate().fadeIn(duration: 450.ms, delay: 480.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

}

/// Logo that gently floats up and down forever (implicit animation).
class _FloatingLogo extends StatefulWidget {
  const _FloatingLogo();

  @override
  State<_FloatingLogo> createState() => _FloatingLogoState();
}

class _FloatingLogoState extends State<_FloatingLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))
        ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final dy = -8 * math.sin(_controller.value * 2 * math.pi);
        return Transform.translate(offset: Offset(0, dy), child: child);
      },
      child: Container(
        width: 104,
        height: 104,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.4),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child:
            const Icon(Icons.task_alt_rounded, color: Colors.white, size: 54),
      ),
    );
  }
}

/// Selectable Intern / Admin card with animated color + glow.
class _RoleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: 1.5,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Icon(icon, size: 30, color: selected ? Colors.white : AppColors.primary),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gradient sign-in button with press-down scale and loading spinner.
class _SignInButton extends StatefulWidget {
  final bool busy;
  final VoidCallback onPressed;

  const _SignInButton({required this.busy, required this.onPressed});

  @override
  State<_SignInButton> createState() => _SignInButtonState();
}

class _SignInButtonState extends State<_SignInButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.busy ? null : widget.onPressed,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: _pressed ? 6 : 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: widget.busy
                  ? const SizedBox(
                      key: ValueKey('loading'),
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Sign In',
                      key: ValueKey('label'),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
