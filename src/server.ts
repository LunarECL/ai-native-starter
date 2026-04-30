/**
 * Minimal Fastify server. Replace with your real app — the point of this
 * file is to demonstrate the wiring: structured logger + OTel + healthz +
 * version endpoint that AI tooling can read to confirm a deploy.
 */
import Fastify from 'fastify';
import { randomUUID } from 'node:crypto';
import { logger, logEvent } from './lib/logger.js';

const port = Number(process.env.PORT ?? 3000);

const app = Fastify({
  // Use the shared pino logger so requests get trace_id correlation.
  loggerInstance: logger,
  disableRequestLogging: false,
  genReqId: () => randomUUID(),
  trustProxy: true,
});

app.addHook('onRequest', async (req) => {
  req.log = logger.child({ request_id: req.id });
});

app.get('/healthz', async () => ({ status: 'ok' }));

app.get('/version', async () => ({
  service: process.env.SERVICE_NAME ?? 'app',
  env: process.env.APP_ENV ?? 'local',
  git_sha: process.env.GIT_SHA ?? 'local',
  node: process.version,
  started_at: new Date(Date.now() - process.uptime() * 1000).toISOString(),
}));

app.get('/', async () => ({
  message: 'AI-native starter is running.',
  hints: ['/healthz', '/version'],
}));

const start = async (): Promise<void> => {
  try {
    await app.listen({ port, host: '0.0.0.0' });
    logEvent('info', {
      event: 'server.started',
      port,
    });
  } catch (err) {
    logEvent('error', {
      event: 'server.start_failed',
      error_name: err instanceof Error ? err.name : 'Unknown',
      error_message: err instanceof Error ? err.message : String(err),
    });
    process.exit(1);
  }
};

void start();
