/**
 * Structured logger. Every log line carries the fields that AI-assisted
 * debugging relies on: service, env, git_sha, request_id, trace_id, event.
 *
 * Use `event` as a stable, dotted identifier (e.g. `verification.failed`)
 * so AI tooling can search across services without parsing free-form text.
 */
import pino, { type LoggerOptions } from 'pino';
import { trace, context } from '@opentelemetry/api';

const baseFields = {
  service: process.env.SERVICE_NAME ?? 'app',
  env: process.env.APP_ENV ?? 'local',
  git_sha: process.env.GIT_SHA ?? 'local',
};

const options: LoggerOptions = {
  level: process.env.LOG_LEVEL ?? 'info',
  base: baseFields,
  timestamp: pino.stdTimeFunctions.isoTime,
  formatters: {
    level: (label) => ({ level: label }),
    log: (obj) => {
      const span = trace.getSpan(context.active());
      if (!span) return obj;
      const { traceId, spanId } = span.spanContext();
      return { ...obj, trace_id: traceId, span_id: spanId };
    },
  },
  redact: {
    paths: [
      'req.headers.authorization',
      'req.headers.cookie',
      '*.password',
      '*.token',
      '*.api_key',
      '*.apiKey',
      '*.secret',
    ],
    censor: '[REDACTED]',
  },
};

export const logger = pino(options);

/**
 * Helper for the team's logging contract — always pass a stable `event`
 * identifier so AI debug queries can target it.
 */
export type LogEvent = {
  event: string;
  request_id?: string;
  user_id_hash?: string;
  duration_ms?: number;
  [key: string]: unknown;
};

export const logEvent = (
  level: 'info' | 'warn' | 'error' | 'debug',
  payload: LogEvent,
): void => {
  logger[level](payload);
};
