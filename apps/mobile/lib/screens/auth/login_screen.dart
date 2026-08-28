import 'package:flutter/material.dart';
import '../../design_system/components/app_button.dart';
import '../../design_system/components/app_text_field.dart';
import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_spacing.dart';
import '../../design_system/tokens/app_typography.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback? onLogin;
  final VoidCallback? onRegister;

  const LoginScreen({super.key, this.onLogin, this.onRegister});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _emailError;
  String? _passwordError;

  bool _validate() {
    setState(() {
      _emailError = _emailController.text.contains('@')
          ? null
          : 'Inserisci un indirizzo email valido';
      _passwordError = _passwordController.text.length >= 6
          ? null
          : 'La password deve avere almeno 6 caratteri';
    });
    return _emailError == null && _passwordError == null;
  }

  void _submit() {
    if (!_validate()) return;
    // TODO: chiama auth client
    widget.onLogin?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.xxl),
              Text('Bentornato', style: AppTypography.display),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Accedi per continuare.',
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppTextField(
                labelText: 'Email',
                hintText: 'tu@esempio.it',
                keyboardType: TextInputType.emailAddress,
                controller: _emailController,
                errorText: _emailError,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                labelText: 'Password',
                hintText: 'La tua password',
                obscureText: true,
                controller: _passwordController,
                errorText: _passwordError,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Accedi',
                onPressed: _submit,
                expanded: true,
              ),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: TextButton(
                  onPressed: () {
                    // TODO: navigazione password dimenticata
                  },
                  child: Text(
                    'Password dimenticata?',
                    style: AppTypography.bodyStrong,
                  ),
                ),
              ),
              const Spacer(),
              Center(
                child: TextButton(
                  onPressed: widget.onRegister,
                  child: Text(
                    'Non hai un account? Registrati',
                    style: AppTypography.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
