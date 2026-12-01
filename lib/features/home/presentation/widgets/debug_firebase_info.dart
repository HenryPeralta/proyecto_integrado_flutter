import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Widget de debug para ver información del usuario y la conexión a Firebase
/// 
/// USO:
/// 1. Importa este archivo en tu home_view.dart o transactions_view.dart
/// 2. Agrega este widget temporalmente para debug:
/// 
///    DebugFirebaseInfo()
/// 
/// 3. Verifica que el UID que ves en pantalla coincida exactamente con:
///    - El UID en Firebase Console
///    - El UID en Firestore (campo userId en el documento)

class DebugFirebaseInfo extends StatelessWidget {
  const DebugFirebaseInfo({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🔍 DEBUG - Firebase Info',
            style: TextStyle(
              color: Colors.amber,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          _DebugRow(
            label: 'UID:',
            value: user?.uid ?? 'No logged in',
          ),
          _DebugRow(
            label: 'Email:',
            value: user?.email ?? 'No email',
          ),
          _DebugRow(
            label: 'Logged In:',
            value: user != null ? 'YES ✅' : 'NO ❌',
          ),
          const SizedBox(height: 8),
          const Text(
            '📍 Firestore Path esperada:',
            style: TextStyle(color: Colors.grey, fontSize: 11),
          ),
          Text(
            'users/${user?.uid ?? "UID_HERE"}/transactions',
            style: const TextStyle(
              color: Colors.amber,
              fontSize: 10,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}

class _DebugRow extends StatelessWidget {
  final String label;
  final String value;

  const _DebugRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 11,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
