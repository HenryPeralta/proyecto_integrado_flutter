import { McpServer } from '@modelcontextprotocol/server';
import { z } from 'zod';

import {
  AccountDomainError,
  AccountRepository,
  AnalysisPeriod,
  requireAccount,
  summarizeTransactions,
} from '../domain/accounts.js';

const serverInfo = { name: 'bank-account-insights', version: '1.0.0' };

function textResult(value: unknown) {
  return { content: [{ type: 'text' as const, text: JSON.stringify(value) }] };
}

function domainErrorResult(error: AccountDomainError) {
  return {
    isError: true,
    content: [
      {
        type: 'text' as const,
        text: JSON.stringify({
          code: error.code,
          message: error.message,
          suggestion:
            error.code === 'ACCOUNT_NOT_FOUND'
              ? 'Verifica que la cuenta pertenezca al usuario autenticado.'
              : error.code === 'ACCOUNT_INACTIVE'
                ? 'Selecciona una cuenta activa.'
                : 'Verifica la estructura y los tipos de datos en Firestore.',
        }),
      },
    ],
  };
}

export function createAccountMcpServer(
  repository: AccountRepository,
  userId: string,
  accountId: string,
  period: AnalysisPeriod,
): McpServer {
  const server = new McpServer(serverInfo);

  server.registerTool(
    'validate_and_get_account',
    {
      title: 'Validate authenticated user account',
      description:
        'Checks the selected account under the authenticated Firebase user and returns only account type and active status. Never returns account number, balance, identifiers, or movement details to the model.',
      inputSchema: z.object({}),
      annotations: { readOnlyHint: true, openWorldHint: false },
    },
    async () => {
      try {
        const account = await requireAccount(
          repository,
          userId,
          accountId,
          false,
        );
        return textResult({
          accountKind: account.kind,
          status: account.status,
          isActive: account.status === 'active',
          currency: account.currency,
        });
      } catch (error) {
        if (error instanceof AccountDomainError) {
          return domainErrorResult(error);
        }
        throw error;
      }
    },
  );

  server.registerTool(
    'get_account_transactions',
    {
      title: 'Get account transaction aggregates',
      description:
        'Calculates total income and expense amounts by category for the selected period. Returns aggregated totals only: no account number, balance, IDs, descriptions, merchants, dates, or individual transactions.',
      inputSchema: z.object({}),
      annotations: { readOnlyHint: true, openWorldHint: false },
    },
    async () => {
      try {
        const account = await requireAccount(
          repository,
          userId,
          accountId,
        );
        const facts = await repository.getTransactionFacts(userId, accountId);
        const summary = summarizeTransactions(account, facts, period);
        return textResult({
          period: summary.period,
          currency: summary.currency,
          income: summary.income,
          expenses: summary.expenses,
          categoryExpenses: summary.categoryExpenses,
        });
      } catch (error) {
        if (error instanceof AccountDomainError) {
          return domainErrorResult(error);
        }
        throw error;
      }
    },
  );

  server.registerTool(
    'analyze_account_cashflow',
    {
      title: 'Analyze account cashflow',
      description:
        'Summarizes the authenticated user selected account for the selected period using income, expenses, and category totals. Only aggregated amounts are returned; no account or transaction details are exposed.',
      inputSchema: z.object({}),
      annotations: { readOnlyHint: true, openWorldHint: false },
    },
    async () => {
      try {
        const account = await requireAccount(
          repository,
          userId,
          accountId,
        );
        const facts = await repository.getTransactionFacts(userId, accountId);
        const summary = summarizeTransactions(account, facts, period);
        return textResult(summary);
      } catch (error) {
        if (error instanceof AccountDomainError) {
          return domainErrorResult(error);
        }
        throw error;
      }
    },
  );

  server.registerResource(
    'account-analysis-guidelines',
    'banking://analysis-guidelines',
    {
      title: 'Account analysis privacy guidelines',
      description:
        'Rules for interpreting user-authorized, aggregated account analytics.',
      mimeType: 'text/markdown',
    },
    async (uri) => ({
      contents: [
        {
          uri: uri.href,
          mimeType: 'text/markdown',
          text: [
            '# Account analysis guidelines',
            '- Analyze only the period and account selected by the authenticated user.',
            '- Gemini receives aggregated income, expenses, and category totals only.',
            '- Never include account numbers, balances, account IDs, transaction IDs, merchants, descriptions, or individual dates in model context.',
            '- Distinguish calculations from recommendations and do not claim that any operation was performed.',
            '- Recommendations are educational and are not financial advice.',
          ].join('\n'),
        },
      ],
    }),
  );

  server.registerResource(
    'selected-account',
    'banking://accounts/selected',
    {
      title: 'Selected account status',
      description:
        'Read-only account type and active status for the authenticated selected account; excludes number and balance.',
      mimeType: 'application/json',
    },
    async (uri) => {
      try {
        const account = await requireAccount(
          repository,
          userId,
          accountId,
          false,
        );
        return {
          contents: [
            {
              uri: uri.href,
              mimeType: 'application/json',
              text: JSON.stringify({
                accountKind: account.kind,
                status: account.status,
                isActive: account.status === 'active',
                currency: account.currency,
              }),
            },
          ],
        };
      } catch (error) {
        if (error instanceof AccountDomainError) {
          throw new Error(`${error.code}: ${error.message}`);
        }
        throw error;
      }
    },
  );

  server.registerPrompt(
    'review_account_cashflow',
    {
      title: 'Review account cashflow',
      description:
        'Guides a concise Spanish-language review using aggregated user-authorized account analytics.',
      argsSchema: z.object({}),
    },
    () => ({
      messages: [
        {
          role: 'user',
          content: {
            type: 'text',
            text:
              `Revisa los totales agregados del período ${period}. Consulta ` +
              '`validate_and_get_account` y `analyze_account_cashflow` antes ' +
              'de responder. Distingue ingresos, gastos y categorías. No ' +
              'solicites ni reveles números de cuenta, saldos, comercios, ' +
              'descripciones ni movimientos individuales.',
          },
        },
      ],
    }),
  );

  return server;
}

export type { AnalysisPeriod };
