import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firestore_transfer_data_source.dart';
import '../models/transfer_model.dart';

/// Helper class para crear transferencias en Firebase de manera fácil
class FirebaseTransferHelper {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  FirebaseTransferHelper(this._db, this._auth);

  String get _currentUserId => _auth.currentUser?.uid ?? '';

  /// Crear una transferencia de gasto
  Future<TransferModel> createExpense({
    required String title,
    required double amount,
    required String category,
    required String description,
    String? cardId,
    String? referenceNumber,
    String? cardUsed,
    String time = '12:00 PM',
  }) async {
    final now = DateTime.now();
    final date = _formatDate(now);

    final transferModel = TransferModel(
      id: '',
      userId: _currentUserId,
      title: title,
      date: date,
      time: time,
      amount: -amount.abs(), // Negativo para gastos
      category: category,
      type: 'expense',
      referenceNumber:
          referenceNumber ?? 'EXP-${DateTime.now().millisecondsSinceEpoch}',
      cardId: cardId,
      cardUsed: cardUsed ?? 'Henry Peralta •••• 3456',
      description: description,
      createdAt: now,
    );

    return _saveTransfer(transferModel);
  }

  /// Crear una transferencia de ingreso
  Future<TransferModel> createIncome({
    required String title,
    required double amount,
    required String description,
    String? cardId,
    String? referenceNumber,
    String? cardUsed,
    String time = '12:00 PM',
  }) async {
    final now = DateTime.now();
    final date = _formatDate(now);

    final transferModel = TransferModel(
      id: '',
      userId: _currentUserId,
      title: title,
      date: date,
      time: time,
      amount: amount.abs(), // Positivo para ingresos
      category: 'all',
      type: 'income',
      referenceNumber:
          referenceNumber ?? 'INC-${DateTime.now().millisecondsSinceEpoch}',
      cardId: cardId,
      cardUsed: cardUsed ?? 'Henry Peralta •••• 3456',
      description: description,
      createdAt: now,
    );

    return _saveTransfer(transferModel);
  }

  /// Crear una transferencia bancaria
  Future<TransferModel> createBankTransfer({
    required String title,
    required double amount,
    required String description,
    String? cardId,
    String? referenceNumber,
    String? cardUsed,
    String time = '12:00 PM',
  }) async {
    final now = DateTime.now();
    final date = _formatDate(now);

    final transferModel = TransferModel(
      id: '',
      userId: _currentUserId,
      title: title,
      date: date,
      time: time,
      amount: -amount.abs(),
      category: 'all',
      type: 'expense',
      referenceNumber:
          referenceNumber ?? 'TRF-${DateTime.now().millisecondsSinceEpoch}',
      cardId: cardId,
      cardUsed: cardUsed ?? 'Henry Peralta •••• 3456',
      description: description,
      createdAt: now,
    );

    return _saveTransfer(transferModel);
  }

  /// Guardar transferencia en Firestore
  Future<TransferModel> _saveTransfer(TransferModel transfer) =>
      FirestoreTransferDataSource(_db, _auth).createTransfer(transfer);

  /// Formatear fecha
  String _formatDate(DateTime date) {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    final twoDaysAgo = today.subtract(const Duration(days: 2));

    if (date.year == today.year &&
        date.month == today.month &&
        date.day == today.day) {
      return 'Today';
    } else if (date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day) {
      return 'Yesterday';
    } else if (date.year == twoDaysAgo.year &&
        date.month == twoDaysAgo.month &&
        date.day == twoDaysAgo.day) {
      return '2 days ago';
    } else {
      return '${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}.${date.year}';
    }
  }
}
