import { Client, InMemoryTransport } from '@modelcontextprotocol/client';
import { describe, expect, it } from 'vitest';

import {
  AccountRecord,
  AccountRepository,
  AccountStatus,
  AccountTransactionFact,
} from '../src/domain/accounts.js';
import { createAccountMcpServer } from '../src/mcp/account-server.js';

const account: AccountRecord = {
  id: 'private-doc-id',
  kind: 'savings',
  status: 'active',
  currency: 'USD',
};

const facts: AccountTransactionFact[] = [
  {
    type: 'income',
    category: null,
    amount: 500,
    occurredAt: new Date(),
  },
  {
    type: 'expense',
    category: 'Food',
    amount: 125,
    occurredAt: new Date(),
  },
];

function createRepository(status: AccountStatus = 'active'): AccountRepository {
  return {
    async getAccount(userId, accountId) {
      if (userId !== 'authenticated-user' || accountId !== account.id) {
        return null;
      }
      return { ...account, status };
    },
    async getTransactionFacts(userId, accountId) {
      if (userId !== 'authenticated-user' || accountId !== account.id) {
        return [];
      }
      return facts;
    },
  };
}

describe('account MCP server', () => {
  it('exposes only read-only aggregate tools and calculates the selected account summary', async () => {
    const [clientTransport, serverTransport] =
      InMemoryTransport.createLinkedPair();
    const server = createAccountMcpServer(
      createRepository(),
      'authenticated-user',
      account.id,
      'month',
    );
    const client = new Client({
      name: 'account-server-test',
      version: '1.0.0',
    });

    try {
      await server.connect(serverTransport);
      await client.connect(clientTransport);

      const { tools } = await client.listTools();
      expect(tools.map((tool) => tool.name).sort()).toEqual([
        'analyze_account_cashflow',
        'get_account_transactions',
        'validate_and_get_account',
      ]);
      expect(tools.every((tool) => tool.annotations?.readOnlyHint)).toBe(true);

      const validationResult = await client.callTool({
        name: 'validate_and_get_account',
        arguments: {},
      });
      const [validationContent] = validationResult.content;
      expect(validationContent?.type).toBe('text');
      if (validationContent?.type !== 'text') {
        throw new Error('Expected the account tool to return text content.');
      }
      const validation = JSON.parse(validationContent.text) as Record<
        string,
        unknown
      >;
      expect(validation).toMatchObject({
        accountKind: 'savings',
        status: 'active',
        isActive: true,
        currency: 'USD',
      });
      expect(validation).not.toHaveProperty('accountNumber');
      expect(validation).not.toHaveProperty('balance');
      expect(validation).not.toHaveProperty('accountId');

      const result = await client.callTool({
        name: 'analyze_account_cashflow',
        arguments: {},
      });
      const [content] = result.content;
      expect(content?.type).toBe('text');
      if (content?.type !== 'text') {
        throw new Error('Expected the cashflow tool to return text content.');
      }

      const summary = JSON.parse(content.text) as Record<string, unknown>;
      expect(summary).toMatchObject({
        income: 500,
        expenses: 125,
        netCashflow: 375,
        dataMode: 'user-aggregated',
      });
      expect(summary).not.toHaveProperty('accountId');
      expect(summary).not.toHaveProperty('accountNumber');
      expect(summary).not.toHaveProperty('balance');
      expect(summary).not.toHaveProperty('transactions');
    } finally {
      await client.close();
      await server.close();
    }
  });

  it('returns an actionable error for an account outside the authenticated user scope', async () => {
    const [clientTransport, serverTransport] =
      InMemoryTransport.createLinkedPair();
    const server = createAccountMcpServer(
      createRepository(),
      'authenticated-user',
      'another-users-account',
      'month',
    );
    const client = new Client({
      name: 'account-server-test',
      version: '1.0.0',
    });

    try {
      await server.connect(serverTransport);
      await client.connect(clientTransport);
      const result = await client.callTool({
        name: 'validate_and_get_account',
        arguments: {},
      });

      expect(result.isError).toBe(true);
      expect(result.content).toContainEqual(
        expect.objectContaining({
          type: 'text',
          text: expect.stringContaining('ACCOUNT_NOT_FOUND'),
        }),
      );
    } finally {
      await client.close();
      await server.close();
    }
  });
});
