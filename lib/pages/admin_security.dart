import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/admin_config.dart';
import '../theme/app_theme.dart';

class AdminSecurityTab extends StatefulWidget {
  const AdminSecurityTab({super.key});

  @override
  State<AdminSecurityTab> createState() => _AdminSecurityTabState();
}

class _AdminSecurityTabState extends State<AdminSecurityTab> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  bool _visible = false;
  bool _success = false;
  String? _message;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String _errorText(FirebaseAuthException error) {
    switch (error.code) {
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'The current password is incorrect.';
      case 'weak-password':
        return 'The new password does not meet your Firebase password policy.';
      case 'requires-recent-login':
      case 'user-token-expired':
        return 'Please sign out, sign in again, and retry.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      default:
        return 'Could not change the password. Please try again.';
    }
  }

  Future<void> _changePassword() async {
    if (_busy || !(_form.currentState?.validate() ?? false)) return;
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email;
    if (adminUid.isEmpty ||
        user == null ||
        user.uid != adminUid ||
        email == null) {
      setState(() {
        _success = false;
        _message = 'Administrator sign-in required.';
      });
      return;
    }
    final currentPassword = _current.text;
    final newPassword = _next.text;
    setState(() {
      _busy = true;
      _success = false;
      _message = null;
    });
    try {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      if (FirebaseAuth.instance.currentUser?.uid != adminUid) {
        if (mounted) {
          setState(
              () => _message = 'Your session changed. Please sign in again.');
        }
        return;
      }
      await user.updatePassword(newPassword);
      if (!mounted) return;
      _current.clear();
      _next.clear();
      _confirm.clear();
      setState(() {
        _visible = false;
        _success = true;
        _message = 'Password updated. Use your new password to sign in.';
      });
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() => _message = _errorText(error));
    } catch (_) {
      if (mounted) {
        setState(() => _message =
            'Could not confirm the password change. Check your connection.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String label,
    required String? Function(String?) validator,
    required String autofillHint,
  }) =>
      TextFormField(
        controller: controller,
        enabled: !_busy,
        obscureText: !_visible,
        autocorrect: false,
        enableSuggestions: false,
        autofillHints: [autofillHint],
        decoration: InputDecoration(labelText: label),
        validator: validator,
        autovalidateMode: AutovalidateMode.onUnfocus,
      );

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.all(24) + MediaQuery.paddingOf(context),
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ACCOUNT / SECURITY',
                    style: TextStyle(
                        color: AppTheme.accent,
                        fontSize: 12,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text('Change password',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(
                    'Signed in as ${FirebaseAuth.instance.currentUser?.email ?? adminEmail}'),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                      color: AppTheme.surface,
                      border: Border.all(color: AppTheme.border),
                      borderRadius: BorderRadius.circular(20)),
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _passwordField(
                            controller: _current,
                            label: 'Current password',
                            autofillHint: AutofillHints.password,
                            validator: (value) => value == null || value.isEmpty
                                ? 'Enter your current password'
                                : null),
                        const SizedBox(height: 16),
                        _passwordField(
                            controller: _next,
                            label: 'New password',
                            autofillHint: AutofillHints.newPassword,
                            validator: (value) {
                              if (value == null || value.length < 6) {
                                return 'Use at least 6 characters';
                              }
                              if (value == _current.text) {
                                return 'Choose a different password';
                              }
                              return null;
                            }),
                        const SizedBox(height: 16),
                        _passwordField(
                            controller: _confirm,
                            label: 'Confirm new password',
                            autofillHint: AutofillHints.newPassword,
                            validator: (value) => value == null ||
                                    value.isEmpty ||
                                    value != _next.text
                                ? 'Passwords do not match'
                                : null),
                        Material(
                          type: MaterialType.transparency,
                          child: SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Show passwords'),
                            value: _visible,
                            onChanged: _busy
                                ? null
                                : (value) => setState(() => _visible = value),
                          ),
                        ),
                        const Text(
                            'Use a unique password of 12 or more characters. Your Firebase password policy still applies.'),
                        if (_message != null) ...[
                          const SizedBox(height: 16),
                          Semantics(
                              liveRegion: true,
                              child: Text(_message!,
                                  style: TextStyle(
                                      color: _success
                                          ? const Color(0xFF8BE1A0)
                                          : const Color(0xFFFF7777)))),
                        ],
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: _busy ? null : _changePassword,
                          icon: const Icon(Icons.lock_reset),
                          label: Text(_busy ? 'Updating…' : 'Update password'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
