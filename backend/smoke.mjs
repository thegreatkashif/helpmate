import {randomBytes} from 'node:crypto';
import assert from 'node:assert/strict';

const host = process.argv[2] === 'production' ? 'helpmate-accounts-k19' : 'helpmate-staging-k19';
const url = 'https://' + host + '.netlify.app/account';
const token = randomBytes(32).toString('hex');
async function check(method,expected,mode,credential=token) {
  const headers = credential ? {Authorization:'Bearer '+credential} : {};
  if (mode) headers['X-Activity']=mode;
  const response=await fetch(url,{method,headers,redirect:'error',signal:AbortSignal.timeout(10000)});
  console.log(method,mode??'',response.status);
  assert.equal(response.status,expected);
}
await check('POST',401,'verify',null);
try {
  await check('PUT',204);
  await check('POST',204,'verify');
  await check('POST',404,'verify',randomBytes(32).toString('hex'));
  await check('POST',204,'on');
  await check('POST',204,'off');
} finally {
  await check('DELETE',204);
}
await check('POST',404,'verify');
