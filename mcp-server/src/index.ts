import 'dotenv/config';

import { serveStdio } from '@modelcontextprotocol/server/stdio';

import { getFirebaseFirestore } from './infrastructure/firebase-admin.js';
import { FirestoreAccountRepository } from './infrastructure/firestore-account-repository.js';
import { createHttpApp } from './http/server.js';
import { createAccountMcpServer } from './mcp/account-server.js';
import { AnalysisPeriod } from './domain/accounts.js';

async function main() {
  if (process.argv.includes('--stdio')) {
    const userId = process.env.MCP_USER_ID;
    const accountId = process.env.MCP_ACCOUNT_ID;
    const periodValue = process.env.MCP_PERIOD ?? 'month';
    const periods: AnalysisPeriod[] = ['week', 'month', 'year'];
    const period = periods.find((value) => value === periodValue);
    if (!userId || !accountId || !period) {
      throw new Error(
        'Set MCP_USER_ID, MCP_ACCOUNT_ID, and MCP_PERIOD for the local Inspector session.',
      );
    }

    const repository = new FirestoreAccountRepository(getFirebaseFirestore());
    serveStdio(() =>
      createAccountMcpServer(repository, userId, accountId, period),
    );
    console.error('Authenticated user account MCP server ready over stdio.');
    return;
  }

  const port = Number(process.env.PORT ?? 3000);
  if (!Number.isInteger(port) || port < 1 || port > 65535) {
    throw new Error('PORT must be a valid TCP port.');
  }

  const app = createHttpApp();
  app.listen(port, '0.0.0.0', () => {
    console.error(`Synthetic account insights API listening on port ${port}.`);
  });
}

main().catch((error: unknown) => {
  console.error('Unable to start the account insights service.', error);
  process.exitCode = 1;
});
