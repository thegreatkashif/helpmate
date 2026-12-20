import test from 'node:test';
import assert from 'node:assert/strict';
import {eligible} from '../netlify/functions/play.mjs';

test('Play entitlement requires matching owner, product, expiry and state',()=>{
  const purchase={
    subscriptionState:'SUBSCRIPTION_STATE_ACTIVE',
    externalAccountIdentifiers:{obfuscatedExternalAccountId:'buyer'},
    lineItems:[{productId:'plus',expiryTime:'2026-12-31T00:00:00Z'}],
  };
  const now=Date.parse('2026-12-20T00:00:00Z');
  assert.ok(eligible(purchase,'buyer','plus',now));
  assert.ok(!eligible(purchase,'other','plus',now));
  assert.ok(!eligible(purchase,'buyer','pro',now));
  assert.ok(!eligible(purchase,'buyer','plus',Date.parse(purchase.lineItems[0].expiryTime)));
  for(const state of ['ON_HOLD','EXPIRED','PENDING','PAUSED','UNKNOWN','IN_GRACE_PERIOD','CANCELED']){
    const item={...purchase,subscriptionState:'SUBSCRIPTION_STATE_'+state};
    assert.equal(eligible(item,'buyer','plus',now),['IN_GRACE_PERIOD','CANCELED'].includes(state));
  }
});
