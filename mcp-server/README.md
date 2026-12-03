# Bank Account Insights MCP

This academic project reads accounts and movements from the signed-in user's
Firestore documents. Firebase ID tokens determine the user scope; callers
cannot choose a `userId` in the request. The model receives only aggregated
income, expense, and category totals for the selected period. Account numbers,
balances, document IDs, merchants, descriptions, dates, and individual
transactions are not included in Gemini prompts or MCP tool results.

## Structure

```text
mcp-server/
  src/
    application/  Gemini function-calling bridge and MCP client
    domain/       Period filtering, account validation, and aggregate rules
    http/         Firebase-authenticated Express API
    infrastructure/ Firebase Admin initialization and scoped Firestore reader
    mcp/          MCP tools, resources, and prompt
    index.ts      HTTP and stdio entry points
  tests/          Domain calculations and MCP protocol tests
```

## Requirements and setup

- Node.js 22 or newer
- A Gemini API key from Google AI Studio
- Firebase Admin Application Default Credentials
- Account product documents have an `accountType` field set to `monetary` or
  `savings`; an optional `currency` field may be set to an ISO 4217 code
  (defaults to `USD`)
- Movement documents have `accountId`, `type`, `amount`, `category`, and
  `createdAt` fields; `date` and `time` are accepted if `createdAt` is absent

```powershell
cd mcp-server
npm ci
Copy-Item .env.example .env
```

Set `GEMINI_API_KEY` and `FIREBASE_PROJECT_ID` in `.env`. Configure Firebase
Admin with Application Default Credentials or
`GOOGLE_APPLICATION_CREDENTIALS`. Never commit `.env` or service-account
credentials.

## Run the Flutter bridge

```powershell
npm run dev
```

The API is `POST /api/account-insights`, with a Firebase ID token in
`Authorization: Bearer <token>` and JSON:

```json
{"accountId":"<product-document-id>","period":"month"}
```

The server verifies the token, takes the UID only from its verified claims,
loads the account at `users/{uid}/products/{accountId}`, and selects movements
from `users/{uid}/transactions`. It calculates totals for `week`, `month`, or
`year` before opening the Gemini request. Use a publicly reachable HTTPS URL
for deployed Flutter clients.

```powershell
flutter run --dart-define=MCP_API_BASE_URL=https://your-backend.example
```

## MCP Inspector

For a local Inspector session, configure `MCP_USER_ID`, `MCP_ACCOUNT_ID`, and
`MCP_PERIOD` in `.env` for a test Firebase user/account, then run:

```powershell
npm run inspector
```

The stdio mode uses those local developer settings and Firebase Admin
credentials. Do not expose it as a production endpoint.

## Tests

```powershell
npm test
npm run build
```

The Gemini model's free quota and availability depend on Google AI Studio's
current model, region, and usage terms. Verify the quota before use.
