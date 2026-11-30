import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/views/home_view.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_action_row.dart';
import '../widgets/auth_blob.dart';
import '../widgets/auth_error_text.dart';
import '../widgets/neumorphic_text_field.dart';
import 'register_view.dart';

class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _localError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _localError = 'Enter your e-mail and password.');
      return;
    }
    setState(() => _localError = null);
    final ok = await ref
        .read(authProvider.notifier)
        .login(_email.text, _password.text);
    if (ok && mounted) {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const HomeView()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned(
            top: 0,
            left: 0,
            child: AuthBlob(position: BlobPosition.top),
          ),
          const Positioned(
            bottom: 0,
            left: 0,
            child: AuthBlob(position: BlobPosition.bottomLeft),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 36),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        const SizedBox(height: 70),
                        const Text(
                          'Hello',
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Sign in to your account',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 40),
                        NeumorphicTextField(
                          controller: _email,
                          hint: 'E-mail',
                          icon: LucideIcons.mail,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 22),
                        NeumorphicTextField(
                          controller: _password,
                          hint: 'Password',
                          icon: LucideIcons.lock,
                          obscure: true,
                        ),
                        const SizedBox(height: 14),
                        const Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'Forgot your password?',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                        AuthErrorText(_localError ?? auth.error),
                        AuthActionRow(
                          label: 'Sign in',
                          loading: auth.isLoading,
                          onTap: _submit,
                        ),
                        const Spacer(),
                        const Padding(
                          padding: EdgeInsets.only(bottom: 24, top: 24),
                          child: _CreateAccountText(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateAccountText extends StatelessWidget {
  const _CreateAccountText();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          "Don't have an account? ",
          style: TextStyle(fontSize: 12, color: AppColors.textPrimary),
        ),
        GestureDetector(
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const RegisterView())),
          child: const Text(
            'Create',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textPrimary,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}
