import {getStore} from '@netlify/blobs';

export const config={schedule:'0 1 * * *'};
export default async function counts(){
 return aggregateCounts(getStore,Date.now());
}

export async function aggregateCounts(openStore,now){
 const db=openStore('registrations');
 const date=new Date(now).toISOString().slice(0,10);
 const today=Date.parse(date);
 const result={registered:0,reporting:0,active7:0,active30:0};
 for await (const page of db.list({paginate:true})){
   for(let i=0;i<page.blobs.length;i+=10){
     await Promise.all(page.blobs.slice(i,i+10).map(async ({key})=>{
       const row=await db.get(key,{type:'json'});
       if(!row)return;
       result.registered++;
       // The account service stores only UTC calendar dates. Ignore invalid
       // records (including Date.parse rollovers) and future dates.
       const active=row.active;
       if(typeof active!=='string'||!/^\d{4}-\d{2}-\d{2}$/.test(active))return;
       const timestamp=Date.parse(active);
       if(!Number.isFinite(timestamp)||timestamp>today||
          new Date(timestamp).toISOString().slice(0,10)!==active)return;
       result.reporting++;
       const age=(today-timestamp)/86400000;
       if(age<7)result.active7++;
       if(age<30)result.active30++;
     }));
   }
 }
 await openStore("counts-backup").setJSON(date,result);
 await openStore('daily-counts').setJSON(date,result);
 console.log(JSON.stringify(result));
}
