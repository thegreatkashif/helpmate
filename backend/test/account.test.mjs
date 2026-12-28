import test from 'node:test';
import assert from 'node:assert/strict';
import {randomBytes} from 'node:crypto';
import {handle} from '../netlify/functions/account.mjs';

const owner = randomBytes(32).toString('hex');
const other = randomBytes(32).toString('hex');
const rows = new Map();
const db = {
  setJSON(key,data,opts) {
    const row = rows.get(key);
    if (opts.onlyIfNew ? row : row?.etag !== opts.onlyIfMatch) return {modified:false};
    rows.set(key,{data,etag: String(rows.size+1)});
    return {modified:true};
  },
  getWithMetadata: key => rows.get(key),
  delete: key => rows.delete(key),
};
async function call(method,token,activity,extra={},body) {
  const headers = {Authorization:'Bearer '+token,...extra};
  if (activity) headers['X-Activity']=activity;
  const response=await handle(new Request('https://example.org/account',{method,headers,body}),()=>db);
  assert.equal(response.headers.get('cache-control'),'no-store');
  return response.status;
}
test('registration, login, isolation, consent, deletion',async()=>{
  assert.equal(await call('PUT',owner),204);
  assert.equal(await call('POST',owner,'verify'),204);
  assert.equal(await call('POST',other,'verify'),404);
  assert.equal(await call('POST',other,'on'),404);
  assert.equal(await call('DELETE',other),204);
  assert.equal(rows.size,1);
  assert.ok(!rows.has(owner));
  const row=()=>[...rows.values()][0].data;
  assert.ok(!row().active);
  assert.equal(await call('POST',owner,'on'),204);
  assert.equal(await call('PUT',owner),204);
  assert.ok(row().active);
  assert.equal(await call('POST',owner,'off'),204);
  assert.ok(!row().active);
  assert.equal(await call('DELETE',owner),204);
  assert.equal(await call('POST',owner,'verify'),404);
});
test('rejects invalid requests before storage',async()=>{
  assert.equal(await call('PUT','wrong'),401);
  assert.equal(await call('GET',owner),405);
  assert.equal(await call('PUT',owner,null,{origin:'https://other.example'}),403);
  assert.equal(await call('POST',owner,'invalid'),400);
  assert.equal(await call('PUT',owner,null,{},'unexpected'),413);
  assert.equal(rows.size,0);
});

// A body stream can yield empty chunks before delivering actual data. The
// optional registration service must never accept a nonempty body.
test('rejects payload after an empty stream chunk before storage',async()=>{
  const calls = [];
  const request = new Request('https://example.org/account',{
    method:'PUT',
    headers:{Authorization:'Bearer '+owner},
    body:new ReadableStream({start(controller){
      controller.enqueue(new Uint8Array(0));
      controller.enqueue(new TextEncoder().encode('unexpected'));
      controller.close();
    }}),
    duplex:'half',
  });
  const response = await handle(request,()=>{calls.push('store');return db;});
  assert.equal(response.status,413);
  assert.equal(response.headers.get('cache-control'),'no-store');
  assert.deepEqual(calls,[]);
});

test('accepts a truly empty stream without retaining its reader lock',async()=>{
  const stream = new ReadableStream({start(controller){
    controller.enqueue(new Uint8Array(0));
    controller.close();
  }});
  const request = new Request('https://example.org/account',{
    method:'PUT',headers:{Authorization:'Bearer '+owner},body:stream,duplex:'half',
  });
  const response = await handle(request,()=>db);
  assert.equal(response.status,204);
  assert.equal(request.body.locked,false);
  await call('DELETE',owner);
});
