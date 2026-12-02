import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design_system/components/app_button.dart';
import '../../design_system/components/app_snackbar.dart';
import '../../design_system/components/app_text_field.dart';
import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_spacing.dart';
import '../../design_system/tokens/app_typography.dart';
import '../../features/auth/providers/auth_providers.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  final VoidCallback? onRegister;
  final VoidCallback? onLogin;

  const RegisterScreen({super.key, this.onRegister, this.onLogin});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _emailError;
  String? _passwordError;
  String? _confirmError;
  bool _loading = false;

  bool _validate() {
    setState(() {
      _emailError = _emailController.text.contains('@')
          ? null
          : 'Inserisci un indirizzo email valido';
      _passwordError = _passwordController.text.length >= 6
          ? null
          : 'La password deve avere almeno 6 caratteri';
      _confirmError = _passwordController.text == _confirmController.text
          ? null
          : 'Le password non coincidono';
    });
    return _emailError == null && _passwordError == null && _confirmError == null;
  }

  Future<void> _submit() async {
    if (!_validate()) return;
    setState(() => _loading = true);
    await ref.read(authProvider.notifier).signUp(_emailController.text.trim(), _passwordController.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ref.read(authProvider).hasError) {
      AppSnackbar.show(context, 'Registrazione non riuscita: email già usata o server non raggiungibile', variant: AppSnackbarVariant.error);
    } else {
      widget.onRegister?.call();
    }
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
              Text('Crea il tuo account', style: AppTypography.display),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Inizia a costruire schemi con l\'AI.',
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
                hintText: 'Scegli una password sicura',
                obscureText: true,
                controller: _passwordController,
                errorText: _passwordError,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                labelText: 'Conferma password',
                hintText: 'Ripeti la password',
                obscureText: true,
                controller: _confirmController,
                errorText: _confirmError,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Registrati',
                isLoading: _loading,
                onPressed: _submit,
                expanded: true,
              ),
              const Spacer(),
              Center(
                child: TextButton(
                  onPressed: widget.onLogin,
                  child: Text(
                    'Hai già un account? Accedi',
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
