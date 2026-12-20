import {getStore} from '@netlify/blobs';
import {GoogleAuth} from 'google-auth-library';
import {createHash} from 'node:crypto';

export const config = {
  path:'/play',
  rateLimit:{windowLimit:8,windowSize:60,aggregateBy:['ip']},
};

const states = new Set(['SUBSCRIPTION_STATE_ACTIVE','SUBSCRIPTION_STATE_IN_GRACE_PERIOD',
  'SUBSCRIPTION_STATE_CANCELED']);

export function eligible(purchase, account, product, now) {
  if (!account || !product || !states.has(purchase?.subscriptionState)) return false;
  if (purchase.externalAccountIdentifiers?.obfuscatedExternalAccountId !== account) return false;
  return purchase.lineItems?.some(item =>
    item.productId === product && Date.parse(item.expiryTime) > now) === true;
}

const reply = status => new Response(null,{status,headers:{'Cache-Control':'no-store'}});
let client;
export default async function handler(request) {
  const env = process.env;
  const product = env.PLAY_PLUS_PRODUCT;
  if (!product || !env.PLAY_SERVICE_JSON || env.PLAY_TEST_ENABLED !== 'true') return reply(503);
  const url = new URL(request.url);
  if (request.method !== 'POST' || url.protocol !== 'https:' || url.search ||
      url.pathname !== '/play' || request.headers.has('origin')) return reply(400);
  const secret = /^Bearer ([0-9a-f]{64})$/.exec(request.headers.get('authorization') ?? '')?.[1];
  if (!secret) return reply(401);
  const length = Number(request.headers.get('content-length'));
  if (!Number.isInteger(length) || length < 1 || length > 2048) return reply(413);
  try {
    const token = await request.text();
    if (token.length !== length || !/^[A-Za-z0-9_.:-]+$/.test(token) || token.startsWith('.')) return reply(400);
    const key = createHash('sha256').update(secret).digest('hex');
    const db = getStore({name:'registrations',consistency:'strong'});
    if (!(await db.get(key))) return reply(401);
    if (!client) {
      const {private_key,client_email} = JSON.parse(env.PLAY_SERVICE_JSON);
      if (!private_key || !client_email) return reply(503);
      client = new GoogleAuth({
        credentials:{type:'service_account',private_key,client_email},
        scopes:['https://www.googleapis.com/auth/androidpublisher'],
      });
    }
    const root = 'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/com.thegreatkashif.helpmate/purchases/subscriptionsv2/tokens/';
    const {data} = await client.request({url:root+encodeURIComponent(token),timeout:8000,retry:false});
    if (!data.testPurchase || !eligible(data,key,product,Date.now())) return reply(403);
    return reply(204);
  } catch (error) {
    if ([400,404,410].includes(error.response?.status)) return reply(403);
    console.error('play_verification_unavailable');
    return reply(503);
  }
}
