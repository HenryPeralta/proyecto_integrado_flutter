import 'package:flutter/material.dart';

class AuthErrorText extends StatelessWidget {
  final String? message;
  const AuthErrorText(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        message!,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 12, color: Color(0xFFC0392B)),
      ),
    );
  }
}
