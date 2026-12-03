import {
  Content,
  FunctionCallingConfigMode,
  FunctionDeclaration,
  GoogleGenAI,
  Part,
} from '@google/genai';
import { Client, InMemoryTransport } from '@modelcontextprotocol/client';

import {
  AccountRepository,
  AnalysisPeriod,
} from '../domain/accounts.js';
import { createAccountMcpServer } from '../mcp/account-server.js';

const allowedTools = new Set([
  'validate_and_get_account',
  'get_account_transactions',
  'analyze_account_cashflow',
]);
const maximumToolRounds = 4;

function getToolText(result: Awaited<ReturnType<Client['callTool']>>): string {
  const text = result.content
    .filter((item) => item.type === 'text')
    .map((item) => item.text)
    .join('\n');
  if (!text) {
    throw new Error('MCP tool returned no text content.');
  }
  return text;
}

function getFunctionArguments(value: unknown): Record<string, unknown> {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) {
    throw new Error('Gemini returned invalid MCP tool arguments.');
  }
  return value as Record<string, unknown>;
}

export async function generateUserAccountInsights(
  repository: AccountRepository,
  userId: string,
  accountId: string,
  period: AnalysisPeriod,
): Promise<string> {
  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey) {
    throw new Error('GEMINI_API_KEY is not configured.');
  }

  const [clientTransport, serverTransport] =
    InMemoryTransport.createLinkedPair();
  const mcpServer = createAccountMcpServer(
    repository,
    userId,
    accountId,
    period,
  );
  const mcpClient = new Client({
    name: 'gemini-account-insights-bridge',
    version: '1.0.0',
  });

  try {
    await mcpServer.connect(serverTransport);
    await mcpClient.connect(clientTransport);

    const { tools } = await mcpClient.listTools();
    const functionDeclarations: FunctionDeclaration[] = tools
      .filter((tool) => allowedTools.has(tool.name))
      .map((tool) => ({
        name: tool.name,
        description: tool.description ?? 'Read synthetic demo account data.',
        parametersJsonSchema: tool.inputSchema,
      }));

    if (functionDeclarations.length !== allowedTools.size) {
      throw new Error('MCP server is missing an expected account tool.');
    }

    const ai = new GoogleGenAI({ apiKey });
    const contents: Content[] = [
      {
        role: 'user',
        parts: [
          {
            text:
              `Analyze the selected account for the ${period} period. Use the ` +
              'MCP tools to verify its status and calculate its cashflow. Respond ' +
              'in Spanish with a concise summary, income and expenses, and ' +
              'practical general budgeting suggestions. Clearly state that all ' +
              'values come from user-authorized aggregated data and are not ' +
              'financial advice. Do not request account or transaction details.',
          },
        ],
      },
    ];

    let cashflowToolUsed = false;
    for (let round = 0; round < maximumToolRounds; round += 1) {
      const response = await ai.models.generateContent({
        model: process.env.GEMINI_MODEL ?? 'gemini-3.5-flash-lite',
        contents,
        config: {
          systemInstruction:
            'You are an educational budgeting assistant. Use only the ' +
            'aggregated totals returned by the connected account-analysis ' +
            'tools. Never ask for, repeat, or infer account numbers, balances, ' +
            'transaction IDs, merchants, descriptions, or individual dates. ' +
            'Never claim that a transfer or payment was performed. Your ' +
            'recommendations are general education, not financial advice.',
          temperature: 0.2,
          maxOutputTokens: 700,
          tools: [{ functionDeclarations }],
          toolConfig: {
            functionCallingConfig: { mode: FunctionCallingConfigMode.AUTO },
          },
        },
      });

      const candidate = response.candidates?.[0];
      const modelContent = candidate?.content;
      const functionCalls = response.functionCalls ?? [];
      if (functionCalls.length === 0) {
        if (!cashflowToolUsed) {
          throw new Error(
            'Gemini did not call the MCP cashflow analysis tool.',
          );
        }
        const answer =
          response.text ??
          modelContent?.parts
            ?.map((part) => part.text ?? '')
            .filter(Boolean)
            .join('\n');
        if (!answer?.trim()) {
          throw new Error('Gemini returned an empty account analysis.');
        }
        return answer.trim();
      }

      if (!modelContent) {
        throw new Error('Gemini returned tool calls without a model response.');
      }
      contents.push(modelContent);

      const functionResponses: Part[] = [];
      for (const functionCall of functionCalls) {
        const name = functionCall.name;
        if (!name || !allowedTools.has(name)) {
          throw new Error('Gemini requested an MCP tool that is not allowed.');
        }
        const result = await mcpClient.callTool({
          name,
          arguments: getFunctionArguments(functionCall.args),
        });
        if (name === 'analyze_account_cashflow') {
          cashflowToolUsed = true;
        }
        functionResponses.push({
          functionResponse: {
            name,
            response: { result: getToolText(result) },
            ...(functionCall.id ? { id: functionCall.id } : {}),
          },
        });
      }
      contents.push({ role: 'user', parts: functionResponses });
    }

    throw new Error('Gemini exceeded the maximum MCP tool-call rounds.');
  } finally {
    await mcpClient.close();
    await mcpServer.close();
  }
}
