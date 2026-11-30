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
import '../widgets/social_buttons.dart';

class RegisterView extends ConsumerStatefulWidget {
  const RegisterView({super.key});

  @override
  ConsumerState<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends ConsumerState<RegisterView> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _email = TextEditingController();
  final _mobile = TextEditingController();
  String? _localError;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _email.dispose();
    _mobile.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_username.text.trim().isEmpty ||
        _email.text.trim().isEmpty ||
        _password.text.isEmpty) {
      setState(
        () => _localError = 'Username, e-mail and password are required.',
      );
      return;
    }
    setState(() => _localError = null);
    final ok = await ref
        .read(authProvider.notifier)
        .register(
          email: _email.text,
          password: _password.text,
          username: _username.text,
          mobile: _mobile.text,
        );
    if (ok && mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeView()),
        (_) => false,
      );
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
                          'Create account',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 36),
                        NeumorphicTextField(
                          controller: _username,
                          hint: 'Username',
                          icon: LucideIcons.user,
                        ),
                        const SizedBox(height: 20),
                        NeumorphicTextField(
                          controller: _password,
                          hint: 'Password',
                          icon: LucideIcons.lock,
                          obscure: true,
                        ),
                        const SizedBox(height: 20),
                        NeumorphicTextField(
                          controller: _email,
                          hint: 'E-mail',
                          icon: LucideIcons.mail,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 20),
                        NeumorphicTextField(
                          controller: _mobile,
                          hint: 'Mobile',
                          icon: LucideIcons.smartphone,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 32),
                        AuthErrorText(_localError ?? auth.error),
                        AuthActionRow(
                          label: 'Create',
                          loading: auth.isLoading,
                          onTap: _submit,
                        ),
                        const Spacer(),
                        const Padding(
                          padding: EdgeInsets.only(top: 24, bottom: 24),
                          child: Column(
                            children: [
                              Text(
                                'Or create account using social media',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              SizedBox(height: 16),
                              SocialButtons(),
                            ],
                          ),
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
