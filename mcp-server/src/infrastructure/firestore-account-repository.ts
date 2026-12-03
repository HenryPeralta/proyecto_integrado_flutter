import { Firestore, Timestamp } from 'firebase-admin/firestore';

import {
  AccountDomainError,
  AccountRecord,
  AccountRepository,
  AccountTransactionFact,
  TransactionCategory,
} from '../domain/accounts.js';

const transactionFields = [
  'amount',
  'category',
  'createdAt',
  'date',
  'description',
  'time',
  'type',
];

export class FirestoreAccountRepository implements AccountRepository {
  constructor(private readonly firestore: Firestore) {}

  async getAccount(
    userId: string,
    accountId: string,
  ): Promise<AccountRecord | null> {
    const snapshot = await this.firestore
      .collection('users')
      .doc(userId)
      .collection('products')
      .doc(accountId)
      .get();
    const data = snapshot.data();
    if (!snapshot.exists || !data) return null;

    const kind = data['accountType'];
    if (kind !== 'monetary' && kind !== 'savings') {
      throw new AccountDomainError(
        'ACCOUNT_DATA_INVALID',
        'Configura accountType como "monetary" o "savings" en el documento de la cuenta.',
      );
    }

    const statusValue = data['status'];
    const status =
      typeof statusValue === 'string' ? statusValue.toLowerCase() : 'active';
    if (status !== 'active' && status !== 'inactive') {
      throw new AccountDomainError(
        'ACCOUNT_DATA_INVALID',
        'El estado de la cuenta debe ser "active" o "inactive".',
      );
    }

    const currencyValue = data['currency'];
    const currency =
      typeof currencyValue === 'string' && /^[A-Z]{3}$/.test(currencyValue)
        ? currencyValue
        : 'USD';

    return {
      id: snapshot.id,
      kind,
      status,
      currency,
    };
  }

  async getTransactionFacts(
    userId: string,
    accountId: string,
  ): Promise<AccountTransactionFact[]> {
    const transactionsRef = this.firestore
      .collection('users')
      .doc(userId)
      .collection('transactions');
    const selectedFields = transactionsRef.select(...transactionFields);
    const [accountMatches, legacyMatches] = await Promise.all([
      selectedFields.where('accountId', '==', accountId).get(),
      selectedFields.where('cardId', '==', accountId).get(),
    ]);

    const uniqueDocuments = new Map(
      [...accountMatches.docs, ...legacyMatches.docs].map((document) => [
        document.id,
        document,
      ]),
    );

    return [...uniqueDocuments.values()].map((document) => {
      const data = document.data();
      const typeValue = data['type'];
      if (typeValue !== 'income' && typeValue !== 'expense') {
        throw new AccountDomainError(
          'ACCOUNT_DATA_INVALID',
          'Un movimiento asociado tiene un tipo distinto de income o expense.',
        );
      }

      const amountValue = data['amount'];
      if (typeof amountValue !== 'number' || !Number.isFinite(amountValue)) {
        throw new AccountDomainError(
          'ACCOUNT_DATA_INVALID',
          'Un movimiento asociado no tiene un monto válido.',
        );
      }

      return {
        type: typeValue,
        category: resolveCategory(data['category'], data['description']),
        amount: Math.abs(amountValue),
        occurredAt: resolveDate(
          data['createdAt'],
          data['date'],
          data['time'],
        ),
      };
    });
  }
}

function resolveCategory(
  categoryValue: unknown,
  descriptionValue: unknown,
): TransactionCategory | null {
  if (typeof categoryValue === 'string') {
    switch (categoryValue.toLowerCase()) {
      case 'food':
        return 'Food';
      case 'health':
        return 'Health';
      case 'travel':
        return 'Travel';
      case 'services':
        return 'Services';
    }
  }

  if (
    typeof descriptionValue === 'string' &&
    descriptionValue.toLowerCase().startsWith('pago simulado a ')
  ) {
    return 'Services';
  }

  return 'Other';
}

function resolveDate(
  createdAtValue: unknown,
  dateValue: unknown,
  timeValue: unknown,
): Date {
  if (createdAtValue instanceof Timestamp) {
    return createdAtValue.toDate();
  }
  if (createdAtValue instanceof Date) {
    return createdAtValue;
  }
  if (typeof createdAtValue === 'string') {
    const createdAt = new Date(createdAtValue);
    if (!Number.isNaN(createdAt.getTime())) return createdAt;
  }

  if (typeof dateValue === 'string') {
    const time =
      typeof timeValue === 'string' && /^\d{2}:\d{2}/.test(timeValue)
        ? timeValue.slice(0, 5)
        : '00:00';
    const date = new Date(`${dateValue}T${time}:00Z`);
    if (!Number.isNaN(date.getTime())) return date;
  }

  throw new AccountDomainError(
    'ACCOUNT_DATA_INVALID',
    'Un movimiento asociado no tiene una fecha válida.',
  );
}
