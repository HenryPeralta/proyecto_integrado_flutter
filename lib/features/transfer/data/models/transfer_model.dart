import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;

import '../../../home/domain/entities/transaction.dart';

class TransferModel {
  final String id;
  final String userId;
  final String title;
  final String date;
  final String time;
  final double amount;
  final String category;
  final String type; // 'income' o 'expense'
  final String? referenceNumber;
  final String? accountId;
  final String? accountNumber;
  final String? cardId;
  final String? cardUsed;
  final String? description;
  final DateTime createdAt;

  TransferModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.date,
    required this.time,
    required this.amount,
    required this.category,
    required this.type,
    this.referenceNumber,
    this.accountId,
    this.accountNumber,
    this.cardId,
    this.cardUsed,
    this.description,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'id': id,
      'userId': userId,
      'title': title,
      'date': date,
      'time': time,
      'amount': amount,
      'category': category,
      'type': type,
      'referenceNumber': referenceNumber,
      'accountId': accountId,
      'accountNumber': accountNumber,
      'description': description,
      'createdAt': createdAt,
    };
    if (cardId != null) map['cardId'] = cardId;
    if (cardUsed != null) map['cardUsed'] = cardUsed;
    return map;
  }

  factory TransferModel.fromMap(Map<String, dynamic> map) {
    // Convertir Timestamp a String si es necesario
    String formatDate(dynamic dateValue) {
      if (dateValue == null) return '';
      if (dateValue is Timestamp) {
        return dateValue.toDate().toString().split(
          ' ',
        )[0]; // Formato: YYYY-MM-DD
      }
      if (dateValue is DateTime) {
        return dateValue.toString().split(' ')[0];
      }
      return dateValue.toString();
    }

    String formatTime(dynamic timeValue) {
      if (timeValue == null) return '';
      if (timeValue is Timestamp) {
        return timeValue
            .toDate()
            .toString()
            .split(' ')[1]
            .substring(0, 5); // HH:mm
      }
      if (timeValue is DateTime) {
        return timeValue.toString().split(' ')[1].substring(0, 5);
      }
      return timeValue.toString();
    }

    return TransferModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      date: formatDate(map['date']),
      time: formatTime(map['time']),
      amount: (map['amount'] ?? 0).toDouble(),
      category: map['category'] ?? 'all',
      type: map['type'] ?? 'expense',
      referenceNumber: map['referenceNumber'],
      accountId: map['accountId'],
      accountNumber: map['accountNumber'],
      cardId: map['cardId'],
      cardUsed: map['cardUsed'],
      description: map['description'],
      createdAt: map['createdAt'] is DateTime
          ? map['createdAt']
          : map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.parse(
              map['createdAt'] ?? DateTime.now().toIso8601String(),
            ),
    );
  }

  Transaction toEntity() {
    return Transaction(
      id: id,
      title: title,
      date: date,
      time: time,
      amount: type == 'income' ? amount : -amount,
      category: _stringToCategory(category),
      type: type == 'income' ? TransactionType.income : TransactionType.expense,
      referenceNumber: referenceNumber,
      accountId: accountId,
      accountNumber: accountNumber,
      cardId: cardId,
      cardUsed: cardUsed,
      description: description,
      createdAt: createdAt,
    );
  }

  static TransactionCategory _stringToCategory(String category) {
    return switch (category) {
      'health' => TransactionCategory.health,
      'travel' => TransactionCategory.travel,
      'food' => TransactionCategory.food,
      'services' => TransactionCategory.services,
      _ => TransactionCategory.all,
    };
  }

  static String categoryToString(TransactionCategory category) {
    return switch (category) {
      TransactionCategory.health => 'health',
      TransactionCategory.travel => 'travel',
      TransactionCategory.food => 'food',
      TransactionCategory.services => 'services',
      TransactionCategory.all => 'all',
    };
  }
}
