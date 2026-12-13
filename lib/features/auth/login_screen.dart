import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/auth_service.dart';
import '../../core/models/app_user.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isSignUp = true;
  AccountType _accountType = AccountType.company;
  bool _loading = false;
  String? _error;

  bool get _isCompany => _accountType == AccountType.company;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;
      final AppUser user;
      if (_isSignUp) {
        user = await AuthService.signUp(
          name: _nameController.text.trim(),
          email: email,
          password: password,
          accountType: _accountType,
        );
      } else {
        user = await AuthService.logIn(email: email, password: password);
      }
      if (!mounted) return;
      final route = user.accountType == AccountType.company
          ? AppRoutes.companyHome
          : AppRoutes.candidateHome;
      Navigator.pushNamedAndRemoveUntil(context, route, (r) => false);
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = _messageFor(e));
    } on FirebaseException catch (e) {
      // Firestore problem, for example permission-denied from the rules.
      if (mounted) {
        setState(() => _error = 'Could not reach the database (${e.code}).');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forgotPassword() async {
    final email = _emailController.text.trim();
    if (!email.contains('@')) {
      setState(() => _error = 'Type your email above first, then tap Forgot.');
      return;
    }
    try {
      await AuthService.sendPasswordReset(email);
      if (!mounted) return;
      setState(() => _error = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Password reset email sent to $email')),
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = _messageFor(e));
    }
  }

  String _messageFor(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account with this email already exists. Try logging in.';
      case 'invalid-email':
        return "That email address doesn't look right.";
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return 'Email or password is incorrect.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a bit and try again.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'profile-missing':
        return "We couldn't find your profile. Please create a new account.";
      default:
        return e.message ?? 'Something went wrong (${e.code}).';
    }
  }

  void _setMode(bool isSignUp) {
    setState(() {
      _isSignUp = isSignUp;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.indigo,
                    borderRadius: BorderRadius.circular(AppSpacing.radius),
                  ),
                  child: const Icon(Icons.verified_user, color: AppColors.white),
                ),
                const SizedBox(height: AppSpacing.l),
                Text('Hiring Screener', style: text.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  'AI-powered take-home projects & unbiased code grading.',
                  style: text.bodyMedium?.copyWith(color: AppColors.grey),
                ),
                const SizedBox(height: AppSpacing.l),
                _ModeToggle(isSignUp: _isSignUp, onChanged: _setMode),
                const SizedBox(height: AppSpacing.l),

                // Only when creating an account: company or candidate, and name.
                if (_isSignUp) ...[
                  Text('I am joining as a', style: text.bodyMedium),
                  const SizedBox(height: AppSpacing.s),
                  Row(
                    children: [
                      Expanded(
                        child: _TypeCard(
                          icon: Icons.business,
                          title: 'Company',
                          subtitle: 'Post roles & screen',
                          selected: _isCompany,
                          onTap: () => setState(
                              () => _accountType = AccountType.company),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.m),
                      Expanded(
                        child: _TypeCard(
                          icon: Icons.laptop_mac,
                          title: 'Candidate',
                          subtitle: 'Build & get ranked',
                          selected: !_isCompany,
                          onTap: () => setState(
                              () => _accountType = AccountType.candidate),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.l),
                  _label(context, _isCompany ? 'Company name' : 'Full name'),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter a name'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.l),
                ],

                _label(context,
                    _isSignUp && _isCompany ? 'Work email' : 'Email'),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Please enter a valid email'
                      : null,
                ),
                const SizedBox(height: AppSpacing.l),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Password',
                        style: text.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w500)),
                    if (!_isSignUp)
                      TextButton(
                        onPressed: _forgotPassword,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Forgot?'),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  validator: (v) => (v == null || v.length < 6)
                      ? 'At least 6 characters'
                      : null,
                ),

                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.m),
                  Text(_error!,
                      style: const TextStyle(
                          fontSize: 14, color: AppColors.red)),
                ],

                const SizedBox(height: AppSpacing.l * 2),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    child: _loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : Text(_isSignUp ? 'Create account' : 'Log in'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(fontWeight: FontWeight.w500),
      ),
    );
  }
}

/// The "Create Account | Log In" switch at the top.
class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.isSignUp, required this.onChanged});

  final bool isSignUp;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
      ),
      child: Row(
        children: [
          _tab('Create Account', isSignUp, () => onChanged(true)),
          _tab('Log In', !isSignUp, () => onChanged(false)),
        ],
      ),
    );
  }

  Widget _tab(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.slate : AppColors.grey,
            ),
          ),
        ),
      ),
    );
  }
}

/// One of the two "Company / Candidate" cards.
class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radius),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.indigo.withValues(alpha: 0.06)
              : AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          border: Border.all(
            color: selected ? AppColors.indigo : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: AppColors.indigo),
                Icon(
                  selected ? Icons.check_circle : Icons.circle_outlined,
                  size: 20,
                  color: selected ? AppColors.indigo : AppColors.border,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            Text(title,
                style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
            Text(subtitle, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}
