import cors from 'cors';
import express, { NextFunction, Request, Response } from 'express';
import { rateLimit } from 'express-rate-limit';
import { z } from 'zod';

import { generateUserAccountInsights } from '../application/gemini-account-insights.js';
import { AccountDomainError, requireAccount } from '../domain/accounts.js';
import { getFirebaseAuth, getFirebaseFirestore } from '../infrastructure/firebase-admin.js';
import { FirestoreAccountRepository } from '../infrastructure/firestore-account-repository.js';

const requestSchema = z.object({
  accountId: z.string().trim().min(1).max(128).regex(/^[A-Za-z0-9_-]+$/),
  period: z.enum(['week', 'month', 'year']),
});

function createFirebaseAuthMiddleware() {
  const firebaseAuth = getFirebaseAuth();
  return async (request: Request, response: Response, next: NextFunction) => {
    const authorization = request.header('authorization');
    const token = authorization?.startsWith('Bearer ')
      ? authorization.slice('Bearer '.length).trim()
      : '';
    if (!token) {
      response.status(401).json({ error: 'A Firebase ID token is required.' });
      return;
    }

    try {
      const decodedToken = await firebaseAuth.verifyIdToken(token);
      response.locals['userId'] = decodedToken.uid;
      next();
    } catch (error) {
      console.error('Firebase ID token verification failed.', error);
      response.status(401).json({ error: 'The Firebase ID token is invalid.' });
    }
  };
}

export function createHttpApp() {
  const app = express();
  const origins = new Set(
    (process.env.ALLOWED_ORIGINS ?? '')
      .split(',')
      .map((origin) => origin.trim())
      .filter(Boolean),
  );

  app.use(
    cors({
      origin(origin, callback) {
        if (!origin || origins.has(origin)) {
          callback(null, true);
          return;
        }
        callback(new Error('Origin is not allowed.'));
      },
      allowedHeaders: ['Authorization', 'Content-Type'],
      methods: ['POST', 'GET'],
    }),
  );
  app.use(express.json({ limit: '16kb' }));

  app.get('/health', (_request, response) => {
    response.json({ status: 'ok', mode: 'user-aggregated' });
  });

  const requireFirebaseAuth = createFirebaseAuthMiddleware();
  const insightsRateLimit = rateLimit({
    windowMs: 60_000,
    limit: 10,
    standardHeaders: 'draft-8',
    legacyHeaders: false,
  });
  const accountRepository = new FirestoreAccountRepository(
    getFirebaseFirestore(),
  );

  app.post(
    '/api/account-insights',
    requireFirebaseAuth,
    insightsRateLimit,
    async (request, response) => {
      const parsed = requestSchema.safeParse(request.body);
      if (!parsed.success) {
        response.status(400).json({
          error: 'Provide a valid demo account number.',
        });
        return;
      }

      const userId = response.locals['userId'];
      if (typeof userId !== 'string' || userId.length === 0) {
        response.status(401).json({ error: 'The authenticated user is invalid.' });
        return;
      }

      try {
        await requireAccount(
          accountRepository,
          userId,
          parsed.data.accountId,
        );
        const analysis = await generateUserAccountInsights(
          accountRepository,
          userId,
          parsed.data.accountId,
          parsed.data.period,
        );
        response.json({
          analysis,
          dataMode: 'user-aggregated',
          notice:
            'Gemini received only aggregate income, expense, and category totals; account numbers, balances, and individual transactions were excluded.',
        });
      } catch (error) {
        if (error instanceof AccountDomainError) {
          response
            .status(error.code === 'ACCOUNT_NOT_FOUND' ? 404 : 400)
            .json({ error: error.message, code: error.code });
          return;
        }
        console.error('Unable to generate demo account insights.', error);
        response.status(502).json({
          error: 'The demo analysis could not be generated. Try again later.',
        });
      }
    },
  );

  app.use(
    (
      error: unknown,
      _request: Request,
      response: Response,
      _next: NextFunction,
    ) => {
      console.error('HTTP request failed.', error);
      response.status(400).json({ error: 'The request could not be processed.' });
    },
  );

  return app;
}
