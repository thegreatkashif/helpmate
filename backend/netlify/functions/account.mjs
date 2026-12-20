import {getStore} from '@netlify/blobs';
import {createHash} from 'node:crypto';

export const config = {path:'/account',rateLimit:{windowLimit:20,windowSize:60,aggregateBy:['ip']}};

export default async function handler(request) {
  const token = /^Bearer ([a-f0-9]{64})$/.exec(request.headers.get('authorization') || '')?.[1];
  if(!token)return new Response(null,{status:401});
  const key=createHash('sha256').update(token).digest('hex');
  const db=getStore({name:'registrations',consistency:'strong'});
  const reply=(status=204)=>new Response(null,{status});
  if(request.method==='DELETE'){await db.delete(key);return reply();}
  const today=new Date().toISOString().slice(0,10);
  if(request.method==='PUT'){
    await db.setJSON(key,{joined:today},{onlyIfNew:true});
    return reply();
  }
  if(request.method!=='POST')return reply(405);
  const mode=request.headers.get('x-activity');
  if(!['on','off'].includes(mode))return reply(400);
  const row=await db.getWithMetadata(key,{type:'json'});
  if(!row)return reply(404);
  const next={joined:row.data.joined};
  if(mode==='on')next.active=today;
  const result=await db.setJSON(key,next,{onlyIfMatch:row.etag});
  return reply(result.modified?204:409);
}
