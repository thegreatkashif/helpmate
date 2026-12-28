import {getStore} from '@netlify/blobs';
import {createHash} from 'node:crypto';

export const config = {
  path: '/account',
  rateLimit: {windowLimit: 20, windowSize: 60, aggregateBy: ['ip']},
};

function reply(status) {
  return new Response(null, {status, headers: {'Cache-Control': 'no-store'}});
}

export async function handle(request, openStore) {
  const {method, headers} = request;
  const url = new URL(request.url);
  if (url.protocol !== 'https:' || url.search || url.pathname !== '/account') return reply(400);
  if (headers.has('cookie') && !headers.has('authorization')) return reply(401);
  if (headers.has('origin') && headers.get('origin') !== url.origin) return reply(403);
  if (!['PUT', 'POST', 'DELETE'].includes(method)) return reply(405);
  if (Number(headers.get('content-length') ?? 0) !== 0 || headers.has('transfer-encoding')) return reply(413);
  if (request.body) {
    const reader = request.body.getReader();
    try {
      while (true) {
        const {done, value} = await reader.read();
        if (done) break;
        if (value?.length) return reply(413);
      }
    } finally {
      reader.releaseLock();
    }
  }
  const token = /^Bearer ([a-f0-9]{64})$/.exec(headers.get('authorization') ?? '')?.[1];
  if (!token) return reply(401);
  const mode = headers.get('x-activity');
  if (method === 'POST' ? !['on','off','verify'].includes(mode) : mode !== null) return reply(400);

  // No user-supplied record IDs, queries, profile fields or timestamps.
  const key = createHash('sha256').update(token).digest('hex');
  const db = openStore();
  if (method === 'DELETE') {
    await db.delete(key);
    return reply(204);
  }
  const today = new Date().toISOString().slice(0,10);
  if (method === 'PUT') {
    await db.setJSON(key, {joined:today}, {onlyIfNew:true});
    return reply(204);
  }
  const row = await db.getWithMetadata(key, {type:'json'});
  if (!row) return reply(404);
  if (mode === 'verify') return reply(204);
  if (!row.etag) return reply(503);
  const next = {joined:row.data.joined};
  if (mode === 'on') next.active = today;
  if (row.data.active === next.active) return reply(204);
  const result = await db.setJSON(key, next, {onlyIfMatch:row.etag});
  return reply(result.modified ? 204 : 409);
}

export default async function handler(request) {
  try {
    return await handle(request, () => getStore({name:'registrations',consistency:'strong'}));
  } catch {
    console.error('account_request_failed');
    return reply(503);
  }
}
