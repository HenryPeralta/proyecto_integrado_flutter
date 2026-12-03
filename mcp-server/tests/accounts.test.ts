import { describe, expect, it } from 'vitest';

import {
  AccountDomainError,
  AccountRecord,
  AccountRepository,
  AccountTransactionFact,
  requireAccount,
  summarizeTransactions,
} from '../src/domain/accounts.js';

const account: AccountRecord = {
  id: 'account-1',
  kind: 'monetary',
  status: 'active',
  currency: 'USD',
};

const transactions: AccountTransactionFact[] = [
  {
    type: 'income',
    category: null,
    amount: 1000,
    occurredAt: new Date('2026-12-02T10:00:00Z'),
  },
  {
    type: 'expense',
    category: 'Food',
    amount: 120.5,
    occurredAt: new Date('2026-12-03T10:00:00Z'),
  },
  {
    type: 'expense',
    category: 'Services',
    amount: 80,
    occurredAt: new Date('2026-12-04T10:00:00Z'),
  },
  {
    type: 'expense',
    category: 'Travel',
    amount: 999,
    occurredAt: new Date('2026-11-29T10:00:00Z'),
  },
];

describe('account domain', () => {
  it('calculates only period totals and category aggregates', () => {
    const summary = summarizeTransactions(
      account,
      transactions,
      'month',
      new Date('2026-12-15T12:00:00Z'),
    );

    expect(summary.income).toBe(1000);
    expect(summary.expenses).toBe(200.5);
    expect(summary.netCashflow).toBe(799.5);
    expect(summary.categoryExpenses).toEqual({
      Food: 120.5,
      Health: 0,
      Travel: 0,
      Services: 80,
      Other: 0,
    });
    expect(summary.dataMode).toBe('user-aggregated');
    expect(summary).not.toHaveProperty('accountId');
    expect(summary).not.toHaveProperty('balance');
  });

  it('does not disclose transactions outside the selected week', () => {
    const summary = summarizeTransactions(
      account,
      transactions,
      'week',
      new Date('2026-12-02T12:00:00Z'),
    );

    expect(summary.expenses).toBe(200.5);
    expect(summary.categoryExpenses.Travel).toBe(0);
  });

  it('scopes account lookup to the authenticated user and reports missing accounts', async () => {
    const repository: AccountRepository = {
      async getAccount(userId, accountId) {
        if (userId === 'user-1' && accountId === account.id) return account;
        return null;
      },
      async getTransactionFacts() {
        return [];
      },
    };

    await expect(
      requireAccount(repository, 'other-user', account.id),
    ).rejects.toMatchObject<AccountDomainError>({
      code: 'ACCOUNT_NOT_FOUND',
    });
  });
});
