export type AccountKind = 'monetary' | 'savings';
export type AccountStatus = 'active' | 'inactive';
export type AnalysisPeriod = 'week' | 'month' | 'year';
export type TransactionCategory =
  | 'Food'
  | 'Health'
  | 'Travel'
  | 'Services'
  | 'Other';
export type TransactionType = 'income' | 'expense';

export interface AccountRecord {
  id: string;
  kind: AccountKind;
  status: AccountStatus;
  currency: string;
}

export interface AccountTransactionFact {
  type: TransactionType;
  category: TransactionCategory | null;
  amount: number;
  occurredAt: Date;
}

export interface AccountRepository {
  getAccount(userId: string, accountId: string): Promise<AccountRecord | null>;
  getTransactionFacts(
    userId: string,
    accountId: string,
  ): Promise<AccountTransactionFact[]>;
}

export class AccountDomainError extends Error {
  constructor(
    readonly code:
      | 'ACCOUNT_NOT_FOUND'
      | 'ACCOUNT_INACTIVE'
      | 'ACCOUNT_DATA_INVALID',
    message: string,
  ) {
    super(message);
    this.name = 'AccountDomainError';
  }
}

export function getPeriodRange(
  period: AnalysisPeriod,
  now: Date = new Date(),
): { start: Date; end: Date } {
  const utcDate = new Date(
    Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate()),
  );
  let start: Date;

  switch (period) {
    case 'week': {
      const daysSinceMonday = (utcDate.getUTCDay() + 6) % 7;
      start = new Date(utcDate);
      start.setUTCDate(start.getUTCDate() - daysSinceMonday);
      break;
    }
    case 'month':
      start = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), 1));
      break;
    case 'year':
      start = new Date(Date.UTC(now.getUTCFullYear(), 0, 1));
      break;
  }

  const end = new Date(start);
  switch (period) {
    case 'week':
      end.setUTCDate(end.getUTCDate() + 7);
      break;
    case 'month':
      end.setUTCMonth(end.getUTCMonth() + 1);
      break;
    case 'year':
      end.setUTCFullYear(end.getUTCFullYear() + 1);
      break;
  }

  return { start, end };
}

export function summarizeTransactions(
  account: AccountRecord,
  transactions: AccountTransactionFact[],
  period: AnalysisPeriod,
  now: Date = new Date(),
) {
  const { start, end } = getPeriodRange(period, now);
  const periodTransactions = transactions.filter(
    (transaction) =>
      transaction.occurredAt >= start && transaction.occurredAt < end,
  );
  const income = periodTransactions
    .filter((transaction) => transaction.type === 'income')
    .reduce((total, transaction) => total + transaction.amount, 0);
  const expenses = periodTransactions
    .filter((transaction) => transaction.type === 'expense')
    .reduce((total, transaction) => total + transaction.amount, 0);
  const categoryExpenses = Object.fromEntries(
    (['Food', 'Health', 'Travel', 'Services', 'Other'] as const).map(
      (category) => [
        category,
        periodTransactions
          .filter(
            (transaction) =>
              transaction.type === 'expense' &&
              transaction.category === category,
          )
          .reduce((total, transaction) => total + transaction.amount, 0),
      ],
    ),
  );
  const netCashflow = income - expenses;
  const savingsRate = income > 0 ? (netCashflow / income) * 100 : 0;
  const recommendations =
    income === 0 && expenses === 0
      ? ['No hay movimientos en este período; registra actividad para obtener un análisis.']
      : netCashflow < 0
        ? [
            'Los gastos superan los ingresos del período; revisa primero los gastos variables.',
            'Define un límite de gasto semanal y vuelve a evaluar el flujo.',
          ]
        : savingsRate < 20
          ? [
              'El flujo es positivo, pero la tasa de ahorro está por debajo del 20%; considera separar una cantidad fija al recibir ingresos.',
              'Revisa las categorías de mayor gasto y establece límites realistas.',
            ]
          : [
              'El flujo es positivo y la tasa de ahorro supera el 20%; considera mantener un ahorro periódico para un fondo de emergencia.',
              'Revisa el presupuesto periódicamente para conservar este margen.',
            ];

  return {
    period,
    accountKind: account.kind,
    currency: account.currency,
    income: roundMoney(income),
    expenses: roundMoney(expenses),
    netCashflow: roundMoney(netCashflow),
    savingsRate: Number(savingsRate.toFixed(2)),
    categoryExpenses: Object.fromEntries(
      Object.entries(categoryExpenses).map(([category, amount]) => [
        category,
        roundMoney(amount),
      ]),
    ),
    recommendations,
    dataMode: 'user-aggregated',
  };
}

export async function requireAccount(
  repository: AccountRepository,
  userId: string,
  accountId: string,
  requireActive = true,
): Promise<AccountRecord> {
  const account = await repository.getAccount(userId, accountId);
  if (!account) {
    throw new AccountDomainError(
      'ACCOUNT_NOT_FOUND',
      'No se encontró la cuenta en el perfil autenticado.',
    );
  }
  if (requireActive && account.status !== 'active') {
    throw new AccountDomainError(
      'ACCOUNT_INACTIVE',
      'La cuenta seleccionada no está activa.',
    );
  }
  return account;
}

function roundMoney(value: number): number {
  return Math.round((value + Number.EPSILON) * 100) / 100;
}
