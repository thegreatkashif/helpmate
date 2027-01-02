import test from 'node:test';
import assert from 'node:assert/strict';
import {aggregateCounts} from '../netlify/functions/counts.mjs';

test('daily counts use UTC dates and exclude invalid or future reports', async () => {
  const now = Date.parse('2027-01-02T23:59:59Z');
  const rows = [
    {active:'2027-01-02'}, // today
    {active:'2026-12-27'}, // 6 days ago
    {active:'2026-12-26'}, // 7 days ago
    {active:'2026-12-04'}, // 29 days ago
    {active:'2026-12-03'}, // 30 days ago
    {active:'2027-01-03'}, // future
    {active:'2026-12-32'}, // malformed
    {active:'2026-12-01T23:59:59Z'}, // not a stored UTC date
    {active:'2026-11-31'}, // date rollover
    {active:'yesterday'},
    {joined:'2026-12-01'}, // reporting off
    null, // removed between list and get
  ];
  const writes = [];
  const store = name => {
    if (name === 'registrations') return {
      async *list(options) {
        assert.equal(options.paginate, true);
        for (const offset of [0, 10]) {
          yield {blobs:rows.slice(offset,offset+10).map((_, i)=>({key:String(offset+i)}))};
        }
      },
      async get(key,options) {
        assert.equal(options.type,'json');
        return rows[Number(key)];
      },
    };
    return {async setJSON(date,result){writes.push({name,date,result:{...result}});}};
  };
  await aggregateCounts(store,now);
  const expected = {registered:11,reporting:5,active7:2,active30:4};
  assert.deepEqual(writes,[
    {name:'counts-backup',date:'2027-01-02',result:expected},
    {name:'daily-counts',date:'2027-01-02',result:expected},
  ]);
});
